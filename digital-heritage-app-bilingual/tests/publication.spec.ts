import { expect, test, type Page } from "./fixtures";
import { adminHeritageRecords } from "../src/lib/admin-heritage-records";
import { activityExamples } from "../src/lib/activity-audit-preview";
import { createPublicationPreview, filterPublicationRecords, initialPublicationFilters, publicationHref, publicationPreviewError, publicationRecords, publicationVisibilityOptions, type PublicationVisibility } from "../src/lib/publication-preview";

const route = "/admin/status";
const estate = publicationRecords[0];
const detail = publicationHref(estate.id);
const search = (page: Page) => page.getByRole("searchbox", { name: "Search pilot records" });
const choice = (page: Page, value: PublicationVisibility = "Public") => page.getByRole("radio", { name: value, exact: true });
const previewButton = (page: Page) => page.getByRole("button", { name: "Preview Visibility Change", exact: true });
const notes = (page: Page) => page.getByRole("textbox", { name: "Publication notes (optional)", exact: true });
const summary = (page: Page, completed = false) => page.getByRole("region", { name: completed ? "Local preview completed." : "Visibility Preview Summary", exact: true });
async function unclip(page: Page) {
  expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
  const clipped = await page.locator("main h1, main h2, main h3, main p, main dd, main dt, main a, main button, main label, main legend, header a, header button").evaluateAll((nodes) => nodes.filter((node) => !node.classList.contains("sr-only") && node.getClientRects().length && node.scrollWidth - node.clientWidth > 1).map((node) => node.textContent));
  expect(clipped).toEqual([]);
}
async function enlarge(page: Page, factor: number) {
  await page.evaluate((factor) => {
    const nodes = [...document.querySelectorAll<HTMLElement>("[data-admin-publication-screen] *, body > footer *")].filter((node) => !node.dataset.qaTextScaled && (["INPUT", "TEXTAREA"].includes(node.tagName) || [...node.childNodes].some((child) => child.nodeType === Node.TEXT_NODE && child.textContent?.trim())));
    const values = nodes.map((node) => ({ node, font: parseFloat(getComputedStyle(node).fontSize), line: parseFloat(getComputedStyle(node).lineHeight) }));
    for (const { node, font, line } of values) { node.dataset.qaTextScaled = "true"; node.style.fontSize = `${font * factor}px`; if (Number.isFinite(line)) node.style.lineHeight = `${line * factor}px`; }
  }, factor);
}
test.beforeEach(async ({ page }) => { await page.setViewportSize({ width: 390, height: 844 }); });

