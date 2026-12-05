-- Walkie: profiles, friends, invites and voice messages.
-- Run in the Supabase SQL editor (or `supabase db push`).

create extension if not exists pgcrypto;

-- ───────────────────────── Tables ─────────────────────────

create table if not exists public.profiles (
  id         uuid primary key references auth.users on delete cascade,
  name       text not null check (char_length(name) between 1 and 40),
  phone      text not null unique,
  color      text not null default 'signal',
  created_at timestamptz not null default now()
);

create table if not exists public.friendships (
  user_id    uuid not null references public.profiles(id) on delete cascade,
  friend_id  uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, friend_id),
  check (user_id <> friend_id)
);

create table if not exists public.invites (
  code       text primary key default upper(substr(encode(gen_random_bytes(6), 'hex'), 1, 8)),
  inviter_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.messages (
  id           uuid primary key default gen_random_uuid(),
  sender_id    uuid not null references public.profiles(id) on delete cascade,
  recipient_id uuid not null references public.profiles(id) on delete cascade,
  audio_path   text not null,
  duration     real not null default 0,
  created_at   timestamptz not null default now(),
  played_at    timestamptz
);

create index if not exists messages_recipient_idx on public.messages (recipient_id, created_at desc);
create index if not exists messages_sender_idx    on public.messages (sender_id, created_at desc);

-- ───────────────────────── Helpers ─────────────────────────

create or replace function public.digits(p text) returns text
language sql immutable as $$ select regexp_replace(coalesce(p, ''), '\D', '', 'g') $$;

create or replace function public.is_friend(a uuid, b uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from friendships where user_id = a and friend_id = b)
$$;

-- The phone number on a profile always comes from the verified auth user, never from the client.
create or replace function public.profiles_set_phone() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  select '+' || digits(u.phone) into new.phone from auth.users u where u.id = new.id;
  if new.phone is null or new.phone = '+' then
    raise exception 'Account has no verified phone number';
  end if;
  return new;
end $$;

drop trigger if exists profiles_set_phone on public.profiles;
create trigger profiles_set_phone before insert or update of phone on public.profiles
  for each row execute function public.profiles_set_phone();

-- ───────────────────────── RLS ─────────────────────────

alter table public.profiles    enable row level security;
alter table public.friendships enable row level security;
alter table public.invites     enable row level security;
alter table public.messages    enable row level security;

create policy "read self and friends" on public.profiles for select
  using (id = auth.uid() or public.is_friend(auth.uid(), id));
create policy "create own profile" on public.profiles for insert
  with check (id = auth.uid());
create policy "update own profile" on public.profiles for update
  using (id = auth.uid()) with check (id = auth.uid());

create policy "read own friendships" on public.friendships for select
  using (user_id = auth.uid());

create policy "read own invites" on public.invites for select
  using (inviter_id = auth.uid());

create policy "read own messages" on public.messages for select
  using (sender_id = auth.uid() or recipient_id = auth.uid());
create policy "send to friends" on public.messages for insert
  with check (sender_id = auth.uid() and public.is_friend(sender_id, recipient_id));
create policy "mark received as played" on public.messages for update
  using (recipient_id = auth.uid()) with check (recipient_id = auth.uid());

-- ───────────────────────── RPCs ─────────────────────────

create or replace function public.my_friends() returns setof public.profiles
language sql stable security definer set search_path = public as $$
  select p.* from friendships f join profiles p on p.id = f.friend_id
  where f.user_id = auth.uid()
  order by p.name
$$;

create or replace function public.befriend(a uuid, b uuid) returns void
language sql security definer set search_path = public as $$
  insert into friendships (user_id, friend_id) values (a, b), (b, a) on conflict do nothing
$$;
revoke execute on function public.befriend(uuid, uuid) from public, anon, authenticated;

create or replace function public.add_friend_by_phone(p_phone text) returns public.profiles
language plpgsql security definer set search_path = public as $$
declare target profiles;
begin
  select * into target from profiles where digits(phone) = digits(p_phone) limit 1;
  if target.id is null then
    raise exception 'No one on Walkie has that number yet. Send them an invite link!';
  end if;
  if target.id = auth.uid() then
    raise exception 'That''s your own number';
  end if;
  perform befriend(auth.uid(), target.id);
  return target;
end $$;

create or replace function public.create_invite() returns text
language plpgsql security definer set search_path = public as $$
declare c text;
begin
  select code into c from invites where inviter_id = auth.uid() order by created_at desc limit 1;
  if c is null then
    insert into invites (inviter_id) values (auth.uid()) returning code into c;
  end if;
  return c;
end $$;

create or replace function public.accept_invite(p_code text) returns public.profiles
language plpgsql security definer set search_path = public as $$
declare inviter profiles;
begin
  select p.* into inviter from invites i join profiles p on p.id = i.inviter_id
  where i.code = upper(trim(p_code));
  if inviter.id is null then
    raise exception 'That invite code doesn''t exist';
  end if;
  if inviter.id = auth.uid() then
    raise exception 'That''s your own invite';
  end if;
  perform befriend(auth.uid(), inviter.id);
  return inviter;
end $$;

create or replace function public.remove_friend(p_friend uuid) returns void
language sql security definer set search_path = public as $$
  delete from friendships
  where (user_id = auth.uid() and friend_id = p_friend)
     or (user_id = p_friend and friend_id = auth.uid())
$$;

grant execute on function public.my_friends(), public.add_friend_by_phone(text),
  public.create_invite(), public.accept_invite(text), public.remove_friend(uuid) to authenticated;

-- ───────────────────────── Storage ─────────────────────────

insert into storage.buckets (id, name, public) values ('voice', 'voice', false)
on conflict (id) do nothing;

create policy "upload own clips" on storage.objects for insert to authenticated
  with check (bucket_id = 'voice' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "read sent or received clips" on storage.objects for select to authenticated
  using (
    bucket_id = 'voice' and (
      (storage.foldername(name))[1] = auth.uid()::text
      or exists (select 1 from public.messages m where m.audio_path = name and m.recipient_id = auth.uid())
    )
  );

-- ───────────────────────── Realtime ─────────────────────────

alter publication supabase_realtime add table public.messages;
