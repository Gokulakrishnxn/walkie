/* Alternative Walkie app-icon directions. Each draws its own full-bleed 100×100 artwork. */

type IconProps = { size: number };

/** 1 · The Button — a glossy, physical push-to-talk button with an "on air" LED. */
export function ButtonIcon({ size }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 100 100" aria-hidden="true">
      <defs>
        <linearGradient id="btn-bg" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#f6f8fb" />
          <stop offset="1" stopColor="#c7ced8" />
        </linearGradient>
        <linearGradient id="btn-well" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#0d121b" />
          <stop offset="1" stopColor="#2a3446" />
        </linearGradient>
        <radialGradient id="btn-cap" cx="0.4" cy="0.3" r="0.8">
          <stop offset="0" stopColor="#8fd0ff" />
          <stop offset="0.5" stopColor="#2f80d1" />
          <stop offset="1" stopColor="#174f99" />
        </radialGradient>
      </defs>
      <rect width="100" height="100" fill="url(#btn-bg)" />
      <circle cx="50" cy="54" r="33" fill="url(#btn-well)" />
      <circle cx="50" cy="56" r="26" fill="#0b3a72" />
      <circle cx="50" cy="52" r="26" fill="url(#btn-cap)" />
      <ellipse cx="44" cy="38" rx="14" ry="6" fill="#ffffff" opacity="0.35" />
      <g fill="none" stroke="#ffffff" strokeWidth="3.6" strokeLinecap="round">
        <rect x="45" y="40" width="10" height="17" rx="5" fill="#ffffff" stroke="none" />
        <path d="M39 52a11 11 0 0 0 22 0M50 63v4" />
      </g>
      <circle cx="80" cy="18" r="7" fill="#34c27a" opacity="0.3" />
      <circle cx="80" cy="18" r="4" fill="#34c27a" />
    </svg>
  );
}

/** 2 · Waveform — five voice bars, the sound of one press. */
export function WaveIcon({ size }: IconProps) {
  const bars = [62, 26, 46, 26, 62];
  return (
    <svg width={size} height={size} viewBox="0 0 100 100" aria-hidden="true">
      <rect width="100" height="100" fill="#121826" />
      {bars.map((h, i) => (
        <rect key={i} x={19 + i * 13} y={50 - h / 2} width="9" height={h} rx="4.5" fill="#b8f03c" />
      ))}
    </svg>
  );
}

/** 3 · Buddy — a little walkie-talkie whose screen is its face. */
export function BuddyIcon({ size }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 100 100" aria-hidden="true">
      <defs>
        <linearGradient id="buddy-bg" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#ffa36b" />
          <stop offset="1" stopColor="#ff5a1f" />
        </linearGradient>
      </defs>
      <rect width="100" height="100" fill="url(#buddy-bg)" />
      <rect x="58" y="10" width="9" height="28" rx="4.5" fill="#121826" />
      <rect x="19" y="50" width="8" height="20" rx="3" fill="#ffffff" />
      <rect x="25" y="30" width="50" height="62" rx="14" fill="#121826" />
      <rect x="32" y="38" width="36" height="24" rx="7" fill="#8ec5ff" />
      <ellipse cx="44" cy="50" rx="3.6" ry="5" fill="#0b2c55" />
      <ellipse cx="56" cy="50" rx="3.6" ry="5" fill="#0b2c55" />
      <path d="M46.5 56.5c2 1.6 5 1.6 7 0" stroke="#0b2c55" strokeWidth="2" strokeLinecap="round" fill="none" />
      <g stroke="#ffffff" strokeWidth="3" strokeLinecap="round" opacity="0.85">
        <path d="M38 71h24M38 78h24M38 85h24" />
      </g>
    </svg>
  );
}

/** 4 · Radio ghost — a soft spirit that floats between phones, antenna curl on top. */
export function GhostIcon({ size }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 100 100" aria-hidden="true">
      <defs>
        <linearGradient id="ghost-bg" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#eef3ff" />
          <stop offset="1" stopColor="#d3e0ff" />
        </linearGradient>
        <linearGradient id="ghost-body" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#9cc2ff" />
          <stop offset="1" stopColor="#3d5ff0" />
        </linearGradient>
      </defs>
      <rect width="100" height="100" fill="url(#ghost-bg)" />
      <path d="M57 22c1-8 7-13 14-13" stroke="#3d5ff0" strokeWidth="5" strokeLinecap="round" fill="none" />
      <circle cx="73" cy="9" r="6" fill="#ffd84d" />
      <path
        d="M22 92V50c0-17 12.5-29 28-29s28 12 28 29v42l-9.3-6.5L59.3 92 50 85.5 40.7 92l-9.4-6.5z"
        fill="url(#ghost-body)"
      />
      <ellipse cx="41" cy="54" rx="5" ry="8" fill="#ffffff" />
      <ellipse cx="59" cy="54" rx="5" ry="8" fill="#ffffff" />
    </svg>
  );
}