test("publication catalogue/filtering reuse seven unchanged records, not a new status store", () => {
  const before = JSON.stringify([adminHeritageRecords, activityExamples]);
  expect(publicationRecords).toHaveLength(7);
  expect(new Set(publicationRecords.map((record) => record.id))).toEqual(new Set(adminHeritageRecords.map((record) => record.id)));
  expect(publicationRecords.slice(0, 3).map((record) => record.id)).toEqual(["prithimpasha-zamindar-bari", "gopal-mishty-ghor-sylhet", "sylheti-dhamail"]);
  expect(filterPublicationRecords({ ...initialPublicationFilters, search: "  PRITHIMPASHA  " })).toHaveLength(1);
  expect(filterPublicationRecords({ ...initialPublicationFilters, search: "পৃথিমপাশা" })).toHaveLength(1);
  expect(filterPublicationRecords({ ...initialPublicationFilters, pillar: "Places", status: "Under Review" })).toHaveLength(0);
  expect(filterPublicationRecords({ ...initialPublicationFilters, pillar: "Food", status: "Under Review" })).toHaveLength(1);
  expect(filterPublicationRecords({ ...initialPublicationFilters, status: "Source Review Pending" }).map((record) => record.id)).toEqual(["sylheti-dhamail"]);
  expect(JSON.stringify([adminHeritageRecords, activityExamples])).toBe(before);
  expect(publicationHref("../bad?x=1")).toBe("/admin/status/..%2Fbad%3Fx%3D1/publication");
});
test("visibility snapshots are explicitly proposed and never fabricate current publication or verification", () => {
  expect(publicationPreviewError(null)).toContain("Choose a proposed");
  expect(publicationVisibilityOptions.map((option) => option.value)).toEqual(["Public", "Limited", "Restricted", "Not Published"]);
  for (const { value } of publicationVisibilityOptions) {
    expect(publicationPreviewError(value)).toBe("");
    expect(createPublicationPreview(estate.id, value, "  Local note  ")).toEqual({ recordId: estate.id, visibility: value, notes: "Local note", purpose: "LOCAL_PUBLICATION_PREVIEW_ONLY" });
  }
  expect(createPublicationPreview(estate.id, "Public", "")).not.toHaveProperty("currentVisibility");
  expect(createPublicationPreview(estate.id, "Public", "")).not.toHaveProperty("status");
});
test("manager hierarchy uses supplied photographs and statuses, without invented current visibility", async ({ page }) => {
  await page.goto(route); await expect(page).toHaveTitle("Status Manager | Digital Heritage Ecosystem");
  await expect(page.locator("main h1, main h2")).toHaveText(["Status Manager", "Publication workflow not connected", "Pilot Records"]);
  await expect(page.locator("main [lang=bn]").first()).toHaveText("স্থিতি ও প্রকাশনা ব্যবস্থাপনা");
  await expect(page.getByText("Contribution approval, verification and publication are separate decisions. Source Reviewed does not mean officially verified.")).toBeVisible();
  await expect(page.getByRole("status", { name: "Pilot record results" })).toHaveText("7 of 7 local pilot records");
  await page.locator("main img").evaluateAll((images) => images.forEach((image) => (image as HTMLImageElement).loading = "eager"));
  for (const record of publicationRecords) {
    const card = page.getByRole("article", { name: record.fields.title, exact: true });
    await expect(card.getByText(record.status, { exact: true })).toBeVisible();
    await expect(card.getByText("Publication workflow: Not connected", { exact: true })).toBeVisible();
    const image = card.getByRole("img", { name: record.image.alt, exact: true });
    await expect(image).toHaveAttribute("src", record.image.src); await expect(image).toHaveCSS("object-fit", record.imageFit);
    await expect.poll(() => image.evaluate((node: HTMLImageElement) => node.complete && node.naturalWidth > 0 && new URL(node.currentSrc).origin === location.origin)).toBe(true);
  }
  expect(await page.locator("main").innerText()).not.toMatch(/Not Published|ACCESSION|DHE-SYL-092|PRITH-ZAM-01|Deployment|v0\.4\.2|gazette|Government of Bangladesh|Ministry|Prototype Mode Switcher/i);
  await expect(page.getByRole("navigation", { name: "Mobile primary" })).toHaveCount(0);
  await expect(page.locator('main [class*="function"]')).toHaveCount(0);
});
for (const width of [390, 1280]) test(`dashboard and ${width}px shared navigation open Status Manager with one active destination`, async ({ page }) => {
  await page.setViewportSize({ width, height: 900 }); await page.goto("/admin");
  const tool = page.getByRole("region", { name: "Workspace Tools" }).getByRole("link", { name: /^Status Manager/ });
  await expect(tool).toHaveAttribute("href", route); await tool.focus(); await expect(tool).toHaveCSS("outline-style", "solid"); await tool.press("Enter"); await expect(page).toHaveURL(route);
  if (width < 1024) { const toggle = page.getByRole("button", { name: "Open workspace menu" }); await toggle.focus(); await toggle.press("Enter"); }
  const menu = page.getByRole("navigation", { name: width < 1024 ? "Mobile workspace" : "Administrative workspace" });
  await expect(menu.locator("a")).toHaveCount(8);
  await expect(menu.getByRole("link", { name: "Status Manager", exact: true })).toHaveAttribute("aria-current", "page");
  await expect(menu.locator('[aria-current="page"]')).toHaveCount(1);
  if (width < 1024) { await menu.getByRole("link", { name: "Status Manager", exact: true }).press("Escape"); await expect(page.getByRole("button", { name: "Open workspace menu" })).toBeFocused(); }
});
test("search and pillar/status filters clear and reset without configuring a publication queue", async ({ page }) => {
  await page.goto(route); await search(page).fill("gopal"); await expect(page.locator("[data-publication-record]")).toHaveCount(1);
  await page.getByRole("button", { name: "Source Reviewed", exact: true }).click();
  await expect(page.getByRole("heading", { name: "No matching pilot records" })).toBeVisible();
  await expect(page.getByRole("status", { name: "Pilot record results" })).toHaveText("0 of 7 local pilot records");
  await page.getByRole("button", { name: "Clear Filters", exact: true }).click(); await expect(search(page)).toHaveValue("");
  await page.getByRole("button", { name: "Culture", exact: true }).click(); await expect(page.locator("[data-publication-record]")).toHaveCount(2);
  await page.getByRole("button", { name: "Source Review Pending", exact: true }).click(); await expect(page.locator("[data-publication-record]")).toHaveCount(1);
  await expect(page.getByRole("heading", { name: "Sylheti Dhamail Folk Dance", exact: true })).toBeVisible();
  await page.getByRole("button", { name: "Clear Filters", exact: true }).click(); await search(page).fill("পৃথিমপাশা"); await expect(page.locator("[data-publication-record]")).toHaveCount(1);
  await page.reload(); await expect(page.locator("[data-publication-record]")).toHaveCount(7);
});
for (const record of publicationRecords) test(`publication preview ${record.id} opens its own record and has no default choice or result`, async ({ page }) => {
  await page.goto(route); await search(page).fill(record.fields.title);
  const action = page.getByRole("link", { name: `Open Publication Preview: ${record.fields.title}`, exact: true });
  await expect(action).toHaveAttribute("href", publicationHref(record.id)); await action.click(); await expect(page).toHaveURL(publicationHref(record.id));
  await expect(page).toHaveTitle("Publication Preview | Digital Heritage Ecosystem");
  await expect(page.getByRole("heading", { name: record.fields.title, exact: true })).toBeVisible();
  await expect(page.getByRole("region", { name: "Current record status" }).getByText(record.status, { exact: true })).toBeVisible();
  await expect(page.getByText("Local preview only — no visibility changes will be saved or published.")).toBeVisible();
  await expect(page.getByText("Prototype-only media must be licensed or replaced before public production release.")).toBeVisible();
  const image = page.getByRole("img", { name: record.image.alt, exact: true });
  await expect(image).toHaveAttribute("src", record.image.src); await expect(image).toHaveCSS("object-fit", record.imageFit);
  await expect.poll(() => image.evaluate((node: HTMLImageElement) => node.complete && node.naturalWidth > 0)).toBe(true);
  for (const { value } of publicationVisibilityOptions) await expect(choice(page, value)).not.toBeChecked();
  await expect(notes(page)).toHaveValue(""); await expect(summary(page)).toHaveCount(0); await expect(summary(page, true)).toHaveCount(0);
  await expect(page.locator("main form, main time")).toHaveCount(0);
  expect(await page.locator("main").innerText()).not.toMatch(/gazette|ACCESSION|DHE-SYL-092|PRITH-ZAM-01|Deployment|v0\.4\.2|Confirm Simulation/i);
});
test("missing visibility gives a described error and keyboard focus; notes are genuinely optional", async ({ page }) => {
  await page.goto(detail); await previewButton(page).click();
  await expect(page.locator("main").getByRole("alert")).toHaveText("Choose a proposed publication visibility for this preview."); await expect(choice(page)).toBeFocused();
  await expect(page.getByRole("group", { name: "Proposed publication visibility", exact: true })).toHaveAttribute("aria-describedby", /publication-visibility-error/);
  await choice(page).check(); await expect(page.locator("main").getByRole("alert")).toHaveCount(0); await previewButton(page).click();
  await expect(summary(page).getByText("No notes entered.", { exact: true })).toBeVisible();
});
for (const { value } of publicationVisibilityOptions) test(`${value} previews actual input, confirms locally and leaves publication/status unchanged`, async ({ page }) => {
  await page.goto(detail); await choice(page, value).check(); await notes(page).fill(`  Local ${value} note  `); await previewButton(page).click();
  await expect(page.getByRole("heading", { name: "Visibility Preview Summary" })).toBeFocused();
  await expect(summary(page).getByText(value, { exact: true })).toBeVisible(); await expect(summary(page).getByText(`Local ${value} note`, { exact: true })).toBeVisible();
  await expect(summary(page).getByText(estate.status, { exact: true })).toBeVisible(); await expect(summary(page).getByText("Not connected", { exact: true })).toBeVisible();
  await expect(notes(page)).toHaveCount(0); await expect(page.getByRole("heading", { name: "Local preview completed." })).toHaveCount(0);
  await page.getByRole("button", { name: "Confirm Local Preview", exact: true }).click(); await expect(page.getByRole("heading", { name: "Local preview completed." })).toBeFocused();
  await expect(summary(page, true).getByText("No publication settings, record status or access permissions were changed.")).toBeVisible();
  await expect(summary(page, true).getByText("Nothing was saved, published or sent to a server. Existing records and public pages remain unchanged.")).toBeVisible();
  await expect(page.getByRole("button", { name: "Confirm Local Preview", exact: true })).toHaveCount(0);
  await page.getByRole("link", { name: "Return to Status Manager", exact: true }).click(); await expect(page).toHaveURL(route);
  await expect(page.getByRole("article", { name: estate.fields.title, exact: true }).getByText(estate.status, { exact: true })).toBeVisible();
});
test("Edit Preview preserves values and literal untrusted notes, replacing rather than retaining stale completion", async ({ page }) => {
  const note = `<img src=x onerror=alert(1)> ${"long-word".repeat(35)}\nবাংলা notes`;
  await page.goto(detail); await choice(page, "Restricted").check(); await notes(page).fill(note); await previewButton(page).click();
  await expect(summary(page).getByText(note, { exact: true })).toBeVisible(); await unclip(page);
  await page.getByRole("button", { name: "Edit Preview", exact: true }).click(); await expect(notes(page)).toBeFocused(); await expect(notes(page)).toHaveValue(note); await expect(choice(page, "Restricted")).toBeChecked();
  await choice(page, "Limited").check(); await previewButton(page).click(); await expect(summary(page).getByText("Limited", { exact: true })).toBeVisible();
  await expect(summary(page).getByText("Restricted", { exact: true })).toHaveCount(0);
  await page.getByRole("button", { name: "Confirm Local Preview", exact: true }).click(); await page.getByRole("button", { name: "Edit Preview", exact: true }).click();
  await expect(summary(page, true)).toHaveCount(0); await expect(page.locator('main img[src="x"]')).toHaveCount(0);
});
test("unknown record has branded native return and cannot propose publication", async ({ page }) => {
  await page.goto(`${route}/unknown/publication`); await expect(page.getByRole("heading", { name: "Pilot record not available" })).toBeVisible();
  await expect(page.locator("main input, main textarea")).toHaveCount(0);
  await page.getByRole("link", { name: "Back to Status Manager", exact: true }).click(); await expect(page).toHaveURL(route);
});
test("confirmation writes no storage, transmits no changes, and creates no audit or verification result", async ({ page }) => {
  await page.addInitScript(() => { localStorage.setItem("digital-heritage-contribution-draft-v1", "{corrupt untouched"); localStorage.setItem("digital-heritage-saved-heritage-v1", "bookmarks untouched"); sessionStorage.setItem("publication-sentinel", "untouched"); });
  const writes: string[] = []; page.on("request", (request) => { if (request.method() !== "GET") writes.push(request.url()); });
  await page.goto(detail); const before = await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }));
  await choice(page).check(); await notes(page).fill("Private local publication sentinel"); await previewButton(page).click(); await page.getByRole("button", { name: "Confirm Local Preview" }).click();
  expect(await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }))).toEqual(before);
  await page.goto("/admin/activity-audit"); await expect(page.locator("[data-activity-example]")).toHaveCount(3); await expect(page.getByText("Private local publication sentinel")).toHaveCount(0);
  await page.goto(estate.href!); await expect(page.getByText("Source Reviewed", { exact: true })).toBeVisible();
  await page.goto(`/admin/verification/${estate.id}`); await expect(page.getByRole("radio", { name: "Recommend verification", exact: true })).not.toBeChecked(); expect(writes).toEqual([]);
});
test("blocked storage is safe; reload and client navigation discard proposals and private notes", async ({ page }) => {
  const errors: string[] = []; page.on("pageerror", (error) => errors.push(error.message));
  await page.addInitScript(() => { Object.defineProperty(window, "localStorage", { get() { throw new Error("No draft reads"); } }); Object.defineProperty(window, "sessionStorage", { get() { throw new Error("No storage reads"); } }); });
  await page.goto(detail); await choice(page, "Restricted").check(); await notes(page).fill("Temporary note"); await previewButton(page).click(); await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await page.reload();
  await expect(notes(page)).toHaveValue(""); await expect(choice(page, "Restricted")).not.toBeChecked();
  await choice(page).check(); await notes(page).fill("Estate only"); await page.getByRole("link", { name: "Back to Status Manager", exact: true }).click();
  await search(page).fill("gopal"); await page.getByRole("link", { name: "Open Publication Preview: Gopal Mishty Ghor", exact: true }).click(); await expect(notes(page)).toHaveValue(""); await expect(choice(page)).not.toBeChecked();
  expect(errors).toEqual([]);
});
test("shows bilingual JavaScript guidance before this page can be opened", async ({ browser, baseURL }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto(baseURL + "/admin/status");
  await expect(page.locator('[data-language-selector]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'English', exact: true })).toBeDisabled();
  await expect(page.getByText('Enable JavaScript to select a language.', { exact: false })).toBeVisible();
  await expect(page.locator('form, input, textarea, select')).toHaveCount(0);
  await context.close();
});
for (const width of [320, 390, 540, 820, 1280]) test(`${width}px list, detail, summary and result fit with reachable actions`, async ({ page }) => {
  await page.setViewportSize({ width, height: 900 }); await page.goto(route); await unclip(page);
  expect((await page.locator("main").boundingBox())!.width).toBeLessThanOrEqual(620);
  for (const control of await page.locator("main button, main a, main input[type=search]").all()) expect((await control.boundingBox())!.height).toBeGreaterThanOrEqual(48);
  await page.goto(detail); await unclip(page); for (const label of await page.locator("main fieldset label").all()) expect((await label.boundingBox())!.height).toBeGreaterThanOrEqual(48);
  await choice(page).check(); await previewButton(page).click(); await unclip(page); await expect(page.getByRole("heading", { name: "Visibility Preview Summary" })).toBeInViewport();
  await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await unclip(page);
  await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" })); await expect(page.getByRole("link", { name: "Image credits & media rights", exact: true })).toBeInViewport();
});
for (const width of [320, 1280]) for (const factor of [1.3, 2]) test(`${factor * 100}% text at ${width}px keeps filters, radio cards, notes and result unclipped`, async ({ page }) => {
  await page.setViewportSize({ width, height: 900 }); await page.goto(route); await enlarge(page, factor); await unclip(page);
  if (width < 1024) { await page.getByRole("button", { name: "Open workspace menu" }).click(); await unclip(page); await page.getByRole("link", { name: "Status Manager", exact: true }).press("Escape"); }
  await page.goto(detail); await enlarge(page, factor); await unclip(page); await choice(page, "Limited").check(); await notes(page).fill("Local visibility note");
  await previewButton(page).click(); await enlarge(page, factor); await unclip(page); await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await enlarge(page, factor); await unclip(page);
});
test("short keyboard viewport and native keyboard controls keep notes/actions below the shared header", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 473 }); await page.goto(detail); await page.evaluate(() => document.fonts.ready);
  await page.getByRole("link", { name: "Skip to publication content" }).focus(); await page.keyboard.press("Enter"); await expect(page.locator("main")).toBeFocused();
  await notes(page).fill("Keyboard preview"); await notes(page).evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
  const [field, header, dock] = await Promise.all([notes(page).boundingBox(), page.locator("header").boundingBox(), page.locator("[data-publication-actions]").boundingBox()]);
  expect(field!.y).toBeGreaterThanOrEqual(header!.height); expect(field!.y + field!.height).toBeLessThanOrEqual(dock!.y);
  await choice(page).focus(); await page.keyboard.press("Space"); await expect(choice(page)).toBeChecked(); await page.keyboard.press("ArrowDown"); await expect(choice(page, "Limited")).toBeChecked();
  await previewButton(page).focus(); await expect(previewButton(page)).toHaveCSS("outline-style", "solid"); await previewButton(page).press("Enter"); await expect(page.getByRole("heading", { name: "Visibility Preview Summary" })).toBeFocused();
});
