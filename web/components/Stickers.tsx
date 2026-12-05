/* Die-cut style stickers: every shape has a thick white outline, shadowed by the .sticker class. */

const W = { stroke: "#ffffff", strokeWidth: 6, strokeLinejoin: "round" as const, paintOrder: "stroke" as const };

export function OverSticker() {
  return (
    <svg width="118" height="92" viewBox="0 0 118 92" aria-hidden="true">
      <rect x="6" y="6" width="106" height="80" rx="10" fill="#2f80d1" {...W} />
      <text x="59" y="40" textAnchor="middle" fontFamily="var(--font-geist-sans)" fontWeight="900" fontSize="24" fill="#fff">
        OVER
      </text>
      <text x="59" y="70" textAnchor="middle" fontFamily="var(--font-geist-sans)" fontWeight="900" fontSize="30" fill="#fff">
        &amp; OUT
      </text>
    </svg>
  );
}

export function SmileySticker() {
  return (
    <svg width="76" height="76" viewBox="0 0 76 76" aria-hidden="true">
      <circle cx="38" cy="38" r="32" fill="#ffd84d" {...W} />
      <ellipse cx="28" cy="32" rx="3.5" ry="5" fill="#3b2a00" />
      <ellipse cx="48" cy="32" rx="3.5" ry="5" fill="#3b2a00" />
      <path d="M24 44c7 9 21 9 28 0" stroke="#3b2a00" strokeWidth="4" strokeLinecap="round" fill="none" />
    </svg>
  );
}

export function HeartSticker() {
  return (
    <svg width="76" height="70" viewBox="0 0 76 70" aria-hidden="true">
      <path
        d="M38 64S6 45 6 24C6 13 14 6 23 6c7 0 12 4 15 9 3-5 8-9 15-9 9 0 17 7 17 18 0 21-32 40-32 40z"
        fill="#f05a6a"
        {...W}
      />
      <path d="M20 20c2-4 6-5 9-4" stroke="#ffc1c8" strokeWidth="4" strokeLinecap="round" fill="none" />
    </svg>
  );
}

export function BubbleSticker() {
  return (
    <svg width="78" height="74" viewBox="0 0 78 74" aria-hidden="true">
      <path d="M39 6c18 0 33 12 33 28S57 62 39 62c-4 0-7 0-11-2L10 68l5-14C9 49 6 42 6 34 6 18 21 6 39 6z" fill="#34c27a" {...W} />
      <circle cx="26" cy="34" r="4" fill="#fff" />
      <circle cx="39" cy="34" r="4" fill="#fff" />
      <circle cx="52" cy="34" r="4" fill="#fff" />
    </svg>
  );
}

export function PinSticker() {
  return (
    <svg width="64" height="80" viewBox="0 0 64 80" aria-hidden="true">
      <path d="M32 74S6 46 6 30a26 26 0 0 1 52 0c0 16-26 44-26 44z" fill="#ff8a3d" {...W} />
      <circle cx="32" cy="30" r="10" fill="#fff" />
    </svg>
  );
}

export function HouseSticker() {
  return (
    <svg width="78" height="74" viewBox="0 0 78 74" aria-hidden="true">
      <path d="M8 34 39 8l31 26v32H8z" fill="#8ec5ff" {...W} />
      <path d="M8 34 39 8l31 26" fill="none" stroke="#2f80d1" strokeWidth="5" strokeLinecap="round" strokeLinejoin="round" />
      <rect x="31" y="44" width="16" height="22" rx="3" fill="#2f80d1" />
    </svg>
  );
}

export function MicSticker() {
  return (
    <svg width="66" height="84" viewBox="0 0 66 84" aria-hidden="true">
      <rect x="19" y="6" width="28" height="46" rx="14" fill="#7b5cf0" {...W} />
      <path d="M10 40a23 23 0 0 0 46 0" stroke="#7b5cf0" strokeWidth="6" fill="none" strokeLinecap="round" />
      <path d="M33 63v12" stroke="#7b5cf0" strokeWidth="6" strokeLinecap="round" />
      <path d="M26 18h14M26 26h14" stroke="#c9bbff" strokeWidth="3.5" strokeLinecap="round" />
    </svg>
  );
}

export function TenFourSticker() {
  return (
    <svg width="96" height="60" viewBox="0 0 96 60" aria-hidden="true">
      <rect x="6" y="6" width="84" height="48" rx="24" fill="#121826" {...W} />
      <circle cx="28" cy="30" r="6" fill="#34c27a" />
      <text x="58" y="37" textAnchor="middle" fontFamily="var(--font-geist-mono)" fontWeight="700" fontSize="19" fill="#fff">
        10-4
      </text>
    </svg>
  );
}

/** A chunky, slightly 3D handheld radio, the "prop" next to the phone. */
export function RadioProp() {
  return (
    <svg width="120" height="200" viewBox="0 0 120 200" aria-hidden="true">
      <defs>
        <linearGradient id="radio-body" x1="0" x2="1">
          <stop offset="0" stopColor="#2a3446" />
          <stop offset="0.55" stopColor="#1a2130" />
          <stop offset="1" stopColor="#0d121b" />
        </linearGradient>
      </defs>
      <rect x="66" y="4" width="12" height="54" rx="6" fill="#0d121b" />
      <rect x="18" y="46" width="84" height="148" rx="20" fill="url(#radio-body)" />
      <rect x="18" y="46" width="84" height="148" rx="20" fill="none" stroke="#3b475c" strokeWidth="2" />
      <rect x="32" y="64" width="56" height="34" rx="8" fill="#8ec5ff" />
      <text x="60" y="87" textAnchor="middle" fontFamily="var(--font-geist-mono)" fontWeight="700" fontSize="14" fill="#0d3a66">
        CH 07
      </text>
      <g fill="#0d121b">
        {[0, 1, 2, 3, 4].map((i) => (
          <rect key={i} x="32" y={112 + i * 12} width="56" height="5" rx="2.5" />
        ))}
      </g>
      <rect x="10" y="92" width="10" height="40" rx="4" fill="#2f80d1" />
    </svg>
  );
}

/** Over-ear headphones prop. */
export function HeadphonesProp() {
  return (
    <svg width="150" height="120" viewBox="0 0 150 120" aria-hidden="true">
      <defs>
        <linearGradient id="cup" x1="0" x2="0" y1="0" y2="1">
          <stop offset="0" stopColor="#3a4a63" />
          <stop offset="1" stopColor="#151c29" />
        </linearGradient>
      </defs>
      <path d="M22 78a53 53 0 0 1 106 0" stroke="#1c2433" strokeWidth="12" fill="none" strokeLinecap="round" />
      <rect x="6" y="62" width="36" height="52" rx="16" fill="url(#cup)" />
      <rect x="108" y="62" width="36" height="52" rx="16" fill="url(#cup)" />
      <rect x="14" y="72" width="8" height="32" rx="4" fill="#2f80d1" opacity="0.9" />
    </svg>
  );
}
