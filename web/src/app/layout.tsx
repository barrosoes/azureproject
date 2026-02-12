import type { Metadata } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import Script from "next/script";
import { ConsentGatedGtm } from "@/components/ConsentGatedGtm";
import "./globals.css";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: "Platform Site",
  description: "Azure SWA + Front Door + Sanity reference implementation",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  const oneTrustDomainScript = process.env.NEXT_PUBLIC_ONETRUST_DOMAIN_SCRIPT;
  const gtmId = process.env.NEXT_PUBLIC_GTM_ID;
  const gtmConsentGroups = process.env.NEXT_PUBLIC_ONETRUST_GTM_GROUPS;

  return (
    <html lang="en">
      <body className={`${geistSans.variable} ${geistMono.variable}`}>
        {/* OneTrust (consent) */}
        {oneTrustDomainScript ? (
          <Script
            id="onetrust"
            strategy="afterInteractive"
            src="https://cdn.cookielaw.org/scripttemplates/otSDKStub.js"
            data-domain-script={oneTrustDomainScript}
          />
        ) : null}

        {/* Google Tag Manager (gated by OneTrust consent groups) */}
        {gtmId ? <ConsentGatedGtm gtmId={gtmId} requiredGroupsCsv={gtmConsentGroups} /> : null}

        {children}
      </body>
    </html>
  );
}
