import Image from "next/image";
import Link from "next/link";
import { AlphaSignup } from "@/components/alpha-signup";
import { LinkButton } from "@/components/link-button";
import { Reveal } from "@/components/reveal";
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from "@/components/ui/accordion";
import { Badge } from "@/components/ui/badge";
import { Card, CardContent } from "@/components/ui/card";
import { getLatestRelease } from "@/lib/release";
import {
  comparison,
  faq,
  links,
  platforms,
  routes,
  screenshots,
  security,
  steps,
} from "./content";

export const revalidate = 3600;

const lift =
  "transition duration-300 motion-safe:hover:-translate-y-1 hover:ring-primary/40";
const enter =
  "motion-safe:animate-in motion-safe:fade-in motion-safe:slide-in-from-bottom-6 motion-safe:fill-mode-both";

export default async function HomePage() {
  const release = await getLatestRelease();
  const hrefs = { windows: links.windows, macos: links.macos, alpha: "#alpha" };

  return (
    <main>
      <section className="hero container" id="top">
        <div className={`hero-copy ${enter} duration-700`}>
          <p className="kicker">File transfer for Windows, macOS and Android</p>
          <h1>Send files straight to the other device.</h1>
          <p className="lede">
            Zap connects two devices directly, so there is no upload step and
            no link left behind. Send to your own devices, to friends, or to
            someone in the same room, with or without internet.
          </p>
          <div className="actions">
            <LinkButton href="#download">Get Zap</LinkButton>
            <LinkButton href="#app" variant="outline">
              See the app
            </LinkButton>
          </div>
        </div>
        <div className="hero-shots">
          <Image
            className={`shot shot-back ${enter} delay-300 duration-1000`}
            src={screenshots[1].src}
            alt={screenshots[1].alt}
            width={1080}
            height={1920}
            sizes="(max-width: 900px) 40vw, 260px"
            priority
          />
          <Image
            className={`shot shot-front ${enter} delay-150 duration-1000`}
            src={screenshots[0].src}
            alt={screenshots[0].alt}
            width={1080}
            height={1920}
            sizes="(max-width: 900px) 48vw, 300px"
            priority
          />
        </div>
      </section>

      <section className="section container" id="why">
        <Reveal>
          <h2>Why send it directly</h2>
          <p className="section-lede">
            A cloud link makes you upload first and leaves a copy behind. Zap
            skips both.
          </p>
        </Reveal>
        <Reveal>
          <div className="compare" role="table" aria-label="Cloud link compared with Zap">
            <div className="compare-row compare-head" role="row">
              <span role="columnheader" />
              <span role="columnheader">Cloud link</span>
              <span role="columnheader" className="text-primary">
                Zap
              </span>
            </div>
            {comparison.map((row) => (
              <div className="compare-row" role="row" key={row.topic}>
                <span role="rowheader" className="compare-topic">{row.topic}</span>
                <span role="cell">{row.cloud}</span>
                <span role="cell" className="compare-zap">{row.zap}</span>
              </div>
            ))}
          </div>
        </Reveal>
      </section>

      <section className="section container" id="routes">
        <Reveal>
          <h2>Three ways to reach someone</h2>
          <p className="section-lede">On Auto, Zap picks the route. You can also choose one.</p>
        </Reveal>
        <ol className="columns">
          {routes.map((route, i) => (
            <li key={route.name}>
              <Reveal delay={i * 100} className="h-full">
                <Card className={`h-full p-1 ${lift}`}>
                  <CardContent className="pt-3">
                    <span className="label">{route.name}</span>
                    <h3>{route.title}</h3>
                    <p>{route.body}</p>
                  </CardContent>
                </Card>
              </Reveal>
            </li>
          ))}
        </ol>
      </section>

      <section className="section band" id="app">
        <div className="container">
          <Reveal>
            <h2>The app</h2>
            <p className="section-lede">A short walkthrough, then the screens.</p>
          </Reveal>
          <Reveal>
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
          </Reveal>
          <ul className="gallery" aria-label="Zap screenshots">
            {screenshots.map((shot, i) => (
              <li key={shot.src}>
                <Reveal delay={i * 80}>
                  <figure className="group">
                    <Image
                      src={shot.src}
                      alt={shot.alt}
                      width={1080}
                      height={1920}
                      sizes="(max-width: 700px) 44vw, 200px"
                      className="transition duration-300 motion-safe:group-hover:-translate-y-1 group-hover:border-primary/60"
                    />
                    <figcaption>{shot.title}</figcaption>
                  </figure>
                </Reveal>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section className="section container" id="how-it-works">
        <Reveal>
          <h2>How a transfer goes</h2>
        </Reveal>
        <ol className="columns numbered">
          {steps.map((step, i) => (
            <li key={step.title}>
              <Reveal delay={i * 100}>
                <h3>{step.title}</h3>
                <p>{step.body}</p>
              </Reveal>
            </li>
          ))}
        </ol>
      </section>

      <section className="section band" id="security">
        <div className="container">
          <Reveal>
            <h2>Security</h2>
            <p className="section-lede">
              What protects a transfer, and where your files do and do not go.
              Read the full <Link href="/privacy">privacy policy</Link>.
            </p>
          </Reveal>
          <ul className="columns">
            {security.map((item, i) => (
              <li key={item.title}>
                <Reveal delay={i * 100} className="h-full">
                  <Card className={`h-full p-1 ${lift}`}>
                    <CardContent className="pt-3">
                      <h3>{item.title}</h3>
                      <p>{item.body}</p>
                    </CardContent>
                  </Card>
                </Reveal>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section className="section container" id="faq">
        <Reveal>
          <h2>Questions</h2>
        </Reveal>
        <Reveal>
          <Accordion className="mt-8 max-w-[760px]">
            {faq.map((item) => (
              <AccordionItem key={item.q} value={item.q}>
                <AccordionTrigger>{item.q}</AccordionTrigger>
                <AccordionContent>{item.a}</AccordionContent>
              </AccordionItem>
            ))}
          </Accordion>
        </Reveal>
      </section>

      <section className="section band download" id="download">
        <div className="container">
          <Reveal>
            <div className="flex flex-wrap items-center gap-3">
              <h2>Get Zap</h2>
              {release ? (
                <Badge variant="outline" className="font-mono">
                  {release.tag} &middot; {release.date}
                </Badge>
              ) : null}
            </div>
            <p className="section-lede">
              Pick your platform. You sign in with an account to use friends and
              remote transfers.
            </p>
          </Reveal>
          <ul className="columns">
            {platforms.map((platform, i) => (
              <li key={platform.name}>
                <Reveal delay={i * 100} className="h-full">
                  <Card className={`h-full p-1 ${lift}`}>
                    <CardContent className="flex h-full flex-col gap-4 pt-3">
                      <div>
                        <h3>{platform.name}</h3>
                        <p>{platform.requirement}</p>
                      </div>
                      <LinkButton
                        href={hrefs[platform.href]}
                        external={platform.href !== "alpha"}
                        variant={platform.href === "alpha" ? "outline" : "default"}
                        className="mt-auto w-full"
                      >
                        {platform.cta}
                      </LinkButton>
                    </CardContent>
                  </Card>
                </Reveal>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <AlphaSignup />
    </main>
  );
}
