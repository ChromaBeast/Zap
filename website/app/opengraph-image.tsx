import { ImageResponse } from "next/og";

export const alt = "Zap: send files straight to the other device";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export default function OpengraphImage() {
  return new ImageResponse(
    (
      <div
        style={{
          width: "100%",
          height: "100%",
          display: "flex",
          flexDirection: "column",
          justifyContent: "space-between",
          background: "#111110",
          color: "#f5f3ef",
          padding: 80,
        }}
      >
        <div style={{ fontSize: 44, fontWeight: 700, color: "#4a95ff" }}>Zap</div>
        <div style={{ display: "flex", flexDirection: "column" }}>
          <div style={{ fontSize: 88, fontWeight: 700, lineHeight: 1.05, letterSpacing: -2 }}>
            Send files straight to the other device.
          </div>
          <div style={{ fontSize: 34, color: "#a6a39c", marginTop: 28 }}>
            Windows, macOS and Android. No upload step, no public link.
          </div>
        </div>
      </div>
    ),
    size,
  );
}
