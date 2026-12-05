import type { Metadata } from "next";
import Link from "next/link";
import { DocPage } from "@/components/SiteChrome";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: "Terms of Service — Walkie",
  description: "The rules for using Walkie, push-to-talk for family and friends.",
};

export default function TermsPage() {
  const mail = `mailto:${site.contactEmail}`;
  return (
    <DocPage
      eyebrow="Terms"
      title="Terms of Service."
      intro="The ground rules for using Walkie. Plain language where we can, and the important bits up front."
      updated={site.legalUpdated}
    >
      <h2>1. Agreeing to these terms</h2>
      <p>
        By creating an account or using Walkie you agree to these Terms and to our{" "}
        <Link href="/privacy">Privacy Policy</Link>. If you don&apos;t agree, please don&apos;t use Walkie. Walkie is provided by{" "}
        {site.operator}.
      </p>

      <h2>2. Your account</h2>
      <ul>
        <li>You must be at least 13 years old, or the minimum age in your country, to have an account.</li>
        <li>You sign up with a phone number you own and verify it with a one-time code.</li>
        <li>You&apos;re responsible for activity on your account and for keeping your phone secure.</li>
        <li>One person per account; don&apos;t impersonate anyone.</li>
      </ul>

      <h2>3. Using Walkie respectfully</h2>
      <p>Walkie is for talking with people who want to talk with you. You agree not to:</p>
      <ul>
        <li>Send clips that are illegal, threatening, harassing, hateful, or sexually explicit involving minors.</li>
        <li>Record or share someone&apos;s voice without the permission the law requires.</li>
        <li>Spam people, mass-invite strangers, or collect other users&apos; phone numbers.</li>
        <li>Try to break, overload, reverse engineer or get around the security of the service.</li>
      </ul>

      <h2>4. Your content</h2>
      <p>
        You own the voice clips you send. You give us a limited licence to store, process and deliver them to the friend you
        sent them to, only so we can run Walkie. We don&apos;t claim any other rights to your clips. Remember that the person
        you send a clip to can listen to it, and could record it with another device.
      </p>

      <h2>5. Friends and invites</h2>
      <p>
        Adding someone by number or invite code connects both of you so you can talk. Either of you can remove the
        connection at any time. Only share your invite code with people you want to hear from.
      </p>

      <h2>6. Ending your account</h2>
      <p>
        You can stop using Walkie at any time and ask us to delete your account by emailing{" "}
        <a href={mail}>{site.contactEmail}</a>. We may suspend or close accounts that break these Terms or put other people at
        risk.
      </p>

      <h2>7. The service</h2>
      <p>
        We work hard to keep Walkie running, but it is provided &ldquo;as is&rdquo;:
        clips can be delayed or fail to deliver, and Walkie is not a replacement for emergency services. In an emergency, call
        your local emergency number.
      </p>

      <h2>8. Liability</h2>
      <p>
        To the extent the law allows, {site.operator} is not liable for indirect or consequential losses arising from your
        use of Walkie. Nothing in these Terms limits rights you have under consumer law that can&apos;t be limited.
      </p>

      <h2>9. Changes to these terms</h2>
      <p>
        We may update these Terms as Walkie grows. If a change is significant, we&apos;ll let you know in the app before it
        takes effect. Continuing to use Walkie after that means you accept the new Terms.
      </p>

      <h2>10. Governing law</h2>
      <p>These Terms are governed by the laws of {site.jurisdiction}.</p>

      <h2>11. Contact</h2>
      <p>
        Questions about these Terms? Email <a href={mail}>{site.contactEmail}</a> or visit our{" "}
        <Link href="/contact">contact page</Link>.
      </p>
    </DocPage>
  );
}
