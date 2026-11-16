import { expect, test, type Page } from "./fixtures";
import { adminMediaRecords, filterAdminMedia, findAdminMedia, mediaDetailHref } from "../src/lib/admin-media-library";
import { heritageImageEntries, heritageImages } from "../src/lib/heritage-images";

const library = "/admin/media-library";
const estate = findAdminMedia("prithimpashaZamindarBari")!;
const detail = mediaDetailHref(estate.key);
const search = (page: Page) => page.getByRole("searchbox", { name: "Search photograph or heritage subject" });
async function unclipped(page: Page) {
  expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
  for (const node of await page.locator("main h1, main h2, main h3, main p, main a, main button, main dd, main dt, main figcaption").all()) {
    if (!await node.isVisible()) continue;
    expect(await node.evaluate((element) => element.scrollWidth - element.clientWidth), (await node.textContent()) ?? "").toBeLessThanOrEqual(1);
  }
}
async function loaded(page: Page, alt: string) {
  const image = page.getByRole("img", { name: alt, exact: true });
  await image.scrollIntoViewIfNeeded();
  await expect.poll(() => image.evaluate((node: HTMLImageElement) => node.complete && node.naturalWidth > 0)).toBe(true);
  expect(await image.evaluate((node: HTMLImageElement) => new URL(node.currentSrc).origin === location.origin)).toBe(true);
  await expect(image).toHaveCSS("object-fit", "contain");
}
test.beforeEach(async ({ page }) => { await page.setViewportSize({ width: 390, height: 844 }); });

