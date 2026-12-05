import Link from "next/link";
import type { CSSProperties, ReactNode } from "react";
import { Logo } from "@/components/brand/Logo";
import { IconTile, WalkieMark, palettes } from "@/components/brand/WalkieMark";
import { Parallax, Reveal, ScrollProgress, StickyHeader } from "@/components/motion/Motion";
import { PhoneMockup } from "@/components/PhoneMockup";
import { StoreButtons } from "@/components/StoreButtons";
import {
  BubbleSticker,
  HeadphonesProp,
  HeartSticker,
  HouseSticker,
  MicSticker,
  OverSticker,
  PinSticker,
  RadioProp,
  SmileySticker,
  TenFourSticker,
} from "@/components/Stickers";
import { SiteFooter } from "@/components/SiteChrome";

export default function Home() {
  return (
    <>
      <ScrollProgress />
      <div className="mx-auto max-w-[1240px] px-2 py-2 sm:px-6 sm:py-6">
        <main className="overflow-clip rounded-[24px] bg-[#f6f7f9] sm:rounded-[36px]">
          <Nav />
          <Hero />
          <MoreForYou />
          <HowItWorks />
          <Faq />
          <Cta />
        </main>
        <SiteFooter />
      </div>
    </>
  );
}

/* ───────────────────────── Nav ───────────────────────── */

function Nav() {
  return (
    <StickyHeader>
      <Link href="/" aria-label="Walkie home" className="justify-self-start">
        <Logo height={32} />
      </Link>
      <nav aria-label="Main" className="hidden items-center gap-1 rounded-full bg-white/70 p-1 text-sm text-muted shadow-[0_1px_2px_rgb(18_24_38/0.05)] md:flex">
        <a href="#how" className="rounded-full px-4 py-2 transition-colors hover:bg-white hover:text-ink">How it works</a>
        <a href="#more" className="rounded-full px-4 py-2 transition-colors hover:bg-white hover:text-ink">Features</a>
        <Link href="/privacy" className="rounded-full px-4 py-2 transition-colors hover:bg-white hover:text-ink">Privacy</Link>
        <a href="#faq" className="rounded-full px-4 py-2 transition-colors hover:bg-white hover:text-ink">FAQ</a>
      </nav>
      <a
        href="#get"
        className="justify-self-end rounded-full bg-white px-4 py-2.5 text-sm font-semibold shadow-[0_2px_10px_rgb(18_24_38/0.08)] transition hover:-translate-y-0.5 hover:shadow-[0_6px_18px_rgb(18_24_38/0.14)] sm:px-5"
      >
        Get the app
      </a>
    </StickyHeader>
  );
}

/* ───────────────────────── Hero ───────────────────────── */

/**
 * A sticker: the outer Parallax moves it with scroll (transform),
 * the inner .sticker pops in, bobs (translate) and keeps its tilt (rotate).
 */
function Sticker({
  children,
  className,
  r = 0,
  pop = 0.4,
  bob = 0,
  speed = 0.08,
}: {
  children: ReactNode;
  className: string;
  r?: number;
  pop?: number;
  bob?: number;
  speed?: number;
}) {
  return (
    <Parallax speed={speed} className={`pointer-events-none absolute ${className}`}>
      <div className="sticker" style={{ "--r": `${r}deg`, "--pd": `${pop}s`, "--bd": `${bob}s` } as CSSProperties}>
        {children}
      </div>
    </Parallax>
  );
}

