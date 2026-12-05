"use client";

import { useEffect, useRef, useState } from "react";

/*
 * Hero demo: the app's Talk screen, a live walkie-talkie channel with Mom (~11s loop).
 *   1. Channel clear — "Mom is listening".
 *   2. A finger holds PUSH — "You're on air", lavender rings, timer.
 *   3. Let go — a beat of quiet.
 *   4. Mom keys up — "Mom is talking", lime rings; the button greys out.
 *   5. Clear again, and it loops.
 * Reduced motion (and the first paint) shows Mom talking, without the pulsing.
 */

type Air = "clear" | "sending" | "incoming";
type Scene = { air: Air; secs: number };

const POSTER: Scene = { air: "incoming", secs: 3 };

const LIME = "#DDF2B0";
const LAVENDER = "#A99BD9";
const INK = "#0B0B0F";

/* The same illustrated faces the iOS app uses (AvatarArt in DemoKit.swift), drawn on a 64-unit grid. */
type Hair = "short" | "long" | "bun" | "curly" | "cap" | "beard";
type Art = { bg: string; shirt: string; skin: string; hair: string; style: Hair };

const ART: Record<string, Art> = {
  Mom: { bg: "#F3E08A", shirt: "#111114", skin: "#8D5B3A", hair: "#1E1410", style: "bun" },
  Arjun: { bg: "#A8E3CF", shirt: "#2E6B5A", skin: "#E8B48A", hair: "#7A4A22", style: "curly" },
  Nila: { bg: "#C9B6F2", shirt: "#6E5BB8", skin: "#F2C29B", hair: "#3B2A20", style: "short" },
  Dad: { bg: "#DDF2B0", shirt: "#3F4A2A", skin: "#B97A50", hair: "#2B1D16", style: "beard" },
  Grandma: { bg: "#F6C9D6", shirt: "#111114", skin: "#F6D1B3", hair: "#0E1B2B", style: "cap" },
  Priya: { bg: "#B9D7F5", shirt: "#111114", skin: "#C68B5E", hair: "#1E1410", style: "long" },
};

const PEOPLE = [
  { name: "Mom", online: true },
  { name: "Arjun", online: true },
  { name: "Nila", online: false },
  { name: "Dad", online: false },
  { name: "Grandma", online: true },
];
const ME = { name: "Priya" };

function useStory(active: boolean) {
  const [scene, setScene] = useState<Scene>(POSTER);

  useEffect(() => {
    if (!active || window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    let cancelled = false;
    const timers: number[] = [];
    const at = (ms: number, fn: () => void) => timers.push(window.setTimeout(() => !cancelled && fn(), ms));

    const run = () => {
      setScene({ air: "clear", secs: 0 });
      // You hold PUSH.
      at(1600, () => setScene({ air: "sending", secs: 0 }));
      at(2600, () => setScene({ air: "sending", secs: 1 }));
      at(3600, () => setScene({ air: "sending", secs: 2 }));
      at(4600, () => setScene({ air: "sending", secs: 3 }));
      // Let go.
      at(5000, () => setScene({ air: "clear", secs: 0 }));
      // Mom answers.
      at(6100, () => setScene({ air: "incoming", secs: 0 }));
      at(7100, () => setScene({ air: "incoming", secs: 1 }));
      at(8100, () => setScene({ air: "incoming", secs: 2 }));
      at(9100, () => setScene({ air: "incoming", secs: 3 }));
      at(9600, () => setScene({ air: "clear", secs: 0 }));
      at(11400, run);
    };
    run();

    return () => {
      cancelled = true;
      timers.forEach(clearTimeout);
    };
  }, [active]);

  return scene;
}

function Face({ name, size }: { name: string; size: number }) {
  const a = ART[name];
  const top = <path d="M19.5 29a12.5 12.5 0 0 1 25 0Z" fill={a.hair} />;
  return (
    <svg width={size} height={size} viewBox="0 0 64 64" className="shrink-0 rounded-full" aria-hidden="true">
      <circle cx="32" cy="32" r="32" fill={a.bg} />
      <ellipse cx="32" cy="66" rx="21" ry="18" fill={a.shirt} />
      <rect x="28.5" y="39" width="7" height="10" rx="2" fill={a.skin} />
      {a.style === "long" && <rect x="18.5" y="21" width="27" height="30" rx="11" fill={a.hair} />}
      <circle cx="32" cy="30" r="11" fill={a.skin} />
      {a.style !== "beard" && a.style !== "curly" && top}
      {a.style === "bun" && <circle cx="32" cy="14" r="5" fill={a.hair} />}
      {a.style === "curly" &&
        [[21, 26], [25, 20], [32, 17], [39, 20], [43, 26]].map(([x, y]) => <circle key={x} cx={x} cy={y} r="5.5" fill={a.hair} />)}
      {a.style === "cap" && <rect x="39" y="25.25" width="12" height="3.5" rx="1.75" fill={a.hair} />}
      {a.style === "beard" && <path d="M43 32a11 11 0 0 1-22 0Z" fill={a.hair} />}
      <circle cx="28" cy="30" r="1.5" fill={INK} />
      <circle cx="36" cy="30" r="1.5" fill={INK} />
      <path d="M28.5 34.5Q32 37.5 35.5 34.5" fill="none" stroke={a.style === "beard" ? "#fff" : INK} strokeWidth="1.6" strokeLinecap="round" />
    </svg>
  );
}

function LiveBars({ color }: { color: string }) {
  return (
    <span className="eq inline-flex h-4 items-center gap-[2px]" aria-hidden="true">
      {Array.from({ length: 12 }, (_, i) => (
        <span
          key={i}
          className="w-[2px] rounded-full"
          style={{ height: 6 + ((i * 5) % 10), background: color, animationDelay: `${-(i * 0.13).toFixed(2)}s` }}
        />
      ))}
    </span>
  );
}

function Icon({ d, size = 14, fill = false }: { d: string; size?: number; fill?: boolean }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill={fill ? "currentColor" : "none"} stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d={d} />
    </svg>
  );
}