test("read-only catalogue is a complete projection of nine unchanged registered photographs", () => {
  expect(adminMediaRecords).toHaveLength(9);
  expect(adminMediaRecords.map((record) => record.key).sort()).toEqual(heritageImageEntries.map(([key]) => key).sort());
  for (const record of adminMediaRecords) {
    expect(record.image).toBe(heritageImages[record.key]);
    expect(record.image.src.startsWith("/images/")).toBe(true);
    expect(record.usages.length).toBeGreaterThan(0);
    expect(new Set(record.usages.map((usage) => usage.href)).size).toBe(record.usages.length);
    expect(record.usages.every((usage) => usage.href.startsWith("/"))).toBe(true);
  }
  expect(findAdminMedia("unknown")).toBeUndefined();
  expect(findAdminMedia("gopalMishtyGhor")?.format).toBe("PNG");
  expect(findAdminMedia("shahJalalDargah")?.format).toBe("JPEG");
});
test("pillar/search filters compose without mutating fixture or credit data", () => {
  const before = JSON.stringify(heritageImageEntries);
  expect(filterAdminMedia("", "Places")).toHaveLength(6);
  expect(filterAdminMedia("", "Food")).toHaveLength(1);
  expect(filterAdminMedia("", "Culture")).toHaveLength(2);
  expect(filterAdminMedia("  GOPAL  ", "All").map((record) => record.key)).toEqual(["gopalMishtyGhor"]);
  expect(filterAdminMedia("standing stones", "Places").map((record) => record.key)).toEqual(["jaintapurMegaliths"]);
  expect(filterAdminMedia("gopal", "Culture")).toEqual([]);
  expect(JSON.stringify(heritageImageEntries)).toBe(before);
});
test("usage metadata distinguishes related, conditional and evidence uses from built dossiers", () => {
  expect(estate.recordHref).toBe("/places/prithimpasha-zamindar-bari");
  expect(estate.usages).toContainEqual({ label: "Ali Amjad's Clock & Keane Bridge", href: "/places/ali-amjad-clock-keane-bridge", context: "Related heritage photograph" });
  expect(findAdminMedia("jaintapurMegaliths")?.recordHref).toBeUndefined();
  expect(findAdminMedia("jaintapurMegaliths")?.usages).toEqual([{ label: "Add evidence preview", href: "/add", context: "Sample evidence, not a published heritage record" }]);
  expect(findAdminMedia("jaintapurRajbari")?.recordHref).toBeUndefined();
  expect(findAdminMedia("sengKutSnem")?.recordHref).toBeUndefined();
  expect(estate.usages.find((usage) => usage.href === "/registry")?.context).toContain("only when");
  expect(adminMediaRecords.flatMap((record) => record.usages).some((usage) => usage.href.includes("jaintapur-megalithic-tombs"))).toBe(false);
});
test("dashboard links to library and mobile workspace has one active media destination", async ({ page }) => {
  await page.goto("/admin");
  const tool = page.getByRole("link", { name: /^Review Media/ });
  await expect(tool).toHaveAttribute("href", library);
  await tool.focus(); await tool.press("Enter");
  await expect(page).toHaveURL(library);
  await expect(page).toHaveTitle("Media Library | Digital Heritage Ecosystem");
  await expect(page.locator('main [lang="bn"]')).toHaveText("মিডিয়া লাইব্রেরি");
  const toggle = page.getByRole("button", { name: "Open workspace menu" });
  await toggle.click();
  const menu = page.getByRole("navigation", { name: "Mobile workspace" });
  await expect(menu.getByRole("link", { name: "Media Library", exact: true })).toHaveAttribute("aria-current", "page");
  await expect(menu.locator('[aria-current="page"]')).toHaveCount(1);
  await menu.getByRole("link", { name: "Media Library", exact: true }).focus();
  await page.keyboard.press("Escape");
  await expect(toggle).toBeFocused();
  await toggle.click();
  await menu.getByRole("link", { name: "Activity & Audit", exact: true }).click();
  await expect(page).toHaveURL("/admin/activity-audit");
  await expect(page.getByRole("heading", { name: "Activity logging not connected" })).toBeVisible();
});
test("library renders the mobile hierarchy, nine large local photos and honest prototype copy", async ({ page }) => {
  await page.goto(library);
  await expect(page.locator("main h1, main h2")).toHaveText(["Media Library", "Photograph Register"]);
  await expect(page.getByText("Local prototype media. Viewing a photograph does not verify its associated heritage record.")).toBeVisible();
  await expect(page.getByRole("status", { name: "Media results" })).toHaveText("9 of 9 photographs");
  await expect(page.locator("article")).toHaveCount(9);
  for (const record of adminMediaRecords) {
    await loaded(page, record.image.alt);
    const card = page.locator(`[data-media-key="${record.key}"]`);
    await expect(card.getByRole("heading")).toHaveText(record.subject);
    expect((await card.getByRole("img").boundingBox())!.height).toBe(250);
    await expect(card.getByRole("link")).toHaveAttribute("href", mediaDetailHref(record.key));
  }
  await expect(page.getByText("Field Evidence", { exact: true })).toHaveCount(1);
  expect(await page.locator("main").innerText()).not.toMatch(/SYL-ARC|Municipal Survey|sacred.charter|Surveilled|3240|2\.4MB|Prototype Mode Switcher/i);
  await expect(page.locator('input[type="file"], textarea, table')).toHaveCount(0);
});
test("search, filter, empty results, clear and keyboard focus behave locally", async ({ page }) => {
  await page.goto(library);
  await search(page).fill(" GOPAL ");
  await expect(page.locator("article")).toHaveCount(1);
  await expect(page.getByRole("heading", { name: "Gopal Mishty Ghor" })).toBeVisible();
  const culture = page.getByRole("button", { name: "Culture", exact: true });
  await culture.focus(); await expect(culture).toHaveCSS("outline-style", "solid"); await culture.press("Enter");
  await expect(culture).toHaveAttribute("aria-pressed", "true");
  await expect(page.getByRole("heading", { name: "No photographs found" })).toBeVisible();
  await expect(page.getByRole("status", { name: "Media results" })).toHaveText("0 of 9 photographs");
  await page.getByRole("button", { name: "Clear Filters" }).click();
  await expect(search(page)).toHaveValue("");
  await expect(page.getByRole("button", { name: "All", exact: true })).toHaveAttribute("aria-pressed", "true");
  await expect(page.locator("article")).toHaveCount(9);
  await page.getByRole("button", { name: "Places", exact: true }).click();
  await expect(page.locator("article")).toHaveCount(6);
  await page.getByRole("button", { name: "Food", exact: true }).click();
  await expect(page.locator("article")).toHaveCount(1);
  await page.getByRole("button", { name: "Culture", exact: true }).click();
  await expect(page.locator("article")).toHaveCount(2);
});
for (const record of adminMediaRecords) {
  test(`detail ${record.key} preserves image, alt text, readonly metadata and real usage links`, async ({ page }) => {
    await page.goto(mediaDetailHref(record.key));
    await expect(page).toHaveTitle("Media Detail Preview | Digital Heritage Ecosystem");
    await expect(page.getByRole("heading", { name: "Media Detail Preview", exact: true })).toBeVisible();
    await expect(page.locator('main [lang="bn"]')).toHaveText("মিডিয়ার বিবরণ");
    await loaded(page, record.image.alt);
    await expect(page.locator("dl dd")).toHaveText([record.subject, record.pillar, record.format, record.image.alt]);
    await expect(page.getByRole("heading", { name: "Photograph Details", exact: true })).toHaveCSS("font-family", /Noto Serif/);
    await expect(page.locator('main [class*="function"]')).toHaveCount(0);
    await expect(page.getByText("Existing photograph retained · Contain view")).toBeVisible();
    await expect(page.getByRole("region", { name: "Used In" }).getByRole("link")).toHaveCount(record.usages.length);
    for (const usage of record.usages) await expect(page.getByRole("region", { name: "Used In" }).getByRole("link", { name: `${usage.label} ${usage.context}`, exact: true })).toHaveAttribute("href", usage.href);
    const open = page.getByRole("link", { name: "Open Heritage Record", exact: true });
    if (record.recordHref) await expect(open).toHaveAttribute("href", record.recordHref);
    else { await expect(open).toHaveCount(0); await expect(page.getByText("No dedicated heritage detail page is available for this photograph. Use the existing destinations above.")).toBeVisible(); }
    await expect(page.locator("main input, main textarea, main form")).toHaveCount(0);
    await expect(page.locator("main button")).toHaveCount(0);
    expect(await page.locator("main").innerText()).not.toMatch(/SYL-ARC|3240|2\.4MB|specimen|verified pilot references|WCAG compliant/i);
    await page.getByRole("link", { name: "Back to Media Library", exact: true }).click();
    await expect(page).toHaveURL(library);
  });
}
test("real dossier and credits navigation work from detail", async ({ page }) => {
  await page.goto(detail);
  await page.getByRole("link", { name: "Open Heritage Record", exact: true }).click();
  await expect(page).toHaveURL("/places/prithimpasha-zamindar-bari");
  await expect(page.getByRole("heading", { name: "Prithimpasha Zamindar Bari", exact: true })).toBeVisible();
  await page.goto(detail);
  await page.locator("main").getByRole("link", { name: "Image credits & media rights", exact: true }).click();
  await expect(page).toHaveURL("/image-credits");
  await expect(page.getByText("Prototype media—rights review pending", { exact: true })).toBeVisible();
});
test("unknown key provides a branded fallback with deterministic back navigation", async ({ page }) => {
  await page.goto(`${library}/unknown`);
  await expect(page.getByRole("heading", { name: "Photograph not found" })).toBeVisible();
  await page.getByRole("link", { name: "Back to Media Library", exact: true }).click();
  await expect(page).toHaveURL(library);
});
test("browsing never reads private drafts or mutates storage or transmits changes", async ({ page }) => {
  await page.addInitScript(() => {
    localStorage.setItem("digital-heritage-contribution-draft-v1", "{corrupt untouched");
    localStorage.setItem("digital-heritage-saved-heritage-v1", "{bookmarks untouched");
    sessionStorage.setItem("media-sentinel", "untouched");
  });
  const writes: string[] = [];
  page.on("request", (request) => { if (request.method() !== "GET") writes.push(request.url()); });
  await page.goto(library);
  const before = await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }));
  await search(page).fill("Prithimpasha");
  await page.getByRole("link", { name: "View Media Details: Prithimpasha Zamindar Bari", exact: true }).click();
  await expect(page).toHaveURL(detail);
  await expect(page.locator("dl dd").first()).toHaveText(estate.subject);
  expect(await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }))).toEqual(before);
  expect(writes).toEqual([]);
});
test("media browsing works when device storage is unavailable", async ({ page }) => {
  await page.addInitScript(() => {
    Object.defineProperty(window, "localStorage", { get() { throw new Error("Storage unavailable"); } });
    Object.defineProperty(window, "sessionStorage", { get() { throw new Error("Storage unavailable"); } });
  });
  await page.goto(library);
  await search(page).fill("dhamail");
  await expect(page.locator("article")).toHaveCount(1);
  await page.getByRole("link", { name: /^View Media Details:/ }).click();
  await expect(page.getByRole("heading", { name: "Photograph Details" })).toBeVisible();
});
test("shows bilingual JavaScript guidance before this page can be opened", async ({ browser, baseURL }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto(baseURL + "/admin/media-library");
  await expect(page.locator('[data-language-selector]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'English', exact: true })).toBeDisabled();
  await expect(page.getByText('Enable JavaScript to select a language.', { exact: false })).toBeVisible();
  await expect(page.locator('form, input, textarea, select')).toHaveCount(0);
  await context.close();
});
for (const width of [320, 390, 540, 820, 1280]) {
  test(`stacked mobile-derived layouts remain unclipped at ${width}px (no desktop variant)`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    await page.goto(library); await unclipped(page);
    const cards = page.locator("article");
    expect((await cards.nth(1).boundingBox())!.y).toBeGreaterThan((await cards.nth(0).boundingBox())!.y);
    expect((await page.locator("main").boundingBox())!.width).toBeLessThanOrEqual(620);
    for (const control of await page.locator("main button, main input, main a").all()) expect((await control.boundingBox())!.height).toBeGreaterThanOrEqual(48);
    await page.goto(detail); await unclipped(page);
    const viewer = page.locator("[data-media-viewer]");
    expect((await page.getByRole("region", { name: "Photograph Details" }).boundingBox())!.y).toBeGreaterThan((await viewer.boundingBox())!.y);
    await page.locator("main").getByRole("link", { name: "Image credits & media rights", exact: true }).scrollIntoViewIfNeeded();
    await expect(page.locator("main").getByRole("link", { name: "Image credits & media rights", exact: true })).toBeInViewport();
  });
}
for (const scale of [1.3, 2]) for (const width of [320, 1280]) {
  test(`text ${scale * 100}% wraps without clipping at ${width}px`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    for (const route of [library, detail]) {
      await page.goto(route);
      await page.evaluate((scale) => {
        const nodes = [...document.querySelectorAll<HTMLElement>("body *")].filter((node) => node.textContent?.trim() && [...node.childNodes].some((child) => child.nodeType === Node.TEXT_NODE && child.textContent?.trim()));
        const sizes = nodes.map((node) => ({ node, size: parseFloat(getComputedStyle(node).fontSize), line: parseFloat(getComputedStyle(node).lineHeight) }));
        for (const { node, size, line } of sizes) { node.style.fontSize = `${size * scale}px`; if (Number.isFinite(line)) node.style.lineHeight = `${line * scale}px`; }
      }, scale);
      await unclipped(page);
      if (width < 1024) await page.getByRole("button", { name: "Open workspace menu" }).click();
      await unclipped(page);
    }
  });
}
