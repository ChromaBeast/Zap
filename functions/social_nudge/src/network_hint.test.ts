import { setSecretValue, resetHarness } from "./test_harness";
import { clientNetworkScope, deriveNetworkHint } from "./network_hint";

describe("network hint", () => {
  beforeEach(() => {
    resetHarness();
  });

  test("uses the last forwarded hop, not caller-supplied entries", () => {
    expect(
      clientNetworkScope({
        headers: { "x-forwarded-for": "10.0.0.1, 203.0.113.7" },
        ip: "10.0.0.1",
      }),
    ).toBe("4:203.0.113.7");
  });

  test("falls back to the socket address", () => {
    expect(clientNetworkScope({ ip: "::ffff:198.51.100.2" })).toBe(
      "4:198.51.100.2",
    );
  });

  test("reads every spelling of an IPv4-mapped address alike", () => {
    for (const ip of [
      "::ffff:198.51.100.2",
      "::FFFF:c633:6402",
      "0:0:0:0:0:ffff:c633:6402",
      "0000:0000:0000:0000:0000:ffff:198.51.100.2",
      "[::ffff:c633:6402]:443",
    ]) {
      expect(clientNetworkScope({ ip })).toBe("4:198.51.100.2");
    }
    expect(clientNetworkScope({ ip: "::fffe:c633:6402" })).toBe("6:0:0:0:0");
  });

  test("groups IPv6 callers by /64", () => {
    const a = clientNetworkScope({ ip: "2001:db8:abcd:12::1" });
    const b = clientNetworkScope({ ip: "2001:0db8:abcd:0012:ffff::9" });
    expect(a).toBe("6:2001:db8:abcd:12");
    expect(b).toBe(a);
    expect(clientNetworkScope({ ip: "2001:db8:abcd:13::1" })).not.toBe(a);
  });

  test("rejects unparseable addresses", () => {
    expect(clientNetworkScope({ ip: "not-an-ip" })).toBeNull();
    expect(clientNetworkScope({})).toBeNull();
  });

  test("refuses to derive a hint without the secret", () => {
    expect(() => deriveNetworkHint("4:203.0.113.7", "192.168.1")).toThrow();
  });

  test("hint depends on both the public scope and the LAN prefix", () => {
    setSecretValue("ZAP_NETWORK_HINT_SECRET", "s");
    const base = deriveNetworkHint("4:203.0.113.7", "192.168.1");
    expect(deriveNetworkHint("4:203.0.113.8", "192.168.1")).not.toBe(base);
    expect(deriveNetworkHint("4:203.0.113.7", "192.168.2")).not.toBe(base);
    expect(deriveNetworkHint("4:203.0.113.7", "192.168.1")).toBe(base);
  });
});
