import type { Metadata } from "next";
import { DocPage } from "@/components/SiteChrome";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: "Privacy Policy — Walkie",
  description: "What Walkie collects, why, who can hear your voice clips, and how to delete your data.",
};

export default function PrivacyPage() {
  const mail = `mailto:${site.contactEmail}`;
  return (
    <DocPage
      eyebrow="Privacy"
      title="Your voice, your people."
      intro="Walkie exists to carry your voice to the people you choose, and nowhere else. Here is exactly what we collect and why."
      updated={site.legalUpdated}
    >
      <h2>The short version</h2>
      <ul>
        <li>We need your <strong>phone number</strong> to sign you in and so friends can find you.</li>
        <li>Your <strong>voice clips</strong> are only available to you and the friend you sent them to.</li>
        <li>The <strong>microphone</strong> is only used while you are holding the talk button.</li>
        <li>No ads. We don&apos;t sell or rent your data, and we don&apos;t use your clips to train AI.</li>
      </ul>

      <h2>What we collect</h2>
      <h3>Account information</h3>
      <p>
        Your phone number and the name you choose, plus the avatar colour you pick. Your number is verified with a one-time
        SMS code and is shown to your friends on Walkie.
      </p>
      <h3>Your connections</h3>
      <p>
        The list of friends you have added, and invite codes you create or accept. When you add someone by phone number, we
        only check whether that number belongs to an existing Walkie account. We do not upload your contact book.
      </p>
      <h3>Voice clips</h3>
      <p>
        When you hold the talk button, Walkie records audio and, when you let go, uploads that clip so your friend can hear it.
        We store the clip, its length, when it was sent, and when it was played.
      </p>
      <h3>Technical data</h3>
      <p>
        Basic logs needed to run the service securely, such as sign-in events, IP address and device type. We use these to
        keep accounts safe and to fix problems.
      </p>

      <h2>How we use it</h2>
      <ul>
        <li>To create your account and sign you in.</li>
        <li>To deliver your clips to the friend you chose, and play theirs to you.</li>
        <li>To let people you invite, or who have your number, connect with you.</li>
        <li>To protect Walkie against abuse, spam and fraud.</li>
      </ul>

      <h2>Who can hear your clips</h2>
      <p>
        Only you and the recipient. Clips are stored privately and access is enforced on our servers: a clip can only be
        downloaded by its sender or the friend it was sent to. Your friends can see your name, avatar and phone number; people
        who aren&apos;t your friends cannot.
      </p>

      <h2>Service providers</h2>
      <p>
        We use trusted providers to run Walkie, and they process data only on our instructions: <strong>Supabase</strong> for
        accounts, our database and clip storage, and an <strong>SMS provider</strong> to send your sign-in code. Apple and Google
        handle app distribution under their own policies.
      </p>

      <h2>How long we keep it</h2>
      <p>
        We keep your account, friends and clips while your account is active. When you delete your account, your profile,
        friendships and the clips you sent are deleted from our systems, apart from limited records we must keep by law or for
        security, which are removed on a regular schedule.
      </p>

      <h2>Your choices and rights</h2>
      <ul>
        <li>Change your name or colour any time in the Profile tab.</li>
        <li>Remove a friend at any time; you will both stop being able to reach each other.</li>
        <li>Turn auto-play off in Profile so clips only play when you tap them.</li>
        <li>
          Ask for a copy of your data, a correction, or deletion of your account by emailing{" "}
          <a href={mail}>{site.contactEmail}</a>.
        </li>
      </ul>
      <p>Depending on where you live, you may also have the right to object to processing or to complain to your local data protection authority.</p>

      <h2>Children</h2>
      <p>
        Walkie is built for families, but accounts are for people aged 13 and over (or the minimum age in your country). A
        parent or guardian can set Walkie up for a younger child&apos;s device and remains responsible for its use. If you
        believe a child has given us data without permission, contact us and we will delete it.
      </p>

      <h2>Security</h2>
      <p>
        Data is encrypted in transit, and access to accounts and clips is restricted with database-level rules. No system is
        perfect, so please tell us right away if you notice anything unusual.
      </p>

      <h2>Changes</h2>
      <p>If we make meaningful changes we will update this page and, where appropriate, tell you in the app.</p>

      <h2>Contact</h2>
      <p>
        {site.operator} operates Walkie. Questions about privacy? Email <a href={mail}>{site.contactEmail}</a>.
      </p>
    </DocPage>
  );
}
