import Link from "next/link";
import { LogoStage } from "@/components/logo-stage";

const modes = [
  {
    title: "Your devices",
    body:
      "Move files across your own setup without pretending every transfer needs a public upload step.",
  },
  {
    title: "Trusted friends",
    body:
      "Friend-based sessions give the demo a social layer without turning discovery into chaos.",
  },
  {
    title: "Nearby peers",
    body:
      "Same-network and hotspot scenarios stay useful even when the internet is unreliable.",
  },
];

const proofPoints = [
  {
    label: "Transfer paths",
    value: "3",
    detail: "Remote, friend-based, and nearby modes",
  },
  {
    label: "Integrity",
    value: "Built in",
    detail: "Checksums, duplicate handling, recovery history",
  },
  {
    label: "Transport",
    value: "Direct",
    detail: "WebRTC plus local encrypted sessions",
  },
];

const demoSteps = [
  {
    step: "01",
    title: "Choose the route instantly",
    body:
      "The homepage frames the product around the send path first, not account management or dashboard cards.",
  },
  {
    step: "02",
    title: "Pair with visible trust signals",
    body:
      "QR, friend identity, or nearby discovery tells the audience why this transfer should be believed.",
  },
  {
    step: "03",
    title: "Finish with proof",
    body:
      "Status, receipt-style history, and deterministic outcomes make the demo end with confidence instead of a toast.",
  },
];

export default function HomePage() {
  return (
    <main>
      <section className="section section--dark hero">
        <div className="container hero__grid">
          <div className="hero__copy">
            <p className="eyebrow">DIRECT FILE TRANSFER, PRESENTED LIKE A PRODUCT REVEAL</p>
            <h1>Move files with speed, trust, and almost no interface noise.</h1>
            <p className="hero__lede">
              Zap is a transfer product for your own devices, trusted friends,
              and nearby peers. The site uses Apple-style restraint, but the
              product story stays Zap: direct handoff, visible control, and
              proof when the session is complete.
            </p>
            <div className="button-row">
              <Link href="#demo" className="button button--primary">
                Watch the demo story
              </Link>
              <Link href="/privacy" className="button button--ghost button--light">
                Read privacy policy
              </Link>
            </div>
            <ul className="hero__signals">
              <li>No public-link theater</li>
              <li>Built for real transfer demos</li>
              <li>Designed around the Zap mark</li>
            </ul>
          </div>

          <div className="hero__visual">
            <LogoStage tone="dark" />
          </div>
        </div>
      </section>

      <section className="section section--light">
        <div className="container proof-grid">
          {proofPoints.map((point) => (
            <article key={point.label} className="proof-card">
              <p className="proof-card__label">{point.label}</p>
              <h2>{point.value}</h2>
              <p>{point.detail}</p>
            </article>
          ))}
        </div>
      </section>

      <section className="section section--light narrative-block">
        <div className="container narrative-block__grid">
          <div>
            <p className="eyebrow eyebrow--dark">WHO THIS IS FOR</p>
            <h2>Not cloud storage with better branding. A direct transfer product with clearer intent.</h2>
          </div>
          <div className="narrative-block__body">
            <p>
              Apple's marketing rhythm works because every section treats the
              product like the subject, not the interface. That is the exact
              direction here: big statement, controlled detail, minimal chrome,
              and one next action that feels obvious.
            </p>
            <p>
              Zap uses that presentation style for demos while keeping its own
              identity through the cyan signal palette and bolt-driven visual
              moments.
            </p>
          </div>
        </div>
      </section>

      <section className="section section--dark" id="modes">
        <div className="container">
          <div className="section-heading">
            <p className="eyebrow">TRANSFER MODES</p>
            <h2>Three ways to tell the same core story: direct, controlled, credible.</h2>
          </div>
          <div className="mode-grid">
            {modes.map((mode) => (
              <article key={mode.title} className="mode-card">
                <h3>{mode.title}</h3>
                <p>{mode.body}</p>
                <span>Learn more</span>
              </article>
            ))}
          </div>
        </div>
      </section>

      <section className="section section--light showcase">
        <div className="container showcase__grid">
          <div className="showcase__device">
            <div className="device-frame">
              <div className="device-frame__header" />
              <div className="device-frame__body">
                <p className="device-frame__eyebrow">HOME / PICK A ROUTE</p>
                <h3>Remote, nearby, or friend transfer.</h3>
                <div className="device-frame__hero-card" />
                <div className="device-frame__chips">
                  <span>Remote</span>
                  <span>Nearby</span>
                  <span>Friends</span>
                </div>
                <div className="device-frame__list">
                  <span />
                  <span />
                  <span />
                </div>
                <button>Start transfer</button>
              </div>
            </div>
          </div>
          <div className="showcase__copy">
            <p className="eyebrow eyebrow--dark">WEBSITE + APP THEMING</p>
            <h2>One visual language for the website and the product itself.</h2>
            <p>
              The website is restrained and Apple-inspired. The product surfaces
              can carry the same tone: generous spacing, low chrome, clear CTA
              hierarchy, and a logo-centered sense of identity.
            </p>
            <p>
              The point is not to imitate Apple blindly. The point is to borrow
              their calm staging discipline and let Zap's own brand colors carry
              the energy.
            </p>
          </div>
        </div>
      </section>

      <section className="section section--dark" id="demo">
        <div className="container demo-grid">
          <div className="section-heading section-heading--compact">
            <p className="eyebrow">DEMO FLOW</p>
            <h2>Present the handoff in three clean beats.</h2>
          </div>

          <div className="demo-timeline">
            {demoSteps.map((item) => (
              <article key={item.step} className="timeline-card">
                <p className="timeline-card__step">{item.step}</p>
                <div>
                  <h3>{item.title}</h3>
                  <p>{item.body}</p>
                </div>
              </article>
            ))}
          </div>
        </div>
      </section>

      <section className="section section--light" id="trust">
        <div className="container trust-grid">
          <div>
            <p className="eyebrow eyebrow--dark">TRUST MODEL</p>
            <h2>Privacy language that sounds operational, not vague.</h2>
          </div>
          <div className="trust-grid__cards">
            <article className="trust-card">
              <h3>Direct transfer first</h3>
              <p>Files move between devices. Zap does not position itself as a public upload destination.</p>
            </article>
            <article className="trust-card">
              <h3>Explicit control surfaces</h3>
              <p>Discovery, acceptance, duplicate behavior, and history are visible, not hidden behind magic.</p>
            </article>
            <article className="trust-card">
              <h3>Readable privacy story</h3>
              <p>The marketing site stays polished, while the legal policy remains one click away and easy to scan.</p>
            </article>
          </div>
        </div>
      </section>

      <section className="section section--dark cta-band">
        <div className="container cta-band__inner">
          <div>
            <p className="eyebrow">READY FOR DEMOS</p>
            <h2>A launch site for Vercel, and a visual direction the app can keep growing into.</h2>
          </div>
          <div className="button-row">
            <Link href="mailto:hello@sheershjaiswal.in?subject=Zap%20Launch" className="button button--primary">
              Contact Zap
            </Link>
            <Link href="/privacy" className="button button--ghost button--light">
              Privacy policy
            </Link>
          </div>
        </div>
      </section>
    </main>
  );
}