function Hero() {
  return (
    <section className="relative px-4 pt-6 pb-20 text-center sm:px-6 sm:pt-10 sm:pb-24">
      {/* Copy. Its stickers live in a fixed band either side and only appear when there is real room (xl). */}
      <div className="relative mx-auto max-w-[1100px]">
        <div aria-hidden="true" className="hidden xl:block">
          <Sticker className="left-6 top-2" r={-10} pop={0.5} speed={0.12}><OverSticker /></Sticker>
          <Sticker className="left-16 top-[200px]" r={-6} pop={0.75} bob={0.6} speed={0.05}><SmileySticker /></Sticker>
          <Sticker className="right-10 -top-2" r={8} pop={0.6} bob={1.2} speed={0.1}><BubbleSticker /></Sticker>
          <Sticker className="right-2 top-[190px]" r={12} pop={0.85} bob={1.6} speed={0.06}><TenFourSticker /></Sticker>
        </div>

        <h1
          className="enter relative mx-auto max-w-[640px] text-[34px] font-semibold leading-[1.08] tracking-[-0.035em] text-balance min-[420px]:text-[40px] sm:text-[52px] lg:text-[60px]"
          style={{ "--d": "0ms" } as CSSProperties}
        >
          The <span className="text-[#9aa4b2]">walkie</span>{" "}
          <WalkieMark
            size={56}
            colors={palettes.paper.mark}
            className="wave-hi -mt-2 inline-block size-[0.95em] align-middle"
          />{" "}
          that keeps your family one press away.
        </h1>

        <p
          className="enter relative mx-auto mt-5 max-w-[460px] text-base leading-relaxed text-muted sm:text-[17px]"
          style={{ "--d": "120ms" } as CSSProperties}
        >
          Hold, talk, let go. Instant voice for family and friends. No typing, no ringing, no waiting.
        </p>

        <div id="get" className="enter relative mt-8 scroll-mt-28" style={{ "--d": "240ms" } as CSSProperties}>
          <StoreButtons />
          <p className="mt-3 text-xs text-muted">For family &amp; friends, on iPhone and Android</p>
        </div>
      </div>

      {/* Phone. Its stickers are placed from the phone's own edges, so they never reach the copy. */}
      <div
        className="enter relative mx-auto mt-12 w-fit sm:mt-14 max-[360px]:-mb-[84px] max-[360px]:scale-[0.86] max-[360px]:origin-top"
        style={{ "--d": "380ms", "--y": "80px", "--s": "0.96" } as CSSProperties}
      >
        <div aria-hidden="true" className="hidden sm:block">
          <Sticker className="-left-[104px] bottom-24" r={-16} pop={1.1} bob={1.8} speed={0.04}><RadioProp /></Sticker>
          <Sticker className="-right-[120px] top-4" r={-18} pop={1} bob={0.8} speed={0.06}><HeadphonesProp /></Sticker>
        </div>
        <div aria-hidden="true" className="hidden lg:block">
          <Sticker className="-left-[230px] top-24" r={-14} pop={1.2} bob={2} speed={0.14}><HeartSticker /></Sticker>
          <Sticker className="-right-[250px] top-[220px]" r={10} pop={1.3} bob={0.3} speed={0.12}><HouseSticker /></Sticker>
          <Sticker className="-left-[250px] bottom-16" r={-8} pop={1.4} bob={2.4} speed={0.18}><MicSticker /></Sticker>
          <Sticker className="-right-[210px] bottom-10" r={14} pop={1.5} bob={0.9} speed={0.16}><PinSticker /></Sticker>
        </div>
        <PhoneMockup />
      </div>
    </section>
  );
}

/* ───────────────────────── Bento ───────────────────────── */

function Card({ label, icon, className = "", children }: { label: string; icon: ReactNode; className?: string; children: ReactNode }) {
  return (
    <article
      className={`relative flex h-full min-h-[340px] flex-col overflow-hidden rounded-[28px] bg-white p-6 shadow-[0_1px_3px_rgb(18_24_38/0.05)] transition duration-500 ease-[cubic-bezier(.2,.7,.2,1)] hover:-translate-y-1 hover:shadow-[0_18px_40px_-18px_rgb(18_24_38/0.25)] sm:min-h-[380px] ${className}`}
    >
      <div className="flex items-center gap-2 text-xs font-medium text-muted">
        <span className="text-ink/60">{icon}</span>
        {label}
      </div>
      {children}
    </article>
  );
}

function CardTitle({ children }: { children: ReactNode }) {
  return <h3 className="relative mt-auto pt-6 text-[24px] font-semibold leading-[1.1] tracking-[-0.02em] sm:text-[28px]">{children}</h3>;
}

const icon = {
  wave: (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" aria-hidden="true">
      <path d="M4 10v4M8 7v10M12 4v16M16 7v10M20 10v4" />
    </svg>
  ),
  link: (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" aria-hidden="true">
      <path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1" />
      <path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1" />
    </svg>
  ),
  ear: (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" aria-hidden="true">
      <path d="M3 14v-2a9 9 0 0 1 18 0v2" />
      <rect x="3" y="14" width="5" height="7" rx="2" />
      <rect x="16" y="14" width="5" height="7" rx="2" />
    </svg>
  ),
  lock: (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" aria-hidden="true">
      <rect x="4" y="11" width="16" height="10" rx="2" />
      <path d="M8 11V7a4 4 0 0 1 8 0v4" />
    </svg>
  ),
};

function MiniClip({ name, color, time, text, className = "" }: { name: string; color: string; time: string; text: string; className?: string }) {
  return (
    <div className={`w-[200px] rounded-2xl border border-line bg-white p-3 text-left shadow-[0_8px_24px_-8px_rgb(18_24_38/0.18)] sm:w-[220px] ${className}`}>
      <div className="flex items-center gap-2">
        <span className="grid size-6 place-items-center rounded-full text-[10px] font-bold text-white" style={{ background: color }}>
          {name[0]}
        </span>
        <span className="text-xs font-semibold">{name}</span>
        <span className="ml-auto font-mono text-[10px] text-muted">{time}</span>
      </div>
      <p className="mt-2 text-xs leading-snug text-ink/75">{text}</p>
    </div>
  );
}

