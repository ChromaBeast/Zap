export type Release = { tag: string; date: string };

/** Latest published desktop release, or null if GitHub is unreachable. Cached for an hour. */
export async function getLatestRelease(): Promise<Release | null> {
  try {
    const res = await fetch("https://api.github.com/repos/ChromaBeast/Zap-releases/releases/latest", {
      headers: { Accept: "application/vnd.github+json" },
      next: { revalidate: 3600 },
    });
    if (!res.ok) return null;
    const data = (await res.json()) as { tag_name?: string; published_at?: string };
    if (!data.tag_name || !data.published_at) return null;
    const date = new Date(data.published_at).toLocaleDateString("en-US", {
      year: "numeric",
      month: "short",
      day: "numeric",
      timeZone: "UTC",
    });
    return { tag: data.tag_name, date };
  } catch {
    return null;
  }
}
