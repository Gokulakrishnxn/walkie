import type { Metadata } from "next";
import Link from "next/link";
import type { ReactNode } from "react";
import { Logo, Wordmark } from "@/components/brand/Logo";
import { directions } from "@/components/brand/Concepts";
import { IconTile, PeekMark, WalkieMark, palettes } from "@/components/brand/WalkieMark";

export const metadata: Metadata = { title: "Walkie — brand" };

const concepts = [
  { key: "sky", note: "Primary. White bubble on sky blue: friendly, reads instantly on any wallpaper." },
  { key: "night", note: "Dark mode / tinted. Blue bubble glows on ink, lime signal ball." },
  { key: "lime", note: "Loud. Ink bubble on lime, for stickers, merch and campaigns." },
  { key: "paper", note: "Light. Blue bubble on white, orange ball, for docs and invites." },
] as const;

export default function BrandPage() {
  return (
    <div className="mx-auto max-w-[1240px] px-3 py-3 sm:px-6 sm:py-6">
      <main className="overflow-hidden rounded-[28px] bg-[#f6f7f9] sm:rounded-[36px]">
        <header className="flex items-center justify-between px-5 py-6 sm:px-10">
          <Link href="/" aria-label="Walkie home">
            <Logo height={34} />
          </Link>
          <span className="font-mono text-xs uppercase tracking-[0.2em] text-muted">Brand · v1</span>
        </header>

        {/* Hero mark */}
        <section className="flex flex-col items-center px-5 pt-8 pb-20 text-center">
          <IconTile size={220} background={palettes.sky.tile} label="Walkie app icon, primary">
            <WalkieMark size={176} colors={palettes.sky.mark} />
          </IconTile>
          <h1 className="mt-10 text-[40px] font-semibold tracking-[-0.03em] sm:text-[52px]">
            A bubble that <span className="text-[#9aa4b2]">talks back.</span>
          </h1>
          <p className="mx-auto mt-4 max-w-[560px] text-lg leading-relaxed text-muted">
            The Walkie mark is a speech bubble and a walkie-talkie in one shape. The bubble is the message, the antenna and
            signal ball are the radio, and the two eyes are the people on the other end.
          </p>
          <Anatomy />
        </section>

        {/* Color concepts */}
        <Section eyebrow="App icon" title="Four colourways, one mark.">
          <div className="grid grid-cols-2 gap-6 md:grid-cols-4">
            {concepts.map(({ key, note }) => {
              const p = palettes[key];
              return (
                <figure key={key} className="flex flex-col items-center gap-4 rounded-[28px] bg-white p-6 text-center">
                  <IconTile size={150} background={p.tile} border={key === "paper" ? "#e2e7ee" : undefined} label={`Walkie icon, ${p.name}`}>
                    <WalkieMark size={120} colors={p.mark} />
                  </IconTile>
                  <figcaption>
                    <div className="font-semibold">
                      {p.name}
                      {key === "sky" && <span className="ml-2 rounded-full bg-blue-soft px-2 py-0.5 text-xs text-blue">Primary</span>}
                    </div>
                    <p className="mt-1 text-sm leading-snug text-muted">{note}</p>
                  </figcaption>
                </figure>
              );
            })}
          </div>
        </Section>

        {/* New directions */}
        <Section eyebrow="More ideas" title="Six other directions.">
          <div className="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3">
            {directions.map(({ key, name, note, Icon }, i) => (
              <figure key={key} className="flex flex-col gap-5 rounded-[28px] bg-white p-6">
                <div className="flex items-end gap-4">
                  <IconTile size={150} background="transparent" inset={0} border="#e2e7ee" label={`Walkie icon idea: ${name}`}>
                    <Icon size={150} />
                  </IconTile>
                  <div className="flex flex-col items-center gap-1.5">
                    <IconTile size={60} background="transparent" inset={0} border="#e2e7ee" label="">
                      <Icon size={60} />
                    </IconTile>
                    <span className="font-mono text-[10px] text-muted">60pt</span>
                  </div>
                </div>
                <figcaption>
                  <div className="flex items-baseline gap-2">
                    <span className="font-mono text-xs text-blue">{String(i + 1).padStart(2, "0")}</span>
                    <span className="text-lg font-semibold">{name}</span>
                  </div>
                  <p className="mt-1 text-sm leading-snug text-muted">{note}</p>
                </figcaption>
              </figure>
            ))}
          </div>
        </Section>

        {/* Alternate character */}
        <Section eyebrow="Alternate" title="Or let it peek.">
          <div className="flex flex-wrap items-center gap-8 rounded-[28px] bg-white p-8">
            <div className="flex gap-5">
              <IconTile size={150} background={palettes.sky.tile} inset={0} label="Walkie peek icon, sky">
                <PeekMark size={150} colors={{ body: "#ffffff", eye: "#121826", ball: "#ffd84d", waves: "#ffffff" }} />
              </IconTile>
              <IconTile size={150} background={palettes.night.tile} inset={0} label="Walkie peek icon, night">
                <PeekMark size={150} colors={{ body: "#4da3ff", eye: "#0b0f16", ball: "#b8f03c" }} />
              </IconTile>
            </div>
            <p className="max-w-[380px] leading-relaxed text-muted">
              The same character, rising up from the bottom edge like someone popping into the chat. More playful, but it
              loses the speech-bubble meaning, so it suits stickers and empty states better than the home screen.
            </p>
          </div>
        </Section>

        {/* Home screen test */}
        <Section eyebrow="In context" title="On the home screen.">
          <div className="grid gap-6 md:grid-cols-2">
            <HomeScreen dark={false} />
            <HomeScreen dark />
          </div>
          <div className="mt-6 flex flex-wrap items-end gap-6 rounded-[28px] bg-white p-6">
            {[120, 80, 60, 40, 29, 20].map((s) => (
              <div key={s} className="flex flex-col items-center gap-2">
                <IconTile size={s} background={palettes.sky.tile} label={`Walkie icon at ${s} points`}>
                  <WalkieMark size={s * 0.8} colors={palettes.sky.mark} waves={s >= 40} />
                </IconTile>
                <span className="font-mono text-[11px] text-muted">{s}pt</span>
              </div>
            ))}
            <p className="max-w-[260px] pb-1 text-sm text-muted">
              Below 40pt the radio waves drop out so the bubble and eyes stay crisp.
            </p>
          </div>
        </Section>

        {/* Logo */}
        <Section eyebrow="Logo" title="Lockups.">
          <div className="grid gap-4 md:grid-cols-2">
            <div className="grid min-h-[220px] place-items-center rounded-[28px] bg-white">
              <Logo height={64} />
            </div>
            <div className="grid min-h-[220px] place-items-center rounded-[28px] bg-[#0b0f16]">
              <Logo height={64} tone="light" />
            </div>
            <div className="grid min-h-[220px] place-items-center rounded-[28px] bg-blue">
              <span className="flex items-center gap-4">
                <WalkieMark size={72} colors={{ body: "#ffffff", eye: "#2f80d1", ball: "#ffd84d", waves: "#ffffff" }} />
                <Wordmark size={60} color="#ffffff" />
              </span>
            </div>
            <div className="grid min-h-[220px] place-items-center rounded-[28px] bg-[#cdfb5a]">
              <span className="flex items-center gap-4">
                <WalkieMark size={72} colors={palettes.lime.mark} />
                <Wordmark size={60} color="#121826" />
              </span>
            </div>
          </div>
        </Section>

        {/* Colours */}
        <Section eyebrow="Colour" title="Palette.">
          <div className="grid grid-cols-2 gap-4 md:grid-cols-5">
            {[
              ["Signal blue", "#2F80D1", "#fff"],
              ["Sky", "#6CBCFF", "#121826"],
              ["Ink", "#121826", "#fff"],
              ["Beacon yellow", "#FFD84D", "#121826"],
              ["Lime", "#B8F03C", "#121826"],
            ].map(([name, hex, fg]) => (
              <div key={hex} className="flex h-[150px] flex-col justify-end rounded-[24px] p-5" style={{ background: hex, color: fg }}>
                <div className="font-semibold">{name}</div>
                <div className="font-mono text-sm opacity-80">{hex}</div>
              </div>
            ))}
          </div>
        </Section>
      </main>
    </div>
  );
}

