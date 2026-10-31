import type { Metadata } from "next";
import { Bricolage_Grotesque, Geist, Geist_Mono } from "next/font/google";
import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import "./globals.css";

const display = Bricolage_Grotesque({
  variable: "--font-bricolage",
  subsets: ["latin"],
  display: "swap",
});

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
  display: "swap",
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
  display: "swap",
});

const description =
  "Zap is a direct file transfer app for Windows, macOS and Android. Send to your devices, friends or people nearby with no upload step and no public link.";

export const metadata: Metadata = {
  metadataBase: new URL("https://zap-website.vercel.app"),
  title: "Zap: send files straight to the other device",
  description,
  openGraph: {
    title: "Zap: send files straight to the other device",
    description,
    type: "website",
    siteName: "Zap",
  },
  twitter: {
    card: "summary_large_image",
    title: "Zap: send files straight to the other device",
    description,
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="en"
      className={`${display.variable} ${geistSans.variable} ${geistMono.variable}`}
    >
      <body>
        <SiteHeader />
        {children}
        <SiteFooter />
      </body>
    </html>
  );
}
