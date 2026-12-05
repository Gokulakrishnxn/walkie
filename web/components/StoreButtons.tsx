/** Store links. Swap the hrefs for the real listing URLs once Walkie is published. */
export const STORE_LINKS = {
  appStore: "#get",
  googlePlay: "#get",
};

function AppleGlyph() {
  return (
    <svg width="22" height="22" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
      <path d="M16.37 12.6c-.02-2.2 1.8-3.26 1.88-3.31-1.03-1.5-2.62-1.7-3.18-1.73-1.35-.14-2.64.8-3.33.8-.69 0-1.74-.78-2.87-.76-1.47.02-2.83.86-3.59 2.18-1.53 2.66-.39 6.6 1.1 8.75.73 1.05 1.6 2.24 2.73 2.2 1.1-.05 1.51-.71 2.84-.71 1.32 0 1.7.71 2.86.69 1.18-.02 1.93-1.07 2.65-2.13.84-1.22 1.18-2.4 1.2-2.46-.03-.01-2.3-.88-2.32-3.52zM14.2 6.13c.6-.73 1.01-1.75.9-2.76-.87.04-1.92.58-2.54 1.31-.56.64-1.05 1.68-.92 2.67.97.08 1.96-.49 2.56-1.22z" />
    </svg>
  );
}

function PlayGlyph() {
  return (
    <svg width="20" height="22" viewBox="0 0 20 22" aria-hidden="true">
      <path d="M1.2.6 11.6 11 1.2 21.4c-.4-.2-.7-.7-.7-1.3V1.9c0-.6.3-1.1.7-1.3z" fill="#34c27a" />
      <path d="m14.9 7.7-3.3 3.3L1.2.6c.2-.1.5-.1.8 0l12.9 7.1z" fill="#4da3ff" />
      <path d="m14.9 14.3-12.9 7.1c-.3.1-.6.1-.8 0L11.6 11l3.3 3.3z" fill="#f05a6a" />
      <path d="m18.7 9.6-3.8-1.9-3.3 3.3 3.3 3.3 3.8-2c1-.6 1-2.1 0-2.7z" fill="#ffd84d" />
    </svg>
  );
}

function StoreButton({
  href,
  glyph,
  kicker,
  label,
  tone,
}: {
  href: string;
  glyph: React.ReactNode;
  kicker: string;
  label: string;
  tone: "dark" | "light";
}) {
  const dark = tone === "dark";
  return (
    <a
      href={href}
      className={`group inline-flex h-[52px] items-center gap-2.5 rounded-2xl px-3.5 text-left transition duration-300 hover:-translate-y-0.5 sm:h-[54px] sm:gap-3 sm:px-5 ${
        dark
          ? "bg-ink text-white shadow-[0_10px_24px_-10px_rgb(18_24_38/0.6)] hover:bg-[#232c3d]"
          : "bg-white text-ink shadow-[0_10px_24px_-10px_rgb(18_24_38/0.35)] hover:bg-blue-soft"
      }`}
    >
      {glyph}
      <span className="flex flex-col leading-none">
        <span className={`text-[10px] font-medium ${dark ? "text-white/70" : "text-muted"}`}>{kicker}</span>
        <span className="mt-1 text-[15px] font-semibold tracking-tight sm:text-[17px]">{label}</span>
      </span>
    </a>
  );
}

export function StoreButtons({ tone = "dark", className = "" }: { tone?: "dark" | "light"; className?: string }) {
  return (
    <div className={`flex flex-wrap items-center justify-center gap-2 sm:gap-3 ${className}`}>
      <StoreButton href={STORE_LINKS.appStore} glyph={<AppleGlyph />} kicker="Download on the" label="App Store" tone={tone} />
      <StoreButton href={STORE_LINKS.googlePlay} glyph={<PlayGlyph />} kicker="Get it on" label="Google Play" tone={tone} />
    </div>
  );
}