const ICONS = {
  mic: "M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3ZM5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21",
  lock: "M7 11V8a5 5 0 0 1 9.6-2M5 11h14v10H5z",
  speaker: "M4 9v6h4l5 4V5L8 9H4ZM16.5 8.5a5 5 0 0 1 0 7M19 6a8.5 8.5 0 0 1 0 12",
  home: "M4 11 12 4l8 7v9h-5v-6H9v6H4z",
  friends: "M9 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7ZM2.5 20a6.5 6.5 0 0 1 13 0M16 4.5a3.5 3.5 0 0 1 0 6.5M18 14a6 6 0 0 1 3.5 6",
  profile: "M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM4 21a8 8 0 0 1 16 0",
  antenna: "M12 12v9M8.5 8.5a5 5 0 0 0 0 7M15.5 8.5a5 5 0 0 1 0 7M5.5 5.5a9 9 0 0 0 0 13M18.5 5.5a9 9 0 0 1 0 13",
};

/** A CSS iPhone running Walkie's Talk screen: a live push-to-talk channel with Mom. */
export function PhoneMockup() {
  const ref = useRef<HTMLDivElement>(null);
  const [inView, setInView] = useState(false);

  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    const io = new IntersectionObserver(([e]) => setInView(e.isIntersecting), { threshold: 0.3 });
    io.observe(el);
    return () => io.disconnect();
  }, []);

  const s = useStory(inView);
  const sending = s.air === "sending";
  const incoming = s.air === "incoming";
  const active = sending || incoming;
  const tint = sending ? LAVENDER : LIME;
  const mom = PEOPLE[0];

  const title = sending ? "You're on air" : incoming ? "Mom is talking" : "Channel clear";
  const hint = sending ? "Let go to stop" : incoming ? "Wait for Mom to finish" : "Hold to talk";

  return (
    <div
      ref={ref}
      className="relative h-[600px] w-[296px] rounded-[54px] bg-gradient-to-b from-[#3a3a40] via-[#1c1c1e] to-[#3a3a40] p-[3px] shadow-[0_40px_80px_-20px_rgb(18_24_38/0.45),0_12px_24px_-8px_rgb(18_24_38/0.25)]"
      role="img"
      aria-label="Walkie's Talk screen: you hold the push button and go on air to Mom, then Mom's voice comes through live while your button waits"
    >
      <div className="h-full w-full rounded-[51px] bg-black p-[9px]">
        <div className="relative flex h-full w-full flex-col overflow-hidden rounded-[43px] bg-black text-white">
          {/* status bar + dynamic island */}
          <div className="flex items-center justify-between px-6 pt-3.5 text-[11px] font-semibold">
            <span>9:41</span>
            <span className="h-[24px] w-[84px] rounded-full bg-[#111]" />
            <span className="flex items-center gap-1">
              <span className="h-[9px] w-[18px] rounded-[3px] border border-white/80 p-[1px]">
                <span className="block h-full w-3/4 rounded-[1px] bg-white" />
              </span>
            </span>
          </div>

          {/* header */}
          <div className="flex items-start justify-between px-4 pt-4">
            <div>
              <div className="text-[22px] font-bold leading-none tracking-tight">Talk</div>
              <div className="mt-1 text-[10px] font-medium text-white/55">3 friends on air</div>
            </div>
            <span className="flex h-6 items-center gap-1 rounded-full px-2 text-[9px] font-semibold" style={{ color: LIME, background: "rgb(221 242 176 / 0.12)" }}>
              <Icon d={ICONS.antenna} size={10} />
              Connected
            </span>
          </div>

          {/* channels */}
          <div className="flex gap-[11px] px-4 pt-3">
            {PEOPLE.map((p, i) => (
              <div key={p.name} className="flex flex-col items-center gap-1">
                <span
                  className="relative rounded-full p-[2px]"
                  style={{ boxShadow: `0 0 0 ${i === 0 ? 2 : 1}px ${i === 0 ? LIME : "rgb(255 255 255 / 0.12)"}`, opacity: p.online || i === 0 ? 1 : 0.55 }}
                >
                  <Face name={p.name} size={36} />
                  {p.online && <span className="absolute -bottom-px -right-px size-2.5 rounded-full border-2 border-black bg-[#23B26D]" />}
                </span>
                <span className={`text-[8px] ${i === 0 ? "font-bold text-white" : "font-medium text-white/55"}`}>{p.name}</span>
              </div>
            ))}
          </div>

          {/* radio */}
          <div className="relative flex flex-1 flex-col items-center justify-center">
            <div className="relative grid size-[200px] place-items-center">
              {[120, 158, 196].map((d) => (
                <span key={d} className="absolute rounded-full border border-white/[0.07]" style={{ width: d, height: d }} />
              ))}
              <span
                className="absolute size-[200px] rounded-full transition-opacity duration-500"
                style={{ background: `radial-gradient(circle, ${tint}55 0%, transparent 70%)`, opacity: active ? 1 : 0 }}
              />
              {[0, 1, 2].map((i) => (
                <span
                  key={`${s.air}-${i}`}
                  className={`absolute size-[92px] rounded-full ${active ? "radio-pulse" : "opacity-0"}`}
                  style={{ background: tint, animationDelay: `${i * 0.8}s` }}
                />
              ))}
              <span
                className="relative rounded-full p-[3px] transition-[box-shadow,transform] duration-500"
                style={{ boxShadow: `0 0 0 ${active ? 2.5 : 1}px ${active ? tint : "rgb(255 255 255 / 0.15)"}`, transform: active ? "scale(1.04)" : "none" }}
              >
                <Face name={sending ? ME.name : mom.name} size={86} />
              </span>
            </div>

            <div className="mt-1 text-[17px] font-bold tracking-tight transition-opacity">{title}</div>
            <div className="mt-1.5 flex h-4 items-center gap-2 text-[11px] font-semibold">
              {active ? (
                <>
                  <LiveBars color={tint} />
                  <span className="font-mono tabular-nums" style={{ color: tint }}>
                    0:0{s.secs}
                  </span>
                </>
              ) : (
                <span className="font-medium text-white/55">Mom is listening</span>
              )}
            </div>
          </div>

          {/* controls */}
          <div className="flex flex-col items-center pb-3">
            <span className="mb-2 text-[9px] font-medium text-white/55">{hint}</span>
            <div className="flex w-full items-center justify-between px-8">
              <span className="grid size-10 place-items-center rounded-full bg-white/10">
                <Icon d={ICONS.lock} size={15} />
              </span>
              <span className="relative grid size-[68px] place-items-center">
                <span
                  className="relative grid size-[68px] place-items-center rounded-full transition-[transform,opacity,background] duration-300"
                  style={{
                    background: sending ? LAVENDER : "linear-gradient(#3A3A40, #0B0B0F)",
                    boxShadow: sending ? `0 10px 26px -4px ${LAVENDER}` : "0 0 0 1px rgb(255 255 255 / 0.16), 0 0 26px rgb(169 155 217 / 0.25)",
                    transform: sending ? "scale(.93)" : "none",
                    opacity: incoming ? 0.4 : 1,
                    color: sending ? INK : "#fff",
                  }}
                >
                  <span className="flex flex-col items-center gap-0.5">
                    <Icon d={ICONS.mic} size={20} />
                    <span className="text-[6.5px] font-black tracking-[0.18em]">{sending ? "ON AIR" : "PUSH"}</span>
                  </span>
                </span>
                {/* the finger */}
                <span
                  aria-hidden="true"
                  className="pointer-events-none absolute size-11 rounded-full border-2 border-white/80 bg-white/30 shadow-[0_4px_14px_rgb(0_0_0/0.35)] backdrop-blur-[2px] transition-[opacity,transform] duration-300"
                  style={{
                    opacity: sending ? 1 : 0,
                    transform: sending ? "translate(6px, 6px) scale(1)" : "translate(26px, 36px) scale(1.3)",
                  }}
                />
              </span>
              <span className="grid size-10 place-items-center rounded-full bg-white/10">
                <Icon d={ICONS.speaker} size={15} />
              </span>
            </div>

            {/* tab bar */}
            <div className="mt-3 flex w-[248px] items-center justify-between rounded-full bg-[#1c1c1e] px-2 py-1.5">
              {[
                { label: "Home", d: ICONS.home },
                { label: "Talk", d: ICONS.mic },
                { label: "Friends", d: ICONS.friends },
                { label: "Profile", d: ICONS.profile },
              ].map((t) => (
                <span
                  key={t.label}
                  className={`flex w-[56px] flex-col items-center gap-0.5 rounded-full py-1 text-[7.5px] font-semibold ${t.label === "Talk" ? "bg-black text-white" : "text-white/75"}`}
                >
                  <Icon d={t.d} size={13} />
                  {t.label}
                </span>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
