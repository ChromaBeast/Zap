import type { Metadata } from "next";
import Link from "next/link";
import { LegalPage } from "@/components/legal-page";
import { Tbd } from "@/components/tbd";
import { OPERATOR, OPERATOR_PLACE } from "@/lib/legal";
import { pageMetadata } from "@/lib/seo";

export const metadata: Metadata = pageMetadata(
  "/terms",
  "Terms of use",
  "Terms for using the Zap website and app.",
);

export default function TermsPage() {
  return (
    <LegalPage
      tag="Terms"
      title="Terms of use"
      lead={`These terms cover the Zap website (zap.sheershjaiswal.in) and the Zap app. Zap is built and run by ${OPERATOR}, ${OPERATOR_PLACE}. By creating an account or using the app you agree to them.`}
      sections={[
        {
          title: "1. The service",
          body: (
            <p>
              Zap lets you send files directly between your own devices, to friends you add, or to people nearby. Files
              travel between devices; Zap&apos;s servers handle sign-in, friends and helping devices find each other, as the{" "}
              <Link href="/privacy">privacy policy</Link> explains. Android is in closed testing on Google Play and may change or
              break while testing continues.
            </p>
          ),
        },
        {
          title: "2. Your account",
          body: (
            <p>
              Give accurate sign-in details and keep your account secure. You are responsible for what happens under your
              account. You can delete it at any time from inside the app or on the{" "}
              <Link href="/delete-account">account deletion page</Link>.
            </p>
          ),
        },
        {
          title: "3. What you send",
          body: (
            <p>
              You are responsible for the files you send and for having the right to send them. Do not use Zap to send
              unlawful content, malware, or material that infringes someone else&apos;s rights, to harass people, or to
              interfere with the service. We cannot see file contents, so we cannot review them, but we may suspend accounts
              that abuse the service or other users.
            </p>
          ),
        },
        {
          title: "4. Price",
          body: (
            <p>
              Zap has no paid plans, subscriptions or in-app purchases, and this site takes no payment. If that ever changes,
              prices and taxes will be shown before you pay and these terms will be updated first.
            </p>
          ),
        },
        {
          title: "5. Software licence and ownership",
          body: (
            <p>
              The Zap source code is published under the MIT licence in the project&apos;s{" "}
              <a href="https://github.com/ChromaBeast/Zap" target="_blank" rel="noopener noreferrer">GitHub repository</a>;
              that licence is the only one that applies to the code. The Zap name, logo and website content remain the
              property of {OPERATOR}.
            </p>
          ),
        },
        {
          title: "6. No warranty and limit of liability",
          body: (
            <p>
              Zap is provided as is. Transfers can fail and networks can block direct connections, so keep the original of
              anything you cannot afford to lose. To the extent permitted by law we are not liable for indirect or
              consequential loss or for lost data. Nothing here limits liability that cannot be limited under Indian law or
              your rights as a consumer.
            </p>
          ),
        },
        {
          title: "7. Changes and ending",
          body: (
            <p>
              We may change the service or these terms; new terms are posted here with a new date. You can stop using Zap at
              any time. We may suspend or end access for breaches of these terms.
            </p>
          ),
        },
        {
          title: "8. Law and complaints",
          body: (
            <p>
              These terms are governed by the laws of India. Courts at <Tbd what="city whose courts have jurisdiction" /> have
              jurisdiction, subject to any rights you have as a consumer. Complaints go to the{" "}
              <Link href="/grievance">Grievance Officer</Link>.
            </p>
          ),
        },
      ]}
    />
  );
}
