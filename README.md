# Walkie

**Push-to-talk for family and friends.** Hold one button, talk, let go. The people on your channel hear you right away, like a walkie-talkie that works anywhere your phone has a signal.

| | |
|---|---|
| **Platforms** | iOS 18+ (SwiftUI), marketing site (Next.js) |
| **Backend** | Supabase: Postgres, Auth (phone OTP), Storage, Realtime |
| **Identity** | Your phone number; no passwords, no usernames |
| **Status** | iOS design complete and runnable in demo mode; backend schema ready |

---

## Table of contents

1. [System overview](#1-system-overview)
2. [Architecture](#2-architecture)
3. [iOS client](#3-ios-client)
4. [Backend](#4-backend)
5. [Data model](#5-data-model)
6. [Core flows](#6-core-flows)
7. [Security model](#7-security-model)
8. [Demo mode](#8-demo-mode)
9. [Design system](#9-design-system)
10. [Repository layout](#10-repository-layout)
11. [Getting started](#11-getting-started)
12. [Scaling and roadmap](#12-scaling-and-roadmap)

---

## 1. System overview

Walkie has three parts:

| Component | Responsibility | Tech |
|---|---|---|
| **iOS app** | Sign-in, friends, the live Talk channel, profile and settings | SwiftUI, Observation, AVFoundation, ContactsUI |
| **Supabase** | Accounts, friend graph, voice storage, live delivery | Postgres + RLS, Auth, Storage, Realtime |
| **Web** | Landing page, brand, privacy and terms | Next.js 16, React 19, on Vercel |

**What the design aims for**

- **One gesture.** Hold to talk, release to stop. No typing, no "send" button.
- **Half duplex.** One person talks at a time on a channel, like a real radio. The button greys out while the other person is talking.
- **Friends only.** You can only reach people who are mutual friends. The database enforces this, not just the app.
- **Private by default.** Your phone number comes from your verified login and is shown only to friends. The contact picker hands Walkie only the people you tap, so the app never reads your address book.

---

## 2. Architecture

```mermaid
flowchart LR
    subgraph Device["📱 iPhone"]
        UI["SwiftUI views<br/>Home · Talk · Friends · Profile"]
        Stores["Observable stores<br/>AppSession · FriendsStore · VoiceStore"]
        Audio["AudioEngine<br/>AVAudioRecorder / AVAudioPlayer"]
        UI --> Stores
        Stores --> Audio
    end

    subgraph Supabase["☁️ Supabase"]
        Auth["Auth<br/>phone OTP"]
        DB[("Postgres<br/>profiles · friendships<br/>invites · messages")]
        Store[("Storage<br/>voice bucket")]
        RT["Realtime<br/>postgres_changes"]
        DB -- "WAL" --> RT
    end

    SMS["SMS provider"]
    Web["Next.js site<br/>Vercel"]

    Stores -- "signInWithOTP / verify" --> Auth
    Auth -- "code" --> SMS
    Stores -- "PostgREST + RPC" --> DB
    Stores -- "upload / download .m4a" --> Store
    RT -- "websocket: new message" --> Stores
    Web -. "walkie:// invite links" .-> Device
```

**Request paths**

| Path | Protocol | Used for |
|---|---|---|
| Client → Auth | HTTPS | Send and verify the SMS code; refresh the session |
| Client → Postgres | HTTPS (PostgREST) | Profiles, friends, message rows, RPCs |
| Client → Storage | HTTPS | Upload and download voice clips (`audio/mp4`) |
| Realtime → Client | WebSocket | Push each new `messages` row to its recipient |

---

## 3. iOS client

### 3.1 Layers

```mermaid
flowchart TB
    subgraph Views
        Onboarding["Onboarding<br/>Welcome → Phone → Name & avatar → Code"]
        Tabs["MainTabView<br/>Home · Talk · Friends · Profile"]
    end
    subgraph State["State (@Observable, @MainActor)"]
        Session["AppSession<br/>auth phase, profile"]
        Friends["FriendsStore<br/>friend list, invites"]
        Voice["VoiceStore<br/>inbox, threads, realtime, playback queue"]
    end
    subgraph Services
        Backend["Backend<br/>single SupabaseClient"]
        Engine["AudioEngine<br/>record · play · level meter"]
    end
    Views --> State --> Services
```

| Module | File | What it owns |
|---|---|---|
| `AppSession` | `Services/AppSession.swift` | Auth phase (`loading → signedOut → needsProfile → ready`), OTP, profile create and update, invite deep links |
| `FriendsStore` | `Services/FriendsStore.swift` | `my_friends()`, add by phone, accept invite, remove, invite link |
| `VoiceStore` | `Services/VoiceStore.swift` | Realtime inbox, sending clips, hands-free play queue, `played_at` receipts |
| `AudioEngine` | `Services/AudioEngine.swift` | `AVAudioSession`, recording to `.m4a`, playback, input level for the waveform |
| `Backend` | `Services/Backend.swift` | Reads `SUPABASE_HOST` / `SUPABASE_ANON_KEY` from Info.plist; friendly error text |

### 3.2 State machine

```mermaid
stateDiagram-v2
    [*] --> loading
    loading --> signedOut: no session
    loading --> needsProfile: session, no profile row
    loading --> ready: session + profile
    signedOut --> needsProfile: OTP verified (new user)
    signedOut --> ready: OTP verified (returning user)
    needsProfile --> ready: profile created
    ready --> signedOut: sign out
```

### 3.3 The Talk channel

Talk is a radio for one friend at a time. It has four states:

| State | Shown as | Push button |
|---|---|---|
| **Channel clear** | Friend's photo, still rings, "Mom is listening" | Ready, gently breathing |
| **You're on air** | Your photo, lavender rings pulsing out, live timer | Pressed, "ON AIR" |
| **Friend talking** | Friend's photo, lime rings, waveform, timer | Disabled: "Wait for Mom to finish" |
| **Away** | Faded photo, "They'll hear you when they're back" | Ready |

Controls: **hold to talk**, **lock** for hands-free talking, **speaker / earpiece** toggle. When someone lets go, a short roger beep plays if that setting is on.

---

## 4. Backend

Everything lives in one migration: [`supabase/migrations/0001_init.sql`](supabase/migrations/0001_init.sql).

### 4.1 Services used

| Supabase service | Role |
|---|---|
| **Auth** | Phone sign-up and sign-in with a 6-digit SMS code. `auth.users.phone` is the only source of truth for a person's number. |
| **Postgres** | Four tables, row-level security on every one, `security definer` RPCs for anything that touches two users. |
| **Storage** | Private `voice` bucket. Clips live at `<sender_id>/<uuid>.m4a`. |
| **Realtime** | `messages` is in the `supabase_realtime` publication. Each client listens only for rows where `recipient_id` is itself. |

### 4.2 RPC surface

| Function | Who can call it | What it does |
|---|---|---|
| `my_friends()` | signed-in users | Your friends' profiles, sorted by name |
| `add_friend_by_phone(phone)` | signed-in users | Finds a profile by digits-only phone match and links you both ways |
| `create_invite()` | signed-in users | Returns your invite code (makes one if needed) |
| `accept_invite(code)` | signed-in users | Links you and the inviter both ways |
| `remove_friend(id)` | signed-in users | Removes the link in both directions |
| `befriend(a, b)` | **nobody directly** | Internal helper; `execute` is revoked from every client role |

---

## 5. Data model

```mermaid
erDiagram
    AUTH_USERS ||--|| PROFILES : "id"
    PROFILES ||--o{ FRIENDSHIPS : "user_id"
    PROFILES ||--o{ FRIENDSHIPS : "friend_id"
    PROFILES ||--o{ INVITES : "inviter_id"
    PROFILES ||--o{ MESSAGES : "sender_id"
    PROFILES ||--o{ MESSAGES : "recipient_id"
    MESSAGES ||--|| VOICE_OBJECT : "audio_path"

    PROFILES {
        uuid id PK
        text name "1–40 chars"
        text phone UK "set by trigger from auth.users"
        text color
        timestamptz created_at
    }
    FRIENDSHIPS {
        uuid user_id PK
        uuid friend_id PK
        timestamptz created_at
    }
    INVITES {
        text code PK "8 hex chars"
        uuid inviter_id
        timestamptz created_at
    }
    MESSAGES {
        uuid id PK
        uuid sender_id
        uuid recipient_id
        text audio_path
        real duration
        timestamptz created_at
        timestamptz played_at "null until heard"
    }
```

**Design choices**

- **Friendships are stored both ways** (`A→B` and `B→A`). Every read is then a single indexed lookup on `user_id`, and RLS checks stay one `exists` query.
- **Messages are indexed by `(recipient_id, created_at desc)`** and `(sender_id, created_at desc)`. These match the inbox query and the per-friend history query.
- **Audio lives in Storage, not Postgres.** Rows stay small, so Realtime payloads stay small.

---

## 6. Core flows

### 6.1 Sign up with a phone number

```mermaid
sequenceDiagram
    actor U as User
    participant App
    participant Auth as Supabase Auth
    participant SMS
    participant DB as Postgres

    U->>App: Enter +91 98765 43210
    App->>Auth: signInWithOTP(phone)
    Auth->>SMS: 6-digit code
    SMS-->>U: Text message
    U->>App: Enter code
    App->>Auth: verifyOTP(phone, code)
    Auth-->>App: Session (JWT)
    App->>DB: insert profiles(id, name, color)
    Note over DB: Trigger copies the verified phone<br/>from auth.users, ignoring any phone the client sent
    DB-->>App: Profile
    App->>App: phase = ready
```

### 6.2 Push to talk

```mermaid
sequenceDiagram
    actor A as Sender
    participant AppA as Sender's app
    participant S as Storage
    participant DB as Postgres
    participant RT as Realtime
    participant AppB as Friend's app
    actor B as Friend

    A->>AppA: Hold button
    AppA->>AppA: AVAudioRecorder → .m4a
    A->>AppA: Release
    AppA->>S: upload <me>/<uuid>.m4a
    AppA->>DB: insert messages (RLS: must be friends)
    DB-->>RT: WAL insert
    RT-->>AppB: postgres_changes (recipient_id = B)
    AppB->>S: download clip
    AppB->>B: Play hands-free (if auto-play is on or Talk is open)
    AppB->>DB: update played_at
```

Clips that arrive together go into a **play queue** and play in order. Playback never starts while you are recording.

### 6.3 Add a friend

There are three ways in. All of them end in `befriend(a, b)` on the server.

```mermaid
flowchart LR
    Phone["Type a number"] --> RPC1["add_friend_by_phone"]
    Contacts["Pick from contacts<br/>(system picker, no permission)"] --> RPC1
    Link["Open walkie://invite link"] --> RPC2["accept_invite"]
    RPC1 --> B["befriend(a, b)<br/>inserts both directions"]
    RPC2 --> B
```

---

## 7. Security model

| Threat | Defence |
|---|---|
| Spoofing someone else's number | The `profiles_set_phone` trigger always overwrites `phone` with the verified `auth.users.phone` |
| Reading strangers' profiles | RLS: `select` only for yourself or `is_friend(auth.uid(), id)` |
| Messaging non-friends | RLS on `insert`: `sender_id = auth.uid() and is_friend(sender, recipient)` |
| Listening to other people's clips | Storage policy: read only your own folder, or a clip whose `messages` row names you as the recipient |
| Making yourself someone's friend | `befriend` cannot be called by clients. Only `add_friend_by_phone` and `accept_invite` call it, after their checks. |
| Leaking API keys | `Secrets.xcconfig` is git-ignored; the app ships only the public anon key, and RLS is what protects the data |
| Reading the address book | `CNContactPickerViewController` runs out of process and returns only the contacts the user taps |

---

## 8. Demo mode

If no Supabase keys are configured, the app launches `DemoRoot` instead of the real flow. Every screen then works on device with sample friends.

| Real | Demo stand-in (`Walkie/Demo/`) |
|---|---|
| `AppSession` + OTP | Any 6-digit code signs you in |
| `FriendsStore` | `DemoStore.friends` sample list, plus adding by phone or from contacts |
| Realtime incoming audio | The open channel's friend "keys up" every 6–10 s and right after you let go |
| Pull to refresh | Simulates a new clip arriving and shuffles who's online |
| Recording | Real: your mic is recorded through `AudioEngine` |

This lets designers and testers try the whole product with no backend.

---

## 9. Design system

All tokens live in `Walkie/Design/Theme.swift` (`enum W`).

| Token | Value | Used for |
|---|---|---|
| `W.night` | `#000000` | Home, Talk and Profile canvas |
| `W.aurora` | mint `#A6D8CC` → lavender `#A99BD9` → blush `#E6B8D2` | Hero headers, your own highlights |
| `W.lime` | `#DDF2B0` | Live accents, incoming speaker, selected channel |
| `W.lavender` | `#A99BD9` | You on air |
| `W.gloss` | `#3A3A40` → `#0B0B0F` | Primary pill buttons and the push button |

**Motion** (`DemoKit.swift`, "Motion" section):

- `enter`, `popIn`: staggered entrances that replay on each tab visit.
- `scrollFade`: rows ease out at the scroll edges.
- `Stretchy`: the header stretches when you pull down.
- `CountUpText`: stat numbers count up.
- `breathe`: the idle push button pulses gently.
- `RadioRings`: the live channel rings.

Every one of these respects **Reduce Motion**.

---

## 10. Repository layout

```
walkie/
├── project.yml                 # XcodeGen spec → Walkie.xcodeproj (generated, git-ignored)
├── Config/
│   ├── Base.xcconfig           # Shared build settings, includes Secrets.xcconfig
│   └── Secrets.example.xcconfig
├── Walkie/
│   ├── WalkieApp.swift         # Entry point: real flow or DemoRoot
│   ├── Services/               # AppSession, FriendsStore, VoiceStore, AudioEngine, Backend
│   ├── Models/                 # Profile, VoiceMessage, Country
│   ├── Views/                  # Production screens (Onboarding/, Main/)
│   ├── Demo/                   # Demo store and the current design's screens
│   ├── Design/                 # Theme tokens, shared components
│   └── Resources/              # Asset catalog, app icon
├── supabase/migrations/        # Schema, RLS, RPCs, storage and realtime setup
├── web/                        # Next.js marketing site
└── design/                     # Source artwork (app icon SVG)
```

---

## 11. Getting started

**Requirements:** Xcode 16 or later (iOS 18 SDK), [XcodeGen](https://github.com/yonaskolb/XcodeGen), and a Supabase project if you want the real backend.

```bash
xcodegen generate
```

```bash
open Walkie.xcodeproj
```

Run the **Walkie** scheme on a simulator. With no keys it starts in demo mode.

**Connecting Supabase**

1. Create a project and turn on **Phone** sign-in under Auth → Providers. This needs an SMS provider such as Twilio.
2. Run `supabase/migrations/0001_init.sql` in the SQL editor, or with `supabase db push`.
3. Copy the example config and fill in your values from Project Settings → API:

```bash
cp Config/Secrets.example.xcconfig Config/Secrets.xcconfig
```

**Web**

```bash
cd web && npm install && npm run dev
```

---

## 12. Scaling and roadmap

**How far the current design goes**

| Concern | Today | Limit |
|---|---|---|
| Delivery | Clip-based: record, upload, then a Realtime insert | About 1 s after release, depending on clip size and network |
| Fan-out | One recipient per message row | 1:1 channels only |
| Storage | One `.m4a` per transmission | Grows forever without a retention policy |
| Presence | Demo only | No server-side online state yet |

**Next steps**

1. **Live streaming.** Stream audio while the button is held, using WebRTC or a media SFU such as LiveKit, so friends hear you as you speak instead of after you let go. Keep the clip upload as a fallback for friends who are offline.
2. **Apple PushToTalk framework.** Receive transmissions in the background and on the lock screen with the system talk UI.
3. **Presence.** Use Supabase Realtime Presence for "on air" dots and the "N friends on air" count.
4. **Group channels.** Add a `channels` table with members, and a `channel_id` on `messages` instead of `recipient_id`.
5. **Retention.** Use a scheduled job (`pg_cron`) to delete played clips and their storage objects after N days.
6. **Push notifications.** Send APNs pushes from a Postgres trigger through an Edge Function when the recipient's app is closed.
7. **Moderation and blocking.** Add a `blocks` table and check it in `is_friend` and in the messages policy.
