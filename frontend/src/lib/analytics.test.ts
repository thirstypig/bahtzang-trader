import { describe, it, expect } from "vitest";
import { GA_MEASUREMENT_ID, GA_PRODUCTION_HOSTS, gtagInitScript, isProductionHost } from "./analytics";

describe("isProductionHost", () => {
  it("allows the production domains", () => {
    expect(isProductionHost("www.bahtzang.com")).toBe(true);
    expect(isProductionHost("bahtzang.com")).toBe(true);
    expect(isProductionHost("WWW.Bahtzang.com")).toBe(true);
  });

  it("rejects the Railway default domain, localhost and look-alikes", () => {
    for (const h of [
      "bahtzang-frontend-production.up.railway.app",
      "localhost",
      "127.0.0.1",
      "vouch.bahtzang.com",
      "bahtzang.com.evil.example",
      "",
    ]) {
      expect(isProductionHost(h)).toBe(false);
    }
  });

  it("keeps the allow-list to exactly the two production hosts", () => {
    expect([...GA_PRODUCTION_HOSTS].sort()).toEqual(["bahtzang.com", "www.bahtzang.com"]);
  });
});

describe("gtagInitScript", () => {
  type FakeWin = { dataLayer?: unknown[]; gtag?: unknown };

  function run(hostname: string) {
    const win: FakeWin = {};
    const appended: HTMLScriptElement[] = [];
    const doc = {
      createElement: (tag: string) => document.createElement(tag),
      head: { appendChild: (el: HTMLScriptElement) => appended.push(el) },
    };
    const fn = new Function("location", "document", "window", gtagInitScript());
    fn({ hostname }, doc, win);
    return { win, appended };
  }

  it("injects gtag.js and runs config on the production host", () => {
    const { win, appended } = run("www.bahtzang.com");
    expect(appended).toHaveLength(1);
    expect(appended[0].src).toBe(`https://www.googletagmanager.com/gtag/js?id=${GA_MEASUREMENT_ID}`);
    expect(appended[0].async).toBe(true);
    const calls = (win.dataLayer ?? []).map((a) => Array.from(a as ArrayLike<unknown>));
    expect(calls.map((c) => c[0])).toEqual(["js", "config"]);
    expect(calls[1][1]).toBe(GA_MEASUREMENT_ID);
  });

  it("does nothing on the Railway default domain or localhost", () => {
    for (const h of ["bahtzang-frontend-production.up.railway.app", "localhost"]) {
      const { win, appended } = run(h);
      expect(appended).toHaveLength(0);
      expect(win.dataLayer).toBeUndefined();
    }
  });
});
