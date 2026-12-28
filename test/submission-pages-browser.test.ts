import fs from "node:fs";
import path from "node:path";
import { chromium, firefox, webkit, type Page } from "playwright-core";
import { describe, expect, it } from "vitest";
import { siteAssetPath } from "../src/sitegen/assets.js";

const browserName = (process.env.GRAPH_BROWSER ?? "chromium") as "chromium" | "firefox" | "webkit";

/** The standalone library's markup, reduced to what sidebar.js reads. */
function libraryPage(count: number): string {
  const rows = Array.from({ length: count }, (_, index) => {
    const state = index < count - 10 ? "registered" : "draft";
    const tags = index % 3 === 0 ? "|logic|v4.33.0|" : "|algebra|v4.33.0|";
    return `<li class="submissions-list-item" data-search-title="lax-${index} submission number${index}" data-search-concepts="" data-state="${state}" data-env="v4.33.0" data-search-order="${index}" data-tags="${tags}"><a class="submissions-list-link" href="../lax-${index}/index.html"><span class="submissions-list-title">Submission ${index}</span></a>
<span class="submissions-list-counts">1 concept, 0 proofs <span class="status-pill state-${state}">${state}</span></span></li>`;
  });
  return `<!doctype html><meta charset="utf-8"><link rel="stylesheet" href="/assets/style.css">
<header class="site-header"></header>
<section class="landing-action-panel submissions-library submissions-page-library" id="submissions-library">
<input id="submissions-search" class="filter-input submissions-library-search" type="search" aria-label="Search submissions">
<section class="tag-browser"><div class="tag-chip-list">
<button class="tag-chip" type="button" data-tag-filter="" aria-pressed="true"><span>All</span><b>${count}</b></button>
<button class="tag-chip" type="button" data-tag-filter="logic" aria-pressed="false"><span>Logic</span><b>0</b></button>
</div><p class="tag-results-status" id="tag-results-status" aria-live="polite"></p></section>
<ul class="submissions-list" id="submissions-list" data-page-size="50" tabindex="-1">
${rows.join("\n")}
<li id="submissions-list-empty" class="submissions-list-empty" hidden>No submissions match.</li>
</ul>
<div class="submissions-pager" id="submissions-pager" hidden>
<p class="submissions-pager-range" id="submissions-pager-range"></p>
<nav class="pagination" id="submissions-pagination" aria-label="Pagination"></nav>
</div>
</section>
<script src="/assets/sidebar.js"></script>`;
}

async function serve(page: Page, count: number): Promise<void> {
  await page.route("**/*", async (route) => {
    const url = new URL(route.request().url());
    if (url.pathname === "/submissions/") await route.fulfill({ contentType: "text/html", body: libraryPage(count) });
    else if (url.pathname === "/assets/style.css" || url.pathname === "/assets/sidebar.js")
      await route.fulfill({
        contentType: url.pathname.endsWith(".css") ? "text/css" : "text/javascript",
        body: fs.readFileSync(siteAssetPath(path.basename(url.pathname))),
      });
    else await route.abort();
  });
}

const shownRows = (page: Page) => page.$$eval("#submissions-list li[data-search-title]:not([hidden])",
  (rows) => rows.map((row) => Number(row.getAttribute("data-search-order"))));
const pagerState = (page: Page) => page.evaluate(() => ({
  hidden: document.getElementById("submissions-pager")!.hidden,
  range: document.getElementById("submissions-pager-range")!.textContent,
  items: [...document.querySelectorAll("#submissions-pagination li > *")].map((node) =>
    `${node.tagName.toLowerCase()}:${node.textContent!.trim()}${node.getAttribute("aria-current") ? "*" : ""}${node.getAttribute("aria-disabled") ? "!" : ""}`),
}));

