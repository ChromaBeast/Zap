import type { Metadata } from "next";
import Link from "next/link";
import { LegalPage } from "@/components/legal-page";
import { Tbd } from "@/components/tbd";
import { OPERATOR, SUPPORT_EMAIL } from "@/lib/legal";
import { pageMetadata } from "@/lib/seo";

export const metadata: Metadata = pageMetadata(
  "/contact",
  "Contact",
  "How to contact the developer of Zap.",
);

export default function ContactPage() {
  return (
    <LegalPage
      tag="Contact"
      title="Contact"
      lead="Bug reports are easiest to follow on GitHub. For anything personal or private, email."
      sections={[
        {
          title: "Ways to reach us",
          body: (
            <dl>
              <dt>Name</dt>
              <dd>{OPERATOR}</dd>
              <dt>Email</dt>
              <dd><a href={`mailto:${SUPPORT_EMAIL}`}>{SUPPORT_EMAIL}</a></dd>
              <dt>Bugs</dt>
              <dd><a href="https://github.com/ChromaBeast/Zap/issues" target="_blank" rel="noopener noreferrer">github.com/ChromaBeast/Zap/issues</a></dd>
              <dt>Phone</dt>
              <dd><Tbd what="contact phone number, or remove this line" /></dd>
              <dt>Postal address</dt>
              <dd><Tbd what="full postal address" /></dd>
            </dl>
          ),
        },
        {
          title: "Complaints and data requests",
          body: (
            <p>
              Complaints about personal data or content go to the <Link href="/grievance">Grievance Officer</Link>. To delete
              your account, use the <Link href="/delete-account">account deletion page</Link>.
            </p>
          ),
        },
      ]}
    />
  );
}
