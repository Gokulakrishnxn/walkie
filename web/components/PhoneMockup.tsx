"use client";

import { useEffect, useRef, useState, type ReactNode } from "react";
import { WalkieMark, palettes } from "./brand/WalkieMark";

/*
 * Hero demo, one story in five beats (~14s loop):
 *   1. Mom asks who's coming to dinner.        (poster context)
 *   2. A finger holds the big button — "Talking 0:01…0:03".
 *   3. Release: your clip grows into the thread, pushing Mom's up.
 *   4. "Mom is talking…" — her reply lands and plays itself.
 *   5. Payoff holds, then the new clips fold away and it begins again.
 * Reduced motion (and the first paint) shows the finished conversation.
 */

type Scene = {
  pressing: boolean;
  secs: number;
  sent: boolean;
  momTalking: boolean;
  reply: boolean;
  playing: boolean;
  played: boolean;
};

const START: Scene = { pressing: false, secs: 0, sent: false, momTalking: false, reply: false, playing: false, played: false };
const POSTER: Scene = { pressing: false, secs: 0, sent: true, momTalking: false, reply: true, playing: false, played: true };

function Wave({ seed, light = false, bars = 16 }: { seed: number; light?: boolean; bars?: number }) {
  return (
    <span className="flex h-5 items-center gap-[2px]" aria-hidden="true">
      {Array.from({ length: bars }, (_, i) => (
        <span
          key={i}
          className={`w-[2.5px] shrink-0 rounded-full ${light ? "bg-white/90" : "bg-current"}`}
          style={{ height: 5 + ((i * 7 + seed * 13) % 15) }}
        />
      ))}
    </span>
  );
}

/** Height-animating wrapper: rows above are carried, never jump. */
function Grow({ open, children }: { open: boolean; children: ReactNode }) {
  return (
    <div
      className="grid transition-[grid-template-rows] duration-500 ease-[cubic-bezier(.2,.7,.2,1)]"
      style={{ gridTemplateRows: open ? "1fr" : "0fr" }}
    >
      <div className="min-h-0 overflow-hidden">
        <div
          className="pt-3 transition-[opacity,transform] duration-500 ease-[cubic-bezier(.2,.7,.2,1)]"
          style={{ opacity: open ? 1 : 0, transform: open ? "none" : "translateY(10px) scale(.96)" }}
        >
          {children}
        </div>
      </div>
    </div>
  );
}

function Avatar({ name, color }: { name: string; color: string }) {
  return (
    <span className="grid size-7 shrink-0 place-items-center rounded-full text-[11px] font-bold text-white" style={{ background: color }}>
      {name[0]}
    </span>
  );
}

function PlayDot({ playing, onBlue = false }: { playing: boolean; onBlue?: boolean }) {
  return (
    <span className={`grid size-5 shrink-0 place-items-center rounded-full ${onBlue ? "bg-white" : "bg-blue"}`}>
      {playing ? (
        <span className="flex gap-[2px]">
          <span className={`h-2 w-[2px] rounded ${onBlue ? "bg-blue" : "bg-white"}`} />
          <span className={`h-2 w-[2px] rounded ${onBlue ? "bg-blue" : "bg-white"}`} />
        </span>
      ) : (
        <span className={`ml-[1px] block size-0 border-y-[4px] border-l-[6px] border-y-transparent ${onBlue ? "border-l-blue" : "border-l-white"}`} />
      )}
    </span>
  );
}

function Incoming({
  name,
  color,
  seed,
  time,
  caption,
  playing = false,
  progress = 0,
  fresh = false,
}: {
  name: string;
  color: string;
  seed: number;
  time: string;
  caption: string;
  playing?: boolean;
  progress?: number;
  fresh?: boolean;
}) {
  return (
    <div className="flex flex-col items-start gap-1">
      <span className="pl-9 text-[10px] font-medium text-muted">{name}</span>
      <div className="flex items-end gap-2">
        <Avatar name={name} color={color} />
        <div
          className={`rounded-2xl rounded-bl-md bg-white px-3 py-2 shadow-[0_1px_2px_rgb(18_24_38/0.06)] ring-2 transition-[box-shadow] duration-500 ${
            fresh ? "ring-blue/40" : "ring-transparent"
          }`}
        >
          <div className="flex items-center gap-2">
            <PlayDot playing={playing} />
            <span className="relative text-ink/30">
              <Wave seed={seed} />
              <span
                className="absolute inset-y-0 left-0 overflow-hidden text-blue transition-[width] ease-linear"
                style={{ width: `${progress * 100}%`, transitionDuration: progress === 1 ? "2600ms" : "0ms" }}
              >
                <Wave seed={seed} />
              </span>
            </span>
            <span className="font-mono text-[10px] text-muted">{time}</span>
          </div>
          <p className="mt-1 max-w-[150px] text-[11px] leading-snug text-ink/80">{caption}</p>
        </div>
      </div>
    </div>
  );
}