function Section({ eyebrow, title, children }: { eyebrow: string; title: string; children: ReactNode }) {
  return (
    <section className="border-t border-line px-5 py-16 sm:px-10">
      <p className="font-mono text-xs uppercase tracking-[0.2em] text-blue">{eyebrow}</p>
      <h2 className="mt-2 mb-8 text-[30px] font-semibold tracking-[-0.03em] sm:text-[38px]">{title}</h2>
      {children}
    </section>
  );
}

function Anatomy() {
  const parts = [
    ["Signal ball", "Someone is on air"],
    ["Antenna", "It's a radio, not a chat app"],
    ["Bubble", "Every press is a message"],
    ["Two eyes", "You and your people"],
  ];
  return (
    <div className="mt-10 flex flex-wrap justify-center gap-3">
      {parts.map(([a, b]) => (
        <span key={a} className="rounded-full bg-white px-4 py-2 text-sm shadow-sm">
          <span className="font-semibold">{a}</span> <span className="text-muted">· {b}</span>
        </span>
      ))}
    </div>
  );
}

const fakeApps = [
  "linear-gradient(160deg,#ff9a62,#ff5a1f)",
  "linear-gradient(160deg,#34c27a,#1f9d5c)",
  "linear-gradient(160deg,#9aa6ff,#5b5ff0)",
  "linear-gradient(160deg,#ffd84d,#f2b10c)",
  "linear-gradient(160deg,#ff7fa8,#e8477c)",
  "linear-gradient(160deg,#4a5568,#1c2433)",
  "linear-gradient(160deg,#7fe0ff,#2bb3e6)",
];

function HomeScreen({ dark }: { dark: boolean }) {
  return (
    <div
      className="rounded-[28px] p-8"
      style={{
        background: dark
          ? "radial-gradient(120% 90% at 20% 0%, #23324a 0%, #0b0f16 70%)"
          : "radial-gradient(120% 90% at 20% 0%, #dbe9ff 0%, #f4e9ff 55%, #ffeede 100%)",
      }}
    >
      <div className="grid grid-cols-4 gap-x-4 gap-y-5">
        {Array.from({ length: 8 }, (_, i) => {
          const isWalkie = i === 5;
          const p = dark ? palettes.night : palettes.sky;
          return (
            <div key={i} className="flex flex-col items-center gap-1.5">
              {isWalkie ? (
                <IconTile size={64} background={p.tile} label="Walkie on the home screen">
                  <WalkieMark size={52} colors={p.mark} />
                </IconTile>
              ) : (
                <div className="size-16 rounded-[14px] opacity-90" style={{ background: fakeApps[i % fakeApps.length] }} />
              )}
              <span className={`text-[11px] ${dark ? "text-white/85" : "text-ink/80"}`}>{isWalkie ? "Walkie" : " "}</span>
            </div>
          );
        })}
      </div>
    </div>
  );
}
