import type { Metadata } from "next";
import Link from "next/link";
import { LegalPage } from "@/components/legal-page";
import { Tbd } from "@/components/tbd";
import { OPERATOR, OPERATOR_PLACE } from "@/lib/legal";
import { pageMetadata } from "@/lib/seo";

export const metadata: Metadata = pageMetadata(
  "/about",
  "About Zap",
  "Who builds Zap and how it is run.",
);

export default function AboutPage() {
  return (
    <LegalPage
      tag="About"
      title="About Zap"
      lead="Zap is a direct file transfer app for Windows, macOS and Android."
      sections={[
        {
          title: "Who runs it",
          body: (
            <>
              <p>
                Zap is built and run by {OPERATOR}, a mobile engineer in {OPERATOR_PLACE}. The code is developed in the open on{" "}
                <a href="https://github.com/ChromaBeast/Zap" target="_blank" rel="noopener noreferrer">GitHub</a>.
              </p>
              <p>
                Registered business name and address: <Tbd what="registered business name, if any, and full postal address" />
              </p>
            </>
          ),
        },
        {
          title: "Pricing",
          body: (
            <p>
              Zap has no paid plans, subscriptions or in-app purchases. There is nothing to buy on this site, so there is no
              refund or cancellation policy to publish.
            </p>
          ),
        },
        {
          title: "Contact",
          body: (
            <p>
              See the <Link href="/contact">contact page</Link>. Complaints go to the{" "}
              <Link href="/grievance">Grievance Officer</Link>.
            </p>
          ),
        },
      ]}
    />
  );
}
