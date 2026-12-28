const WINDOW_MS = 60 * 60 * 1000;
const MAX_VISITORS = 5000;

/**
 * A per-visitor hourly limit held in this server instance's memory. It is a
 * best-effort stand-in: other instances and restarts start their own count.
 */
export function createVisitorLimit(maxPerWindow: number) {
  const visitors = new Map<string, { start: number; count: number }>();

  return function allow(visitor: string, now: number = Date.now()): boolean {
    const entry = visitors.get(visitor);
    if (entry && now - entry.start < WINDOW_MS) {
      if (entry.count >= maxPerWindow) return false;
      entry.count += 1;
      return true;
    }
    // Re-inserting keeps the map ordered by window start, oldest first.
    visitors.delete(visitor);
    if (visitors.size >= MAX_VISITORS) {
      const oldest = visitors.keys().next().value;
      if (oldest !== undefined) visitors.delete(oldest);
    }
    visitors.set(visitor, { start: now, count: 1 });
    return true;
  };
}