function Outgoing({ seed, time, caption }: { seed: number; time: string; caption: string }) {
  return (
    <div className="flex justify-end">
      <div className="rounded-2xl rounded-br-md bg-blue px-3 py-2 text-white">
        <div className="flex items-center gap-2">
          <PlayDot playing={false} onBlue />
          <Wave seed={seed} light />
          <span className="font-mono text-[10px] text-white/85">{time}</span>
        </div>
        <p className="mt-1 max-w-[150px] text-[11px] leading-snug text-white/90">{caption}</p>
      </div>
    </div>
  );
}

function Equaliser({ className = "" }: { className?: string }) {
  return (
    <span className={`eq inline-flex h-3 items-center gap-[2px] ${className}`} aria-hidden="true">
      {[0, 1, 2, 3].map((i) => (
        <span key={i} className="h-3 w-[2px] rounded-full bg-current" />
      ))}
    </span>
  );
}

function useStory(active: boolean) {
  const [scene, setScene] = useState<Scene>(POSTER);

  useEffect(() => {
    // Reduced motion never starts the loop, so the scene stays on its POSTER frame.
    if (!active || window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    let cancelled = false;
    const timers: number[] = [];
    const at = (ms: number, fn: () => void) => timers.push(window.setTimeout(() => !cancelled && fn(), ms));
    const set = (patch: Partial<Scene>) => setScene((s) => ({ ...s, ...patch }));

    const run = () => {
      // Reset with a visible cause: the new clips fold back out of the thread.
      set({ reply: false, momTalking: false, playing: false, played: false });
      at(450, () => set({ sent: false }));
      at(1000, () => setScene(START));
      // Beat 2 — hold to talk.
      at(2000, () => set({ pressing: true, secs: 0 }));
      at(3000, () => set({ secs: 1 }));
      at(4000, () => set({ secs: 2 }));
      at(5000, () => set({ secs: 3 }));
      // Beat 3 — let go, it's sent.
      at(5300, () => set({ pressing: false, sent: true }));
      // Beat 4 — Mom answers, and it plays on its own.
      at(6900, () => set({ momTalking: true }));
      at(9000, () => set({ momTalking: false, reply: true }));
      at(9500, () => set({ playing: true }));
      at(12100, () => set({ playing: false, played: true }));
      // Beat 5 — payoff holds, then loop.
      at(15000, run);
    };
    run();

    return () => {
      cancelled = true;
      timers.forEach(clearTimeout);
    };
  }, [active]);

  return scene;
}

/** A CSS iPhone running a scripted Walkie conversation in the Family channel. */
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
  const label = s.pressing ? `Talking · 0:0${s.secs}` : s.sent && !s.reply && !s.momTalking ? "Sent to Family" : "Hold to talk";

  return (
    <div
      ref={ref}
      className="relative h-[600px] w-[296px] rounded-[54px] bg-gradient-to-b from-[#d9dee6] via-[#b9c1cd] to-[#d9dee6] p-[3px] shadow-[0_40px_80px_-20px_rgb(18_24_38/0.35),0_12px_24px_-8px_rgb(18_24_38/0.2)]"
      role="img"
      aria-label="Walkie app demo: you hold the blue button to send a voice clip to the Family channel, and Mom's spoken reply arrives and plays automatically"
    >
      <div className="h-full w-full rounded-[51px] bg-[#0b0f16] p-[9px]">
        <div className="relative flex h-full w-full flex-col overflow-hidden rounded-[43px] bg-[#f4f6f9]">
          {/* dynamic island — grows a live pill while Mom talks */}
          <div
            className={`absolute left-1/2 top-3 z-10 flex h-[26px] -translate-x-1/2 items-center justify-between rounded-full bg-[#0b0f16] px-2.5 transition-[width] duration-500 ease-[cubic-bezier(.2,.7,.2,1)] ${
              s.momTalking || s.playing ? "w-[150px]" : "w-[88px]"
            }`}
          >
            <span className={`transition-opacity duration-300 ${s.momTalking || s.playing ? "opacity-100 delay-200" : "opacity-0"}`}>
              <span className="grid size-4 place-items-center rounded-full bg-[#ff8a3d] text-[8px] font-bold text-white">M</span>
            </span>
            <span className={`text-[#34c27a] transition-opacity duration-300 ${s.momTalking || s.playing ? "opacity-100 delay-200" : "opacity-0"}`}>
              <Equaliser />
            </span>
          </div>

          {/* header */}
          <div className="flex items-center justify-between px-4 pt-12 pb-2">
            <span className="grid size-7 place-items-center rounded-full bg-white text-muted shadow-sm">
              <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" aria-hidden="true">
                <path d="M15 5 8 12l7 7" />
              </svg>
            </span>
            <div className="text-center">
              <div className="text-[13px] font-semibold">Family</div>
              <div className="flex items-center justify-center gap-1 text-[9px] font-medium text-[#1f9d5c]">
                <span className="size-1.5 rounded-full bg-[#34c27a]" /> 4 on air
              </div>
            </div>
            <span className="size-7" />
          </div>

          {/* thread: newest at the bottom; older clips are carried up and fade under the header */}
          <div
            className="flex flex-1 flex-col justify-end overflow-hidden px-3 pb-3"
            style={{ maskImage: "linear-gradient(to bottom, transparent 0, #000 28px)" }}
          >
            <Incoming name="Dad" color="#7b5cf0" seed={9} time="0:06" caption="Leaving office now, need anything?" />
            <div className="pt-3">
              <Incoming name="Mom" color="#ff8a3d" seed={2} time="0:04" caption="Dinner's ready! Who's coming down?" />
            </div>
            <Grow open={s.sent}>
              <Outgoing seed={5} time="0:03" caption="Coming! Two minutes 🏃" />
            </Grow>
            <Grow open={s.momTalking}>
              <div className="flex items-center gap-1.5 pl-9 text-[10px] text-muted">
                <span className="text-[#ff8a3d]">
                  <Equaliser />
                </span>
                Mom is talking…
              </div>
            </Grow>
            <Grow open={s.reply}>
              <Incoming
                name="Mom"
                color="#ff8a3d"
                seed={4}
                time="0:03"
                caption="Yay! Saving you the last roti 😄"
                playing={s.playing}
                progress={s.playing || s.played ? 1 : 0}
                fresh={s.playing}
              />
            </Grow>
          </div>

          {/* push-to-talk */}
          <div className="relative flex flex-col items-center gap-2 rounded-t-[28px] bg-white pt-3 pb-5">
            <span className={`flex h-4 items-center gap-1.5 text-[10px] font-semibold ${s.pressing ? "text-blue" : s.sent && !s.reply ? "text-[#1f9d5c]" : "text-blue"}`}>
              {s.pressing && <Equaliser />}
              {label}
            </span>
            <div className="relative grid size-[96px] place-items-center">
              <span className={`ptt-ring absolute inset-0 rounded-full bg-blue/25 ${s.pressing ? "[animation-duration:1s]" : ""}`} />
              <span
                className="absolute inset-2 rounded-full bg-blue/15 transition-transform duration-300"
                style={{ transform: s.pressing ? "scale(1.18)" : "none" }}
              />
              <span
                className="relative grid size-[70px] place-items-center rounded-full bg-blue shadow-[0_10px_20px_-6px_rgb(47_128_209/0.7)] transition-transform duration-200"
                style={{ transform: s.pressing ? "scale(.92)" : "none" }}
              >
                <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="#fff" strokeWidth="2.4" strokeLinecap="round" aria-hidden="true">
                  <rect x="9" y="3" width="6" height="11" rx="3" />
                  <path d="M5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21" />
                </svg>
              </span>
              {/* the finger */}
              <span
                aria-hidden="true"
                className="pointer-events-none absolute size-12 rounded-full border-2 border-white/80 bg-white/35 shadow-[0_4px_14px_rgb(18_24_38/0.25)] backdrop-blur-[2px] transition-[opacity,transform] duration-300"
                style={{
                  opacity: s.pressing ? 1 : 0,
                  transform: s.pressing ? "translate(8px, 8px) scale(1)" : "translate(30px, 40px) scale(1.3)",
                }}
              />
            </div>
            <span className="mt-1 h-1 w-24 rounded-full bg-ink/80" />
          </div>

          {/* subtle brand mark watermark in the header */}
          <span className="absolute right-4 top-[52px] opacity-90" aria-hidden="true">
            <WalkieMark size={22} colors={palettes.paper.mark} waves={false} />
          </span>
        </div>
      </div>
    </div>
  );
}
