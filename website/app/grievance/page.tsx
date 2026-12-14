import type { Metadata } from "next";
import Link from "next/link";
import { LegalPage } from "@/components/legal-page";
import { Tbd } from "@/components/tbd";
import { SUPPORT_EMAIL } from "@/lib/legal";
import { pageMetadata } from "@/lib/seo";

export const metadata: Metadata = pageMetadata(
  "/grievance",
  "Grievance Officer",
  "Grievance Officer details for Zap under the IT Act, 2000 and the DPDP Act, 2023.",
);

export default function GrievancePage() {
  return (
    <LegalPage
      tag="Grievance redressal"
      title="Grievance Officer"
      lead="If you have a complaint about how your personal data is handled, or about content on this website or in the app, contact the Grievance Officer. This page is published under the Information Technology Act, 2000 and the rules made under it, and the Digital Personal Data Protection Act, 2023."
      sections={[
        {
          title: "Details",
          body: (
            <>
              <dl>
                <dt>Name</dt>
                <dd><Tbd what="Grievance Officer name" /></dd>
                <dt>Designation</dt>
                <dd><Tbd what="designation" /></dd>
                <dt>Email</dt>
                <dd><Tbd what="Grievance Officer email" /></dd>
                <dt>Phone</dt>
                <dd><Tbd what="phone number" /></dd>
                <dt>Address</dt>
                <dd><Tbd what="full postal address" /></dd>
                <dt>Response time</dt>
                <dd><Tbd what="time within which complaints are acknowledged and resolved" /></dd>
              </dl>
              <p>
                Until these details are filled in, write to <a href={`mailto:${SUPPORT_EMAIL}`}>{SUPPORT_EMAIL}</a> and
                mention that it is a grievance.
              </p>
            </>
          ),
        },
        {
          title: "Related",
          body: (
            <p>
              <Link href="/privacy">Privacy policy</Link> · <Link href="/terms">Terms of use</Link> ·{" "}
              <Link href="/delete-account">Delete your account</Link>
            </p>
          ),
        },
      ]}
    />
  );
}
