import type { Metadata } from "next";
import Link from "next/link";
import type { ReactNode } from "react";
import { DocPage } from "@/components/SiteChrome";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: "Contact — Walkie",
  description: "Get help with Walkie, report a problem, or say hello.",
};

function Topic({ title, body, subject, icon }: { title: string; body: string; subject: string; icon: ReactNode }) {
  return (
    <a
      href={`mailto:${site.contactEmail}?subject=${encodeURIComponent(subject)}`}
      className="group flex flex-col gap-3 rounded-[24px] bg-[#f6f7f9] p-6 transition duration-300 hover:-translate-y-1 hover:bg-blue-soft"
      style={{ textDecoration: "none" }}
    >
      <span className="grid size-10 place-items-center rounded-full bg-white text-blue shadow-sm">{icon}</span>
      <span className="text-lg font-semibold tracking-tight text-ink">{title}</span>
      <span className="text-sm leading-relaxed text-muted">{body}</span>
      <span className="mt-auto text-sm font-semibold text-blue">
        Email us <span className="inline-block transition-transform group-hover:translate-x-1">→</span>
      </span>
    </a>
  );
}

const stroke = { fill: "none", stroke: "currentColor", strokeWidth: 2, strokeLinecap: "round" as const, strokeLinejoin: "round" as const };

export default function ContactPage() {
  return (
    <DocPage
      eyebrow="Contact"
      title="Say hello. Over."
      intro={
        <>
          We read every message. Pick a topic below, or email{" "}
          <a className="font-medium text-blue underline underline-offset-4" href={`mailto:${site.contactEmail}`}>
            {site.contactEmail}
          </a>
          .
        </>
      }
    >
      <div className="grid gap-4 sm:grid-cols-2">
        <Topic
          title="Help with the app"
          body="Can't sign in, no code arriving, or clips not playing? Tell us your phone model and what happened."
          subject="Walkie help"
          icon={<svg width="18" height="18" viewBox="0 0 24 24" {...stroke}><circle cx="12" cy="12" r="9" /><path d="M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .9-1 1.6V14M12 17.5h.01" /></svg>}
        />
        <Topic
          title="Report abuse"
          body="Someone sending you harmful or unwanted clips? Remove them as a friend, then let us know who and when."
          subject="Report abuse on Walkie"
          icon={<svg width="18" height="18" viewBox="0 0 24 24" {...stroke}><path d="M4 21V4M4 4h12l-2 4 2 4H4" /></svg>}
        />
        <Topic
          title="Privacy & your data"
          body="Ask for a copy of your data, a correction, or to delete your account."
          subject="Walkie privacy request"
          icon={<svg width="18" height="18" viewBox="0 0 24 24" {...stroke}><rect x="4" y="11" width="16" height="10" rx="2" /><path d="M8 11V7a4 4 0 0 1 8 0v4" /></svg>}
        />
        <Topic
          title="Ideas & feedback"
          body="Something you'd love Walkie to do for your family? We'd like to hear it."
          subject="Walkie feedback"
          icon={<svg width="18" height="18" viewBox="0 0 24 24" {...stroke}><path d="M9 18h6M10 21h4M12 3a6 6 0 0 0-3.5 10.9c.6.4 1 1.1 1 1.8V16h5v-.3c0-.7.4-1.4 1-1.8A6 6 0 0 0 12 3z" /></svg>}
        />
      </div>

      <div className="mt-10 rounded-[24px] border border-line p-6">
        <h2 style={{ marginTop: 0 }}>Before you write</h2>
        <ul>
          <li>Most questions are answered in the <Link href="/#faq">FAQ</Link>.</li>
          <li>Read how we handle your voice clips in the <Link href="/privacy">Privacy Policy</Link>.</li>
          <li>In an emergency, call your local emergency number. Walkie is not an emergency service.</li>
        </ul>
      </div>
    </DocPage>
  );
}
