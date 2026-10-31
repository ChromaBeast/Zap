import Image from "next/image";
import Link from "next/link";
import { AlphaSignup } from "@/components/alpha-signup";
import { details, links, routes, screenshots, security, steps } from "./content";

export default function HomePage() {
  return (
    <main>
      <section className="hero container" id="top">
        <div className="hero-copy">
          <p className="kicker">File transfer for Windows, macOS and Android</p>
          <h1>Send files straight to the other device.</h1>
          <p className="lede">
            Zap connects two devices directly, so there is no upload step and
            no link left behind. Send to your own devices, to friends, or to
            someone in the same room, with or without internet.
          </p>
          <div className="actions">
            <Link href="#download" className="btn btn-primary">
              Download Zap
            </Link>
            <Link href="#alpha" className="btn btn-quiet">
              Join the Android alpha
            </Link>
          </div>
        </div>
        <div className="hero-shots" aria-hidden="false">
          <Image
            className="shot shot-back"
            src={screenshots[1].src}
            alt={screenshots[1].alt}
            width={1080}
            height={1920}
            sizes="(max-width: 900px) 40vw, 260px"
            priority
          />
          <Image
            className="shot shot-front"
            src={screenshots[0].src}
            alt={screenshots[0].alt}
            width={1080}
            height={1920}
            sizes="(max-width: 900px) 48vw, 300px"
            priority
          />
        </div>
      </section>

      <section className="section container" id="routes">
        <h2>Three ways to reach someone</h2>
        <p className="section-lede">On Auto, Zap picks the route. You can also choose one.</p>
        <ol className="columns">
          {routes.map((route) => (
            <li key={route.name}>
              <span className="label">{route.name}</span>
              <h3>{route.title}</h3>
              <p>{route.body}</p>
            </li>
          ))}
        </ol>
      </section>

      <section className="section band" id="app">
        <div className="container">
          <h2>The app</h2>
          <p className="section-lede">A short walkthrough, then the screens.</p>
          <div className="video-frame">
            <video
              controls
              playsInline
              preload="metadata"
              poster="/media/zap-promo-poster.webp"
              width={1280}
              height={720}
              aria-label="Zap product demonstration"
            >
              <source src="/media/zap-promo-720p.mp4" type="video/mp4" />
              Your browser does not support embedded video.{" "}
              <a href="/media/zap-promo-720p.mp4">Open the demonstration</a>.
            </video>
          </div>
          <ul className="gallery" aria-label="Zap screenshots">
            {screenshots.map((shot) => (
              <li key={shot.src}>
                <figure>
                  <Image src={shot.src} alt={shot.alt} width={1080} height={1920} sizes="(max-width: 700px) 44vw, 200px" />
                  <figcaption>{shot.title}</figcaption>
                </figure>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section className="section container" id="how-it-works">
        <h2>How a transfer goes</h2>
        <ol className="columns numbered">
          {steps.map((step) => (
            <li key={step.title}>
              <h3>{step.title}</h3>
              <p>{step.body}</p>
            </li>
          ))}
        </ol>
      </section>

      <section className="section container" id="details">
        <h2>Small things that matter</h2>
        <dl className="detail-list">
          {details.map((item) => (
            <div key={item.title}>
              <dt>{item.title}</dt>
              <dd>{item.body}</dd>
            </div>
          ))}
        </dl>
      </section>

      <section className="section band" id="security">
        <div className="container">
          <h2>Security</h2>
          <p className="section-lede">
            What protects a transfer, and where your files do and do not go.
            Read the full <Link href="/privacy">privacy policy</Link>.
          </p>
          <ul className="columns">
            {security.map((item) => (
              <li key={item.title}>
                <h3>{item.title}</h3>
                <p>{item.body}</p>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section className="section container download" id="download">
        <h2>Get Zap</h2>
        <p className="section-lede">
          Windows 10 or 11 (64-bit), macOS 12 or later, and Android 9 or later
          through the Google Play alpha. You sign in with an account to use
          friends and remote transfers.
        </p>
        <div className="actions">
          <Link href={links.windows} target="_blank" rel="noopener noreferrer" className="btn btn-primary">
            Download for Windows
          </Link>
          <Link href={links.macos} target="_blank" rel="noopener noreferrer" className="btn btn-primary">
            Download for macOS
          </Link>
          <Link href="#alpha" className="btn btn-quiet">
            Get the Android alpha
          </Link>
        </div>
      </section>

      <AlphaSignup />
    </main>
  );
}