describe.runIf(Boolean(process.env.GRAPH_CHROME))("standalone submission library pages", () => {
  it("pages fifty filtered rows at a time with addressable, history-aware pages", async () => {
    const browser = await { chromium, firefox, webkit }[browserName].launch({ headless: true,
      ...(browserName === "chromium" ? { executablePath: process.env.GRAPH_CHROME, args: ["--no-sandbox"] } : {}),
    });
    try {
      const page = await browser.newPage({ viewport: { width: 390, height: 700 } });
      const errors: string[] = [];
      page.on("pageerror", (error) => errors.push(error.message));
      await serve(page, 120);
      const origin = "https://library.test";

      await page.goto(`${origin}/submissions/`);
      expect(await shownRows(page)).toEqual(Array.from({ length: 50 }, (_, index) => index));
      expect(await pagerState(page)).toEqual({ hidden: false, range: "Showing 1–50 of 120",
        items: ["span:‹ Previous!", "a:1*", "a:2", "a:3", "a:Next ›"] });
      expect(await page.textContent("#tag-results-status")).toBe("Showing 1–50 of 120 submissions.");
      // The disabled end is text, not a link, so Tab never stops on it.
      expect(await page.$$eval("#submissions-pagination [aria-disabled]", (nodes) => nodes.map((node) => node.tagName))).toEqual(["SPAN"]);
      expect(await page.getAttribute("#submissions-pagination a[rel=next]", "href")).toBe("/submissions/?page=2");

      await page.click("#submissions-pagination a[rel=next]");
      await page.waitForURL(`${origin}/submissions/?page=2`);
      expect(await shownRows(page)).toEqual(Array.from({ length: 50 }, (_, index) => 50 + index));
      expect(await page.evaluate(() => document.activeElement?.id)).toBe("submissions-list");
      expect((await pagerState(page)).items).toEqual(["a:‹ Previous", "a:1", "a:2*", "a:3", "a:Next ›"]);
      // The rows of other pages stay reachable by the browser's Find.
      expect(await page.$$eval("#submissions-list li[hidden=until-found]", (rows) => rows.length)).toBe(70);

      await page.click('#submissions-pagination a[aria-label="Page 3"]');
      expect(await pagerState(page)).toMatchObject({ range: "Showing 101–120 of 120",
        items: ["a:‹ Previous", "a:1", "a:2", "a:3*", "span:Next ›!"] });
      await page.goBack();
      await page.waitForURL(`${origin}/submissions/?page=2`);
      expect((await shownRows(page))[0]).toBe(50);
      await page.goBack();
      await page.waitForURL(`${origin}/submissions/`);
      expect((await shownRows(page))[0]).toBe(0);
      await page.goForward();
      expect((await shownRows(page))[0]).toBe(50);

      // A search starts again on its first page and stays in the address.
      // The history.replaceState notification can reach Playwright after fill resolves.
      await page.fill("#submissions-search", "number1");
      await page.waitForURL(`${origin}/submissions/?q=number1`);
      expect((await shownRows(page)).length).toBe(31);
      expect((await pagerState(page)).hidden).toBe(true);
      await page.fill("#submissions-search", "");
      await page.waitForURL(`${origin}/submissions/`);

      // A topic also returns to page 1; the page then counts its rows.
      await page.click("#submissions-pagination a[rel=next]");
      await page.click('[data-tag-filter="logic"]');
      await page.waitForURL(`${origin}/submissions/?tag=logic`);
      expect(await pagerState(page)).toMatchObject({ hidden: true, range: "Showing 1–40 of 40" });

      // Addresses are shareable: the search comes back from the URL, and a
      // page past the end clamps to the last one.
      await page.goto(`${origin}/submissions/?q=number1`);
      expect(await page.inputValue("#submissions-search")).toBe("number1");
      expect((await shownRows(page)).length).toBe(31);
      await page.goto(`${origin}/submissions/?page=99`);
      await page.waitForURL(`${origin}/submissions/?page=3`);
      expect((await shownRows(page))[0]).toBe(100);

      // The browser's own find-in-page reveals a hidden="until-found" row
      // of another page; a text fragment drives the same reveal, and the
      // library turns to that row's page.
      await page.goto(`${origin}/submissions/#:~:text=Submission%2075`);
      await expect.poll(() => page.url()).toBe(`${origin}/submissions/?page=2`);
      expect((await shownRows(page))[0]).toBe(50);
      expect((await pagerState(page)).items).toContain("a:2*");
      expect(errors).toEqual([]);

      // Without JavaScript the page lists every row and no navigation.
      const plain = await browser.newPage({ javaScriptEnabled: false });
      await serve(plain, 120);
      await plain.goto(`${origin}/submissions/`);
      expect((await shownRows(plain)).length).toBe(120);
      expect(await plain.isVisible("#submissions-pager")).toBe(false);
    } finally {
      await browser.close();
    }
  }, 30_000);
});
