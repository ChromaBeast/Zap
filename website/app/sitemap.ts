import type { MetadataRoute } from "next";
import { PRIVACY_UPDATED_ISO } from "@/lib/legal";
import { siteUrl } from "@/lib/seo";
import { changelog } from "./changelog/entries";

export default function sitemap(): MetadataRoute.Sitemap {
  const latestChange = changelog[0]?.date;
  const pages: [string, string | undefined][] = [
    ["", latestChange],
    ["/changelog", latestChange],
    ["/privacy", PRIVACY_UPDATED_ISO],
    ["/delete-account", PRIVACY_UPDATED_ISO],
  ];
  return pages.map(([path, lastModified]) => ({
    url: `${siteUrl}${path}`,
    ...(lastModified ? { lastModified } : {}),
  }));
}
