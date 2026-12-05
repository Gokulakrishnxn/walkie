import Link from "next/link";
import type { ReactNode } from "react";
import { Logo } from "./brand/Logo";

export function SiteFooter() {
  return (
    <footer className="px-4 py-8 text-sm text-muted sm:px-8">
      <div className="flex flex-col items-center gap-4 sm:flex-row sm:justify-between">
        <Link href="/" aria-label="Walkie home" className="sm:w-40">
          <Logo height={24} />
        </Link>
        <nav aria-label="Footer" className="flex gap-6">
          <Link href="/privacy" className="transition-colors hover:text-ink">Privacy</Link>
          <Link href="/terms" className="transition-colors hover:text-ink">Terms</Link>
          <Link href="/contact" className="transition-colors hover:text-ink">Contact</Link>
        </nav>
        <span className="sm:w-40 sm:text-right">© 2026 Walkie</span>
      </div>
      <p className="mt-6 border-t border-line pt-5 text-center">
        Designed &amp; developed by{" "}
        <a
          href="https://github.com/Gokulakrishnxn"
          target="_blank"
          rel="noopener noreferrer"
          className="font-semibold text-ink transition-opacity hover:opacity-70"
        >
          Gokulakrishnan
        </a>
      </p>
    </footer>
  );
}

/** Shared shell for Privacy, Terms and Contact. */
export function DocPage({
  eyebrow,
  title,
  intro,
  updated,
  children,
}: {
  eyebrow: string;
  title: string;
  intro: ReactNode;
  updated?: string;
  children: ReactNode;
}) {
  return (
    <div className="mx-auto max-w-[1240px] px-2 py-2 sm:px-6 sm:py-6">
      <main className="overflow-clip rounded-[24px] bg-[#f6f7f9] sm:rounded-[36px]">
        <header className="flex items-center justify-between px-4 py-5 sm:px-10 sm:py-7">
          <Link href="/" aria-label="Walkie home">
            <Logo height={32} />
          </Link>
          <Link
            href="/"
            className="rounded-full bg-white px-4 py-2.5 text-sm font-semibold shadow-[0_2px_10px_rgb(18_24_38/0.08)] transition hover:-translate-y-0.5"
          >
            ← Back home
          </Link>
        </header>

        <div className="px-4 pt-6 pb-12 text-center sm:px-10 sm:pt-10">
          <p className="enter font-mono text-xs uppercase tracking-[0.2em] text-blue">{eyebrow}</p>
          <h1 className="enter mt-3 text-[36px] font-semibold tracking-[-0.035em] sm:text-[56px]" style={{ ["--d" as string]: "80ms" }}>
            {title}
          </h1>
          <div className="enter mx-auto mt-4 max-w-[560px] text-base leading-relaxed text-muted sm:text-lg" style={{ ["--d" as string]: "160ms" }}>
            {intro}
          </div>
          {updated && <p className="mt-4 text-xs text-muted">Last updated {updated}</p>}
        </div>

        <div className="border-t border-line bg-white px-4 py-12 sm:px-10 sm:py-16">
          <div className="doc mx-auto max-w-[720px]">{children}</div>
        </div>
      </main>
      <SiteFooter />
    </div>
  );
}