function MoreForYou() {
  return (
    <section id="more" className="scroll-mt-20 px-3 pb-20 sm:px-10 sm:pb-24">
      <Reveal className="flex flex-col items-center text-center">
        <IconTile size={60} background={palettes.sky.tile} label="Walkie icon">
          <WalkieMark size={48} colors={palettes.sky.mark} />
        </IconTile>
        <h2 className="mt-4 text-[30px] font-semibold tracking-[-0.03em] sm:text-[44px]">Walkie does more for you.</h2>
      </Reveal>

      <div className="mx-auto mt-10 grid max-w-[1020px] grid-cols-1 gap-4 sm:mt-12 md:grid-cols-3">
        <Reveal className="md:col-span-2" delay={0}>
          <Card label="What it does" icon={icon.wave} className="bg-gradient-to-b from-white to-[#eef4fb]">
            <div className="relative mx-auto mt-4 h-[190px] w-full max-w-[460px]">
              <MiniClip name="Grandma" color="#e8477c" time="0:08" text="Happy birthday beta! Call me after school ❤️" className="absolute left-0 top-6 -rotate-6" />
              <MiniClip name="Dad" color="#7b5cf0" time="0:05" text="Leaving office now, need anything?" className="absolute right-0 top-0 rotate-6" />
              <MiniClip name="You" color="#2f80d1" time="0:03" text="Milk and bread please!" className="absolute left-1/2 top-[86px] -translate-x-1/2" />
            </div>
            <CardTitle>
              The <span className="text-[#9aa4b2]">walkie</span> that
              <br /> keeps everyone close.
            </CardTitle>
          </Card>
        </Reveal>

        <Reveal delay={120}>
          <Card label="Invites" icon={icon.link} className="bg-gradient-to-b from-white to-[#edf8f2]">
            <div className="relative mt-6 flex flex-col gap-2">
              <div className="self-start rounded-2xl rounded-bl-md bg-[#f1f3f6] px-3 py-2 text-xs leading-snug">
                Talk to me on Walkie 📻
                <span className="mt-1 block font-mono text-[11px] text-blue">walkie://invite/8F3K2Q</span>
              </div>
              <div className="self-end rounded-2xl rounded-br-md bg-blue px-3 py-2 text-xs text-white">Joined! 🎉</div>
              <div className="mt-2 flex items-center gap-2 self-start rounded-full bg-white px-3 py-1.5 text-[11px] font-medium shadow-sm">
                <span className="size-2 rounded-full bg-[#34c27a]" /> You and Asha are connected
              </div>
            </div>
            <CardTitle>
              Bring your
              <br /> people in one tap.
            </CardTitle>
          </Card>
        </Reveal>

        <Reveal delay={0}>
          <Card label="Hands-free" icon={icon.ear} className="bg-gradient-to-b from-white to-[#f3effd]">
            <div className="mt-8 flex flex-col items-center gap-4">
              <div className="eq flex h-16 items-center gap-[5px] text-[#7b5cf0]" aria-hidden="true">
                {[14, 26, 40, 30, 52, 36, 22, 44, 28, 18, 34, 12].map((h, i) => (
                  <span key={i} className="w-[6px] rounded-full bg-current" style={{ height: h, animationDelay: `${-i * 0.11}s` }} />
                ))}
              </div>
              <span className="rounded-full bg-white px-3 py-1.5 text-xs font-medium shadow-sm">Auto-play is on</span>
            </div>
            <CardTitle>
              Hear replies
              <br /> without a tap.
            </CardTitle>
          </Card>
        </Reveal>

        <Reveal className="md:col-span-2" delay={120}>
          <Card label="Privacy" icon={icon.lock} className="bg-gradient-to-b from-white to-[#fff3ea]">
            <div className="mt-6 flex flex-wrap items-center gap-3">
              {["Only your friends can reach you", "Clips are private to the two of you", "Remove a friend any time"].map((t) => (
                <span key={t} className="flex items-center gap-2 rounded-full bg-white px-4 py-2 text-sm shadow-sm">
                  <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#1f9d5c" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <path d="m5 12 5 5 9-10" />
                  </svg>
                  {t}
                </span>
              ))}
            </div>
            <CardTitle>
              Private by default.
              <br /> <span className="text-[#9aa4b2]">Loud when it matters.</span>
            </CardTitle>
          </Card>
        </Reveal>
      </div>
    </section>
  );
}

