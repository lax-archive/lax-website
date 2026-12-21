import fs from "node:fs";
import vm from "node:vm";
import { describe, expect, it } from "vitest";

describe("landing page submission preview", () => {
  it("shows the first ten matching rows and links the rest to the standalone library", () => {
    const rows = Array.from({ length: 25 }, (_, index) => ({
      dataset: {
        searchTitle: `submission needle${index}`,
        searchConcepts: "",
        searchOrder: String(index),
        state: "registered",
        tags: index === 24 ? "|logic|" : "|algebra|",
      } as Record<string, string | undefined>,
      hidden: false,
      setAttribute(name: string, value: string) {
        if (name === "hidden") this.hidden = true;
        (this as any)[name] = value;
      },
    }));
    const empty = { hidden: true };
    const children: any[] = [...rows, empty];
    const submissions = {
      dataset: { pageSize: "10" },
      querySelectorAll(selector: string) {
        if (selector === "li[data-search], li[data-search-title]" || selector === "li[data-search-title]") return rows;
        return [];
      },
      querySelector() { return null; },
      insertBefore(row: any, reference: any) {
        const current = children.indexOf(row);
        if (current >= 0) children.splice(current, 1);
        children.splice(children.indexOf(reference), 0, row);
      },
    };
    const searchListeners = new Map<string, () => void>();
    const search = {
      value: "",
      addEventListener(name: string, listener: () => void) { searchListeners.set(name, listener); },
    };
    const linkAttributes = new Map<string, string>([["href", "submissions/"]]);
    const allLink = {
      dataset: { total: "25" } as Record<string, string | undefined>,
      firstChild: { nodeType: 3, textContent: "All 25 submissions " },
      getAttribute: (name: string) => linkAttributes.get(name) ?? null,
      setAttribute: (name: string, value: string) => linkAttributes.set(name, value),
    };
    const status = { textContent: "" };
    const tagButton = (tag: string, label: string) => {
      const labelNode = { textContent: label };
      const badge = { textContent: "" };
      const attributes = new Map<string, string>();
      return {
        dataset: { tagFilter: tag },
        offsetTop: 0,
        hidden: false,
        addEventListener: () => undefined,
        querySelector: (selector: string) => selector === "span" ? labelNode : selector === "b" ? badge : null,
        setAttribute: (name: string, value: string) => attributes.set(name, value),
        badge,
        attributes,
      };
    };
    const tagButtons = [
      tagButton("", "All"),
      tagButton("logic", "Logic"),
      tagButton("algebra", "Algebra"),
    ];
    const byId = new Map<string, any>([
      ["submissions-list", submissions],
      ["submissions-list-empty", empty],
      ["submissions-all-link", allLink],
      ["tag-results-status", status],
      ["submissions-search", search],
    ]);
    const document = {
      readyState: "complete",
      fonts: undefined,
      getElementById: (id: string) => byId.get(id) ?? null,
      querySelector: (selector: string) => {
        const match = /^\[data-tag-filter="(.*)"\]$/.exec(selector);
        return match ? tagButtons.find((tag) => tag.dataset.tagFilter === match[1]) ?? null : null;
      },
      querySelectorAll: (selector: string) => selector === "[data-tag-filter]" ? tagButtons : [],
      addEventListener: () => undefined,
    };
    const window = {
      matchMedia: () => ({ matches: false }),
      addEventListener: () => undefined,
      location: { search: "" },
    };
    const context = {
      CSS: { escape: (value: string) => value },
      document,
      window,
      URLSearchParams,
      cancelAnimationFrame: () => undefined,
      requestAnimationFrame: (callback: () => void) => callback(),
    };

    vm.createContext(context);
    vm.runInContext(fs.readFileSync("assets/site/sidebar.js", "utf8"), context);

    const visibleCount = () => rows.filter((row) => !row.hidden).length;
    expect(visibleCount()).toBe(10);
    expect(status.textContent).toBe("Showing 10 of 25 submissions.");
    expect(tagButtons.map((tag) => tag.badge.textContent)).toEqual(["25", "1", "24"]);
    expect(linkAttributes.get("href")).toBe("submissions/");
    expect(allLink.firstChild.textContent).toBe("All 25 submissions ");

    // A search with more matches than the preview shows hands its result
    // over to the standalone library.
    search.value = "needle1";
    searchListeners.get("input")!();
    expect(visibleCount()).toBe(10);
    expect(status.textContent).toBe("Showing 10 of 11 submissions matching your search.");
    expect(linkAttributes.get("href")).toBe("submissions/?q=needle1");
    expect(allLink.firstChild.textContent).toBe("All 11 matching submissions ");

    search.value = "needle24";
    searchListeners.get("input")!();
    expect(visibleCount()).toBe(1);
    expect(status.textContent).toBe("Showing 1 submission matching your search.");
    expect(tagButtons.map((tag) => tag.badge.textContent)).toEqual(["1", "1", "0"]);
    expect(tagButtons[0]!.attributes.get("aria-label")).toBe("All, 1 submission");
    expect(tagButtons[2]!.attributes.get("aria-label")).toBe("Algebra, 0 submissions");
    expect(linkAttributes.get("href")).toBe("submissions/");
    expect(allLink.firstChild.textContent).toBe("All 25 submissions ");

    search.value = "";
    searchListeners.get("input")!();
    expect(visibleCount()).toBe(10);
    expect(linkAttributes.get("href")).toBe("submissions/");
  });
});
