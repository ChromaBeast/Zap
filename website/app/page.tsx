import Image from "next/image";
import Link from "next/link";
import { AlphaSignup } from "@/components/alpha-signup";
import { LinkButton } from "@/components/link-button";
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from "@/components/ui/accordion";
import { siteUrl } from "@/lib/seo";
import { getLatestRelease } from "@/lib/release";
import {
  comparison,
  faq,
  heroShot,
  links,
  platforms,
  routes,
  screenshots,
  security,
  specs,
  steps,
} from "./content";

export const revalidate = 3600;

export default async function HomePage() {
  const release = await getLatestRelease();
  const hrefs = { windows: links.windows, macos: links.macos, alpha: "#alpha" };
  const structuredData = [
    {
      "@context": "https://schema.org",
      "@type": "SoftwareApplication",
      name: "Zap",
      url: `${siteUrl}/`,
      description:
        "A direct file transfer app for Windows, macOS and Android. Send to your devices, friends or people nearby with no upload step.",
      applicationCategory: "UtilitiesApplication",
      operatingSystem: "Windows, macOS, Android",
      downloadUrl: "https://github.com/ChromaBeast/Zap/releases/latest",
      ...(release ? { softwareVersion: release.tag.replace(/^v/, "") } : {}),
      image: `${siteUrl}/opengraph-image`,
      screenshot: screenshots.map((shot) => `${siteUrl}${shot.src}`),
      featureList: [
        "Send files directly between devices over the internet",
        "Send to friends you have added",
        "Send to nearby devices on the same Wi-Fi or hotspot without internet",
        "Encrypted transfers with a SHA-256 checksum on every file",
      ],
      offers: { "@type": "Offer", price: "0", priceCurrency: "USD" },
      author: { "@type": "Person", name: "Sheersh Jaiswal", url: siteUrl },
      publisher: { "@type": "Organization", name: "Zap", url: siteUrl, logo: `${siteUrl}/zap-mark.png` },
    },
    {
      "@context": "https://schema.org",
      "@type": "FAQPage",
      mainEntity: faq.map((item) => ({
        "@type": "Question",
        name: item.q,
        acceptedAnswer: { "@type": "Answer", text: item.a },
      })),
    },
  ];

  return (
    <main id="main" tabIndex={-1}>
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(structuredData).replace(/</g, "\\u003c") }}
      />
      <section className="hero container" id="top">
        <h1>Send files straight to the other device.</h1>
        <div className="hero-grid">
          <div className="hero-copy">
            <p className="lede">
              Zap connects two devices directly, so there is no upload step and
              no link left behind. Send to your own devices, to friends, or to
              someone in the same room, with or without internet.
            </p>
            <div className="dock">
              <LinkButton href="#download">Download Zap</LinkButton>
              <Link href="#app" className="textlink">
                Watch the walkthrough
              </Link>
            </div>
          </div>
          <figure className="stage">
            <Image
              className="shot"
              src={heroShot.src}
              alt={heroShot.alt}
              width={heroShot.width}
              height={heroShot.height}
              sizes="(max-width: 900px) 70vw, 340px"
              priority
            />
          </figure>
        </div>
      </section>

      <section className="section container row" id="why" aria-labelledby="why-title">
        <div className="side">
          <h2 id="why-title">Why send it directly</h2>
          <p className="section-lede">
            A cloud link makes you upload first and leaves a copy behind. Zap
            skips both.
          </p>
        </div>
        <table className="compare">
          <caption className="sr-only">Cloud link compared with Zap</caption>
          <thead>
            <tr>
              <th scope="col"><span className="sr-only">Topic</span></th>
              <th scope="col">Cloud link</th>
              <th scope="col">Zap</th>
            </tr>
          </thead>
          <tbody>
            {comparison.map((row) => (
              <tr key={row.topic}>
                <th scope="row" className="compare-topic">{row.topic}</th>
                <td data-label="Cloud link">{row.cloud}</td>
                <td data-label="Zap" className="compare-zap">{row.zap}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </section>

      <section className="section container row" id="routes" aria-labelledby="routes-title">
        <div className="side">
          <h2 id="routes-title">Three ways to reach someone</h2>
          <p className="section-lede">On Auto, Zap picks the route. You can also choose one.</p>
        </div>
        <dl className="list">
          {routes.map((route) => (
            <div key={route.name}>
              <dt>
                {route.name}
                <span>{route.title}</span>
              </dt>
              <dd>{route.body}</dd>
            </div>
          ))}
        </dl>
      </section>

      <section className="section container" id="app" aria-labelledby="app-title">
        <div className="row">
          <div className="side">
            <h2 id="app-title">The app</h2>
            <p className="section-lede">A short walkthrough, then the screens.</p>
          </div>
        </div>
        <div className="video-frame">
          <video
            controls
            playsInline
            preload="metadata"
            poster="/media/zap-promo-v2-poster.webp"
            width={1280}
            height={720}
            aria-label="Zap product demonstration"
            aria-describedby="demo-description"
          >
            <source src="/media/zap-promo-v2-720p.mp4" type="video/mp4" />
            <track
              kind="captions"
              src="/media/zap-promo-v2.en.vtt"
              srcLang="en"
              label="English"
            />
            Your browser does not support embedded video.{" "}
            <a href="/media/zap-promo-v2-720p.mp4">Open the demonstration</a>.
          </video>
        </div>
        <p id="demo-description" className="sr-only">
          A 19-second product demonstration of the Zap app, with a spoken
          voiceover and English captions. Screenshots of the main screens, each
          with a text description, follow below.
        </p>
        <div className="gallery" role="region" aria-label="Zap screenshots, scrollable" tabIndex={0}>
          <ul className="gallery-list">
          {screenshots.map((shot) => (
            <li key={shot.src}>
              <figure>
                <Image
                  src={shot.src}
                  alt={shot.alt}
                  width={1080}
                  height={1920}
                  sizes="(max-width: 700px) 44vw, 200px"
                />
                <figcaption>{shot.title}</figcaption>
              </figure>
            </li>
          ))}
        </ul>
        </div>
      </section>

      <section className="section container row" id="how-it-works" aria-labelledby="how-title">
        <div className="side">
          <h2 id="how-title">How a transfer goes</h2>
        </div>
        <ol className="list">
          {steps.map((step) => (
            <li key={step.title}>
              <h3>{step.title}</h3>
              <p>{step.body}</p>
            </li>
          ))}
        </ol>
      </section>

      <section className="section container row" id="security" aria-labelledby="security-title">
        <div className="side">
          <h2 id="security-title">Security</h2>
          <p className="section-lede">
            What protects a transfer, and where your files do and do not go.
            Read the full <Link href="/privacy">privacy policy</Link>.
          </p>
        </div>
        <dl className="list">
          {security.map((item) => (
            <div key={item.title}>
              <dt>{item.title}</dt>
              <dd>{item.body}</dd>
            </div>
          ))}
        </dl>
      </section>

      <section className="section container row" id="faq" aria-labelledby="faq-title">
        <div className="side">
          <h2 id="faq-title">Questions</h2>
        </div>
        <Accordion>
          {faq.map((item) => (
            <AccordionItem key={item.q} value={item.q}>
              <AccordionTrigger>{item.q}</AccordionTrigger>
              <AccordionContent>{item.a}</AccordionContent>
            </AccordionItem>
          ))}
        </Accordion>
      </section>

      <section className="section container row" id="download" aria-labelledby="download-title">
        <div className="side">
          <h2 id="download-title">Get Zap</h2>
          <p className="section-lede">
            Pick your platform. You sign in with an account to use friends and
            remote transfers.
          </p>
        </div>
        <table className="specs">
          <caption className="sr-only">Downloads and specifications</caption>
          <tbody>
            {release ? (
              <tr>
                <th scope="row">Latest desktop release</th>
                <td>
                  {release.tag}, published {release.date}.{" "}
                  <Link href="/changelog" className="textlink">Changelog</Link>
                </td>
              </tr>
            ) : null}
            {platforms.map((platform) => (
              <tr key={platform.name}>
                <th scope="row">{platform.name}</th>
                <td>
                  {platform.requirement}.{" "}
                  <Link
                    href={hrefs[platform.href]}
                    className="textlink"
                    {...(platform.href !== "alpha"
                      ? { target: "_blank", rel: "noopener noreferrer" }
                      : {})}
                  >
                    {platform.cta}
                  </Link>
                </td>
              </tr>
            ))}
            {specs.map((spec) => (
              <tr key={spec.label}>
                <th scope="row">{spec.label}</th>
                <td>{spec.value}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </section>

      <AlphaSignup />
    </main>
  );
}
