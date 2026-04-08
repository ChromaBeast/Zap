import Link from "next/link";

const sections = [
  {
    title: "Information we collect",
    body:
      "Camera access is used only for QR scanning. Local network and storage access are used only to discover devices and transfer files you choose to send or receive.",
  },
  {
    title: "Data security",
    body:
      "Files are transferred directly between peers and encrypted in transit. Zap does not inspect or retain the contents of the files you transfer.",
  },
  {
    title: "Third-party services",
    body:
      "Firebase is used for authentication, signaling, notifications, and related app services. Those services may process the operational data required to run the app.",
  },
  {
    title: "Policy updates",
    body:
      "If this policy changes, the updated version will be published here with a new date so you can review it before continuing to use Zap.",
  },
];

export default function PrivacyPage() {
  return (
    <main>
      <section className="section section--dark privacy-hero">
        <div className="container privacy-hero__inner">
          <p className="eyebrow">PRIVACY POLICY</p>
          <h1>Zap uses permissions to move files, not to turn your data into a product.</h1>
          <p className="hero__lede">
            Last updated: April 8, 2026. The short version is simple: Zap is
            built around direct transfer between devices, and shared files are
            not stored on our servers as a generic upload flow.
          </p>
          <div className="button-row">
            <Link href="/" className="button button--ghost button--light">
              Back to home
            </Link>
          </div>
        </div>
      </section>

      <section className="section section--light">
        <div className="container privacy-layout">
          <article className="privacy-summary">
            <h2>What matters most</h2>
            <ul>
              <li>Camera access is for QR pairing.</li>
              <li>Local network access is for device discovery and transfer.</li>
              <li>Files move directly between peers.</li>
              <li>Firebase supports app operations like auth and signaling.</li>
            </ul>
          </article>

          <div className="privacy-sections">
            {sections.map((section) => (
              <article key={section.title} className="privacy-section-card">
                <h3>{section.title}</h3>
                <p>{section.body}</p>
              </article>
            ))}

            <article className="privacy-section-card">
              <h3>Contact</h3>
              <p>
                Questions about privacy or launch readiness can be sent to{" "}
                <Link href="mailto:hello@sheershjaiswal.in">
                  hello@sheershjaiswal.in
                </Link>
                .
              </p>
            </article>
          </div>
        </div>
      </section>
    </main>
  );
}
