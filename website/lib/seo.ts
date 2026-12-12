import type { Metadata } from "next";

export const siteUrl = "https://zap.sheershjaiswal.in";

const image = {
  url: "/opengraph-image",
  width: 1200,
  height: 630,
  alt: "Zap: send files straight to the other device",
};

/** Full metadata for one page, so child pages keep the shared social tags. */
export function pageMetadata(path: string, title: string, description: string): Metadata {
  const fullTitle = `${title} | Zap`;
  return {
    title,
    description,
    alternates: { canonical: path },
    openGraph: {
      type: "website",
      siteName: "Zap",
      locale: "en_US",
      url: path,
      title: fullTitle,
      description,
      images: [image],
    },
    twitter: { card: "summary_large_image", title: fullTitle, description, images: [image.url] },
  };
}
