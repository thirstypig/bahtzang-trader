export const GA_MEASUREMENT_ID = "G-P1W4024MVE";

// GA loads only on the real domain. The Railway default domain
// (bahtzang-frontend-production.up.railway.app) and localhost would otherwise
// report into the live "Bahtzang.com" GA4 property.
export const GA_PRODUCTION_HOSTS = ["www.bahtzang.com", "bahtzang.com"] as const;

export function isProductionHost(hostname: string): boolean {
  return (GA_PRODUCTION_HOSTS as readonly string[]).includes(hostname.toLowerCase());
}

/**
 * Inline script run by next/script (afterInteractive): checks the hostname,
 * then injects gtag.js and runs config. On any other host it does nothing.
 */
export function gtagInitScript(): string {
  const hosts = JSON.stringify(GA_PRODUCTION_HOSTS);
  const id = JSON.stringify(GA_MEASUREMENT_ID);
  return (
    `(function(){if(${hosts}.indexOf(location.hostname.toLowerCase())===-1)return;` +
    `var s=document.createElement("script");s.async=true;` +
    `s.src="https://www.googletagmanager.com/gtag/js?id="+${id};document.head.appendChild(s);` +
    `window.dataLayer=window.dataLayer||[];function gtag(){window.dataLayer.push(arguments);}window.gtag=gtag;` +
    `gtag("js",new Date());gtag("config",${id});})();`
  );
}
