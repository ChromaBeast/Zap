import type { MetadataRoute } from "next";
import { siteUrl } from "@/lib/seo";

export default function sitemap(): MetadataRoute.Sitemap {
  return ["", "/changelog", "/privacy", "/delete-account"].map((path) => ({
    url: `${siteUrl}${path}`,
  }));
}
