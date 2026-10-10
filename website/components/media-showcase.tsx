import Image from "next/image";

const screenshots = [
  {
    src: "/screenshots/01-share-anywhere.webp",
    alt: "Zap home screen with a file sharing entry point and device destinations.",
    title: "Share anywhere",
  },
  {
    src: "/screenshots/02-recipient-first.webp",
    alt: "Zap recipient picker with connection options and a Pixel device row.",
    title: "Choose a recipient",
  },
  {
    src: "/screenshots/03-choose-files.webp",
    alt: "Android file picker with multiple files selected to send in Zap.",
    title: "Choose files",
  },
  {
    src: "/screenshots/04-transfer-preferences.webp",
    alt: "Zap notification settings with blue enabled transfer alert switches.",
    title: "Transfer preferences",
  },
  {
    src: "/screenshots/05-choose-your-theme.webp",
    alt: "Zap appearance settings with theme choices.",
    title: "Choose your theme",
  },
];

export function MediaShowcase() {
  return (
    <section className="section-dark media-showcase-section" aria-labelledby="media-showcase-title">
      <div className="site-container">
        <div className="section-head-center">
          <h2 id="media-showcase-title" className="section-title">
            See Zap in action.
          </h2>
          <p className="section-desc-center">
            A closer look at sharing, connecting, and making Zap your own.
          </p>
        </div>

        <div className="media-showcase-video-frame">
          <video
            className="media-showcase-video"
            controls
            playsInline
            preload="metadata"
            poster="/media/zap-promo-poster.webp"
            width={1280}
            height={720}
            aria-label="Zap product demonstration"
          >
            <source src="/media/zap-promo-720p.mp4" type="video/mp4" />
            Your browser does not support embedded video. You can{" "}
            <a href="/media/zap-promo-720p.mp4">open the Zap product demonstration</a>.
          </video>
        </div>

        <ul className="media-showcase-gallery" aria-label="Zap app screenshots">
          {screenshots.map((screenshot) => (
            <li key={screenshot.src} className="media-showcase-item">
              <figure>
                <Image
                  className="media-showcase-image"
                  src={screenshot.src}
                  alt={screenshot.alt}
                  width={1080}
                  height={1920}
                  sizes="(max-width: 639px) 44vw, (max-width: 1023px) 30vw, 18vw"
                />
                <figcaption className="media-showcase-caption">{screenshot.title}</figcaption>
              </figure>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