/* ───────────────────────── How it works ───────────────────────── */

const steps = [
  { n: "01", title: "Sign up with your number", body: "Pick your country, type your number and name, then confirm with a 6-digit code." },
  { n: "02", title: "Invite your people", body: "Send a link over any chat, or add friends who are already on Walkie by their number." },
  { n: "03", title: "Hold and talk", body: "Pick a friend, hold the PUSH button, let go. They hear you in about a second." },
];

function HowItWorks() {
  return (
    <section id="how" className="scroll-mt-20 border-t border-line bg-white px-4 py-20 sm:px-10 sm:py-24">
      <div className="mx-auto max-w-[1020px]">
        <Reveal>
          <p className="font-mono text-xs uppercase tracking-[0.2em] text-blue">How it works</p>
          <h2 className="mt-3 max-w-[560px] text-[30px] font-semibold leading-[1.1] tracking-[-0.03em] sm:text-[44px]">
            On air in under a minute.
          </h2>
        </Reveal>
        <ol className="mt-10 grid gap-4 sm:mt-12 md:grid-cols-3">
          {steps.map((s, i) => (
            <Reveal as="li" key={s.n} delay={i * 120} className="rounded-[24px] bg-[#f6f7f9] p-6">
              <span className="font-mono text-sm text-blue">{s.n}</span>
              <h3 className="mt-6 text-xl font-semibold tracking-tight">{s.title}</h3>
              <p className="mt-2 leading-relaxed text-muted">{s.body}</p>
            </Reveal>
          ))}
        </ol>
      </div>
    </section>
  );
}

/* ───────────────────────── FAQ ───────────────────────── */

const faqs = [
  { q: "Is it live, like a real walkie-talkie?", a: "Each press sends a short voice clip that arrives in about a second. With auto-play on, it plays out loud on their phone while Walkie is open." },
  { q: "How do I add my family?", a: "Share your invite link or code from the Friends tab, or add anyone already on Walkie by their phone number." },
  { q: "Who can hear me?", a: "Only the friend whose channel you're talking on. Your clips are private to the two of you." },
];

function Faq() {
  return (
    <section id="faq" className="scroll-mt-20 border-t border-line bg-white px-4 pb-20 sm:px-10 sm:pb-24">
      <div className="mx-auto max-w-[760px] pt-16 sm:pt-20">
        <Reveal>
          <h2 className="text-center text-[30px] font-semibold tracking-[-0.03em] sm:text-[44px]">Good questions.</h2>
        </Reveal>
        <Reveal delay={100} className="mt-10 divide-y divide-line border-y border-line">
          {faqs.map((f, i) => (
            <details key={f.q} className="group py-5" open={i === 0}>
              <summary className="flex cursor-pointer list-none items-center justify-between gap-6 text-base font-medium sm:text-lg">
                {f.q}
                <span className="faq-sign grid size-8 shrink-0 place-items-center rounded-full bg-[#f1f3f6] text-xl text-blue transition-[rotate] duration-300">+</span>
              </summary>
              <p className="mt-3 max-w-[600px] leading-relaxed text-muted">{f.a}</p>
            </details>
          ))}
        </Reveal>
      </div>
    </section>
  );
}

/* ───────────────────────── CTA ───────────────────────── */

function Cta() {
  return (
    <section className="bg-white px-2 pb-2 sm:px-6 sm:pb-6">
      <Reveal y={40} className="relative overflow-hidden rounded-[22px] bg-blue px-5 py-16 text-center text-white sm:rounded-[28px] sm:py-20">
        <Sticker className="left-[6%] top-10 hidden lg:block" r={-12} pop={0.2} speed={0.1}><HeartSticker /></Sticker>
        <Sticker className="right-[6%] bottom-10 hidden lg:block" r={10} pop={0.3} bob={1} speed={0.08}><SmileySticker /></Sticker>
        <div className="mx-auto w-fit">
          <IconTile size={76} background="#ffffff" label="Walkie icon">
            <WalkieMark size={60} colors={palettes.paper.mark} />
          </IconTile>
        </div>
        <h2 className="mx-auto mt-6 max-w-[620px] text-[34px] font-semibold leading-[1.05] tracking-[-0.03em] sm:text-[56px]">
          Stay close. Talk often.
        </h2>
        <p className="mx-auto mt-4 max-w-[420px] text-base text-white/85 sm:text-lg">Made for family and friends, on iPhone and Android.</p>
        <StoreButtons tone="light" className="mt-8" />
      </Reveal>
    </section>
  );
}
