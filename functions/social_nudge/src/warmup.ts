/**
 * Warm-up pings let the app wake a function's instance ahead of a real call,
 * hiding cold-start latency without paying for minInstances. A warm-up call
 * does no work and touches no data.
 */
export function isWarmupRequest(data: unknown): boolean {
  return (
    typeof data === "object" &&
    data !== null &&
    (data as { warmup?: unknown }).warmup === true
  );
}

export const WARMUP_RESPONSE = { warmed: true } as const;
