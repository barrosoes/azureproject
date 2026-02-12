"use client";

import Script from "next/script";
import { useEffect, useMemo, useState } from "react";

declare global {
  interface Window {
    OnetrustActiveGroups?: string;
    OptanonWrapper?: () => void;
  }
}

function hasConsent(requiredGroups: string[]): boolean {
  if (requiredGroups.length === 0) return false;
  const groups = (window.OnetrustActiveGroups || "")
    .split(",")
    .map((s) => s.trim())
    .filter(Boolean);
  return requiredGroups.some((g) => groups.includes(g));
}

export function ConsentGatedGtm(props: { gtmId: string; requiredGroupsCsv?: string }) {
  const requiredGroups = useMemo(() => {
    const raw = props.requiredGroupsCsv || "";
    return raw
      .split(",")
      .map((s) => s.trim())
      .filter(Boolean);
  }, [props.requiredGroupsCsv]);

  const [enabled, setEnabled] = useState(false);

  useEffect(() => {
    // Called by OneTrust after consent is resolved/changed.
    const prev = window.OptanonWrapper;
    window.OptanonWrapper = () => {
      try {
        setEnabled(hasConsent(requiredGroups));
      } finally {
        prev?.();
      }
    };

    // Fallback: poll a few times after load.
    let tries = 0;
    const t = setInterval(() => {
      tries += 1;
      setEnabled(hasConsent(requiredGroups));
      if (tries >= 10) clearInterval(t);
    }, 500);

    return () => {
      clearInterval(t);
      window.OptanonWrapper = prev;
    };
  }, [requiredGroups]);

  if (!enabled) return null;

  return (
    <Script id="gtm" strategy="afterInteractive">{`
      (function(w,d,s,l,i){w[l]=w[l]||[];w[l].push({'gtm.start':
      new Date().getTime(),event:'gtm.js'});var f=d.getElementsByTagName(s)[0],
      j=d.createElement(s),dl=l!='dataLayer'?'&l='+l:'';j.async=true;j.src=
      'https://www.googletagmanager.com/gtm.js?id='+i+dl;f.parentNode.insertBefore(j,f);
      })(window,document,'script','dataLayer','${props.gtmId}');
    `}</Script>
  );
}