/** 5 · Pair — two bubbles mid-conversation: you and someone you love. */
export function PairIcon({ size }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 100 100" aria-hidden="true">
      <rect width="100" height="100" fill="#ffffff" />
      {/* them */}
      <path
        d="M62 18c13 0 23 8.5 23 20 0 6-2.6 11-7 14.6l3.5 9.4c.5 1.3-.9 2.5-2.1 1.8L68.6 57.3c-2.1.5-4.3.7-6.6.7-13 0-23-8.5-23-20s10-20 23-20z"
        fill="#ffd84d"
      />
      <ellipse cx="55" cy="38" rx="3.4" ry="5" fill="#121826" />
      <ellipse cx="68" cy="38" rx="3.4" ry="5" fill="#121826" />
      {/* you */}
      <path
        d="M40 38c15.5 0 27 10 27 23.5S55.5 85 40 85c-2.8 0-5.4-.3-7.9-.9L19 91c-1.4.7-2.9-.6-2.4-2.1l3.8-10.6C15.6 74 13 68 13 61.5 13 48 24.5 38 40 38z"
        fill="#2f80d1"
        stroke="#ffffff"
        strokeWidth="4"
      />
      <ellipse cx="32" cy="61" rx="4" ry="6" fill="#ffffff" />
      <ellipse cx="47" cy="61" rx="4" ry="6" fill="#ffffff" />
    </svg>
  );
}

/** 6 · Pixel radio — an 8-bit walkie with eyes, a nod to old-school handsets. */
export function PixelIcon({ size }: IconProps) {
  const map = [
    "......##...",
    "......##...",
    "......##...",
    ".#########.",
    ".#########.",
    ".##.###.##.",
    ".##.###.##.",
    ".#########.",
    ".#########.",
    ".##.....##.",
    ".#########.",
    ".##.....##.",
    ".#########.",
  ];
  const cell = 6;
  const ox = (100 - 11 * cell) / 2;
  const oy = (100 - 13 * cell) / 2;
  return (
    <svg width={size} height={size} viewBox="0 0 100 100" shapeRendering="crispEdges" aria-hidden="true">
      <rect width="100" height="100" fill="#2f80d1" />
      {map.flatMap((row, y) =>
        [...row].map((c, x) =>
          c === "#" ? <rect key={`${x}-${y}`} x={ox + x * cell} y={oy + y * cell} width={cell} height={cell} fill="#ffffff" /> : null,
        ),
      )}
      <rect x={ox + 7 * cell} y={oy} width={cell * 2} height={cell} fill="#ffd84d" />
    </svg>
  );
}

export const directions = [
  {
    key: "button",
    name: "The Button",
    Icon: ButtonIcon,
    note: "The one thing you do in Walkie, made physical: a glossy push-to-talk button with a green on-air light.",
  },
  {
    key: "wave",
    name: "Waveform",
    Icon: WaveIcon,
    note: "Five lime voice bars on ink: the sound of one press. Abstract and confident, the most 'tech brand' of the set.",
  },
  {
    key: "buddy",
    name: "Buddy",
    Icon: BuddyIcon,
    note: "A walkie-talkie whose screen is a smiling face. The most literal, and great for kids and grandparents.",
  },
  {
    key: "ghost",
    name: "Radio ghost",
    Icon: GhostIcon,
    note: "A friendly spirit that floats between phones. Soft and lovable, strong mascot potential.",
  },
  {
    key: "pair",
    name: "Pair",
    Icon: PairIcon,
    note: "Two bubbles mid-chat: you and someone you love. Says 'family & friends' at a glance.",
  },
  {
    key: "pixel",
    name: "Pixel radio",
    Icon: PixelIcon,
    note: "An 8-bit handset with eyes. Playful and nostalgic, very sticker-able.",
  },
] as const;
