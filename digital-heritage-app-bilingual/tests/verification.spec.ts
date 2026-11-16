import { expect, test, type Page } from "./fixtures";
import { adminHeritageRecords } from "../src/lib/admin-heritage-records";
import { activityExamples } from "../src/lib/activity-audit-preview";
import { createVerificationPreview, filterVerificationRecords, initialVerificationFilters, verificationChecklist, verificationHref, verificationOutcomes, verificationPreviewError, verificationRecords, type VerificationOutcome } from "../src/lib/verification-preview";

const route = "/admin/verification";
const estate = verificationRecords[0];
const detail = verificationHref(estate.id);
const search = (page: Page) => page.getByRole("searchbox", { name: "Search pilot records" });
const outcome = (page: Page, value: VerificationOutcome = verificationOutcomes[0]) => page.getByRole("radio", { name: value, exact: true });
const previewButton = (page: Page) => page.getByRole("button", { name: "Preview Review Outcome", exact: true });
const summary = (page: Page, completed = false) => page.getByRole("region", { name: completed ? "Local preview completed." : "Outcome Preview Summary", exact: true });
async function unclip(page: Page) {
  expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
  const clipped = await page.locator("main h1, main h2, main h3, main p, main dd, main dt, main a, main button, main label, header a, header button").evaluateAll((nodes) => nodes.filter((node) => !node.classList.contains("sr-only") && node.getClientRects().length && node.scrollWidth - node.clientWidth > 1).map((node) => node.textContent));
  expect(clipped).toEqual([]);
}
async function enlarge(page: Page, factor: number) {
  await page.evaluate((factor) => {
    const nodes = [...document.querySelectorAll<HTMLElement>("[data-admin-verification-screen] *, body > footer *")].filter((node) => !node.dataset.qaTextScaled && (["INPUT", "TEXTAREA"].includes(node.tagName) || [...node.childNodes].some((child) => child.nodeType === Node.TEXT_NODE && child.textContent?.trim())));
    const values = nodes.map((node) => ({ node, font: parseFloat(getComputedStyle(node).fontSize), line: parseFloat(getComputedStyle(node).lineHeight) }));
    for (const { node, font, line } of values) { node.dataset.qaTextScaled = "true"; node.style.fontSize = `${font * factor}px`; if (Number.isFinite(line)) node.style.lineHeight = `${line * factor}px`; }
  }, factor);
}
test.beforeEach(async ({ page }) => { await page.setViewportSize({ width: 390, height: 844 }); });

test("verification catalogue and filtering reuse seven unchanged prototype records", () => {
  const before = JSON.stringify([adminHeritageRecords, activityExamples]);
  expect(verificationRecords).toHaveLength(7);
  expect(new Set(verificationRecords.map((record) => record.id))).toEqual(new Set(adminHeritageRecords.map((record) => record.id)));
  expect(verificationRecords.slice(0, 3).map((record) => record.id)).toEqual(["prithimpasha-zamindar-bari", "gopal-mishty-ghor-sylhet", "sylheti-dhamail"]);
  expect(filterVerificationRecords({ ...initialVerificationFilters, search: "  PRITHIMPASHA  " })).toHaveLength(1);
  expect(filterVerificationRecords({ ...initialVerificationFilters, search: "পৃথিমপাশা" })).toHaveLength(1);
  expect(filterVerificationRecords({ ...initialVerificationFilters, pillar: "Places", status: "Under Review" })).toHaveLength(0);
  expect(filterVerificationRecords({ ...initialVerificationFilters, pillar: "Food", status: "Under Review" })).toHaveLength(1);
  expect(filterVerificationRecords({ ...initialVerificationFilters, status: "Source Review Pending" }).map((record) => record.id)).toEqual(["sylheti-dhamail"]);
  expect(JSON.stringify([adminHeritageRecords, activityExamples])).toBe(before);
  expect(verificationHref("../bad?x=1")).toBe("/admin/verification/..%2Fbad%3Fx%3D1");
});
test("outcome snapshots are separate from content status and make no new validation policy", () => {
  expect(verificationPreviewError(null)).toContain("Choose a proposed");
  for (const value of verificationOutcomes) expect(verificationPreviewError(value)).toBe("");
  const checks = [true, false, false, true];
  const snapshot = createVerificationPreview(estate.id, verificationOutcomes[0], checks, "  Example review  ");
  checks[0] = false;
  expect(snapshot).toEqual({ recordId: estate.id, outcome: "Recommend verification", checks: [true, false, false, true], notes: "Example review", purpose: "LOCAL_VERIFICATION_PREVIEW_ONLY" });
  expect(snapshot).not.toHaveProperty("status");
});
test("mobile hierarchy uses pilot photos/statuses and omits invented codes, counts and affiliation", async ({ page }) => {
  await page.goto(route);
  await expect(page).toHaveTitle("Verification Manager | Digital Heritage Ecosystem");
  await expect(page.locator("main h1, main h2")).toHaveText(["Verification Manager", "Verification service not connected", "Pilot Records"]);
  await expect(page.locator("main [lang=bn]").first()).toHaveText("যাচাই ব্যবস্থাপনা");
  await expect(page.getByText("Browse local pilot records. No live verification queue or saved decisions are available.")).toBeVisible();
  await expect(page.getByText("Content status is not the same as official verification.")).toBeVisible();
  await expect(page.getByRole("status", { name: "Pilot record results" })).toHaveText("7 of 7 local pilot records");
  await expect(page.locator("[data-verification-record]")).toHaveCount(7);
  await page.locator("main img").evaluateAll((images) => images.forEach((image) => (image as HTMLImageElement).loading = "eager"));
  for (const record of verificationRecords) {
    const card = page.getByRole("article", { name: record.fields.title, exact: true });
    await expect(card.getByText(record.status, { exact: true })).toBeVisible();
    const image = card.getByRole("img", { name: record.image.alt, exact: true });
    await expect(image).toHaveAttribute("src", record.image.src);
    await expect.poll(() => image.evaluate((node: HTMLImageElement) => node.complete && node.naturalWidth > 0 && new URL(node.currentSrc).origin === location.origin)).toBe(true);
    await expect(image).toHaveCSS("object-fit", record.imageFit);
  }
  expect(await page.locator("main").innerText()).not.toMatch(/ACCESSION|Pilot Node|Est\. 1948|vetted baseline|custodial gazette|institutional photograph|Deployment|Government of Bangladesh|Ministry|Prototype Mode Switcher/);
  await expect(page.locator('main [class*="function"]')).toHaveCount(0);
  await expect(page.getByRole("navigation", { name: "Mobile primary" })).toHaveCount(0);
});
for (const width of [390, 1280]) test(`dashboard and ${width}px shared navigation open verification with one active destination`, async ({ page }) => {
  await page.setViewportSize({ width, height: 900 }); await page.goto("/admin");
  const tool = page.getByRole("region", { name: "Workspace Tools" }).getByRole("link", { name: /^Verification Manager/ });
  await expect(tool).toHaveAttribute("href", route); await tool.focus(); await expect(tool).toHaveCSS("outline-style", "solid"); await tool.press("Enter");
  await expect(page).toHaveURL(route);
  if (width < 1024) { const toggle = page.getByRole("button", { name: "Open workspace menu" }); await toggle.focus(); await toggle.press("Enter"); }
  const menu = page.getByRole("navigation", { name: width < 1024 ? "Mobile workspace" : "Administrative workspace" });
  await expect(menu.locator("a")).toHaveCount(8);
  await expect(menu.getByRole("link", { name: "Verification Manager", exact: true })).toHaveAttribute("aria-current", "page");
  await expect(menu.locator('[aria-current="page"]')).toHaveCount(1);
  if (width < 1024) { await menu.getByRole("link", { name: "Verification Manager", exact: true }).press("Escape"); await expect(page.getByRole("button", { name: "Open workspace menu" })).toBeFocused(); }
});
test("search, pillar/status filters and clear operate on local records only", async ({ page }) => {
  await page.goto(route); await search(page).fill("gopal");
  await expect(page.locator("[data-verification-record]")).toHaveCount(1);
  await page.getByRole("button", { name: "Source Reviewed", exact: true }).click();
  await expect(page.getByRole("heading", { name: "No matching pilot records" })).toBeVisible();
  await expect(page.getByRole("status", { name: "Pilot record results" })).toHaveText("0 of 7 local pilot records");
  await expect(page.getByRole("heading", { name: "Verification service not connected" })).toBeVisible();
  await page.getByRole("button", { name: "Clear Filters", exact: true }).click();
  await expect(search(page)).toHaveValue(""); await expect(page.locator("[data-verification-record]")).toHaveCount(7);
  await page.getByRole("button", { name: "Culture", exact: true }).click();
  await expect(page.locator("[data-verification-record]")).toHaveCount(2);
  await page.getByRole("button", { name: "Source Review Pending", exact: true }).click();
  await expect(page.locator("[data-verification-record]")).toHaveCount(1);
  await expect(page.getByRole("heading", { name: "Sylheti Dhamail Folk Dance", exact: true })).toBeVisible();
  await page.reload(); await expect(page.locator("[data-verification-record]")).toHaveCount(7);
});
for (const record of verificationRecords) test(`preview ${record.id} has its own image, description and unchanged status`, async ({ page }) => {
  await page.goto(route); await search(page).fill(record.fields.title);
  const action = page.getByRole("link", { name: `Open Verification Preview: ${record.fields.title}`, exact: true });
  await expect(action).toHaveAttribute("href", verificationHref(record.id)); await action.click();
  await expect(page).toHaveURL(verificationHref(record.id));
  await expect(page).toHaveTitle("Verification Detail Preview | Digital Heritage Ecosystem");
  await expect(page.getByRole("heading", { name: record.fields.title, exact: true })).toBeVisible();
  await expect(page.getByRole("region", { name: "Supporting Information" }).getByText(record.fields.description, { exact: true })).toBeVisible();
  await expect(page.getByText(record.status, { exact: true })).toBeVisible();
  const image = page.getByRole("img", { name: record.image.alt, exact: true });
  await expect(image).toHaveAttribute("src", record.image.src); await expect(image).toHaveCSS("object-fit", record.imageFit);
  await expect.poll(() => image.evaluate((node: HTMLImageElement) => node.complete && node.naturalWidth > 0)).toBe(true);
  await expect(page.getByText("This preview does not officially verify or publish a record.")).toBeVisible();
  for (const text of verificationChecklist) await expect(page.getByRole("checkbox", { name: text })).not.toBeChecked();
  for (const value of verificationOutcomes) await expect(outcome(page, value)).not.toBeChecked();
  await expect(page.getByRole("textbox", { name: "Review Notes", exact: true })).toHaveValue("");
  await expect(page.getByRole("heading", { name: "Outcome Preview Summary" })).toHaveCount(0);
  await expect(page.getByRole("heading", { name: "Local preview completed." })).toHaveCount(0);
  await expect(page.locator("main form, main time")).toHaveCount(0);
  expect(await page.locator("main").innerText()).not.toMatch(/gazette|Specimen Ref|ACCESSION|institutional photograph|official certificate/i);
});
test("missing outcome is associated with the group and focuses its first radio, without forcing notes/checks", async ({ page }) => {
  await page.goto(detail); await previewButton(page).click();
  await expect(page.locator("main").getByRole("alert")).toHaveText("Choose a proposed review outcome for this preview.");
  await expect(outcome(page)).toBeFocused();
  await expect(page.getByRole("group", { name: "Proposed review outcome", exact: true })).toHaveAttribute("aria-describedby", /verification-outcome-error/);
  await outcome(page).check(); await expect(page.locator("main").getByRole("alert")).toHaveCount(0);
  await previewButton(page).click();
  await expect(summary(page)).toBeVisible(); await expect(summary(page).getByText("No notes entered.", { exact: true })).toBeVisible();
  await expect(summary(page).getByText("0 of 4 selected in this preview", { exact: true })).toBeVisible();
});
for (const value of verificationOutcomes) test(`${value} uses actual selections and notes, confirms only a local result`, async ({ page }) => {
  await page.goto(detail); await outcome(page, value).check();
  await page.getByRole("checkbox", { name: verificationChecklist[0] }).check();
  await page.getByRole("checkbox", { name: verificationChecklist[3] }).check();
  await page.getByRole("textbox", { name: "Review Notes", exact: true }).fill(`  Local ${value} note  `);
  await previewButton(page).click();
  await expect(page.getByRole("heading", { name: "Outcome Preview Summary" })).toBeFocused();
  await expect(summary(page).getByText(value, { exact: true })).toBeVisible();
  await expect(summary(page).getByText(`Local ${value} note`, { exact: true })).toBeVisible();
  await expect(summary(page).getByText("2 of 4 selected in this preview", { exact: true })).toBeVisible();
  await expect(summary(page).getByRole("list", { name: "Preview checklist selections" }).getByText(`Selected: ${verificationChecklist[0]}`, { exact: true })).toBeVisible();
  await expect(page.getByRole("textbox", { name: "Review Notes" })).toHaveCount(0);
  await page.getByRole("button", { name: "Confirm Local Preview", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Local preview completed." })).toBeFocused();
  await expect(summary(page, true).getByText("Nothing was saved, published or sent to a server. The record’s status is unchanged.")).toBeVisible();
  await expect(summary(page, true).getByText(estate.status, { exact: true })).toBeVisible();
  await expect(page.getByRole("button", { name: "Confirm Local Preview", exact: true })).toHaveCount(0);
  await page.getByRole("link", { name: "Return to Verification Manager", exact: true }).click();
  await expect(page).toHaveURL(route);
});
test("Edit Preview preserves values, removes stale completion and safely renders literal notes", async ({ page }) => {
  const note = `<img src=x onerror=alert(1)> ${"long-word".repeat(35)}\nsecond line`;
  await page.goto(detail); await outcome(page, "Unable to verify").check();
  await page.getByRole("checkbox", { name: verificationChecklist[1] }).check();
  await page.getByRole("textbox", { name: "Review Notes" }).fill(note); await previewButton(page).click();
  await expect(summary(page).getByText(note, { exact: true })).toBeVisible(); await unclip(page);
  await page.getByRole("button", { name: "Edit Preview", exact: true }).click();
  await expect(page.getByRole("textbox", { name: "Review Notes" })).toBeFocused();
  await expect(page.getByRole("textbox", { name: "Review Notes" })).toHaveValue(note);
  await expect(outcome(page, "Unable to verify")).toBeChecked();
  await expect(page.getByRole("checkbox", { name: verificationChecklist[1] })).toBeChecked();
  await outcome(page, "Request more information").check(); await previewButton(page).click();
  await page.getByRole("button", { name: "Confirm Local Preview", exact: true }).click();
  await page.getByRole("button", { name: "Edit Preview", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Local preview completed." })).toHaveCount(0);
  await expect(page.locator('main img[src="x"]')).toHaveCount(0);
});
test("record/edit actions open real matching destinations and unbuilt dossiers give feedback", async ({ page }) => {
  await page.goto(detail); await page.getByRole("link", { name: "Open Heritage Record", exact: true }).click();
  await expect(page).toHaveURL(estate.href!);
  await page.goto(detail); await page.getByRole("link", { name: "Open Record Edit Preview", exact: true }).click();
  await expect(page.getByRole("textbox", { name: "English Title", exact: true })).toHaveValue(estate.fields.title);
  const candidate = verificationRecords.find((record) => !record.href)!;
  await page.goto(verificationHref(candidate.id)); await page.getByRole("button", { name: "Open Heritage Record", exact: true }).click();
  await expect(page.getByRole("status", { name: "Record destination feedback" })).toContainText("will be available in a later build step");
  await expect(page).toHaveURL(verificationHref(candidate.id));
});
test("unknown record has branded return navigation and no review fields", async ({ page }) => {
  await page.goto(`${route}/unknown`); await expect(page.getByRole("heading", { name: "Pilot record not available" })).toBeVisible();
  await expect(page.locator("main input, main textarea")).toHaveCount(0);
  await page.getByRole("link", { name: "Back to Verification Manager", exact: true }).click(); await expect(page).toHaveURL(route);
});
test("reviewing never reads citizen drafts, writes storage, transmits actions or creates audit history", async ({ page }) => {
  await page.addInitScript(() => { localStorage.setItem("digital-heritage-contribution-draft-v1", "{corrupt untouched"); localStorage.setItem("digital-heritage-saved-heritage-v1", "bookmarks untouched"); sessionStorage.setItem("verification-sentinel", "untouched"); });
  const writes: string[] = []; page.on("request", (request) => { if (request.method() !== "GET") writes.push(request.url()); });
  await page.goto(detail); const before = await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }));
  await outcome(page).check(); await page.getByRole("textbox", { name: "Review Notes" }).fill("Private local sentinel");
  await previewButton(page).click(); await page.getByRole("button", { name: "Confirm Local Preview" }).click();
  expect(await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }))).toEqual(before);
  await page.goto("/admin/activity-audit"); await expect(page.locator("[data-activity-example]")).toHaveCount(3);
  await expect(page.getByText("Private local sentinel")).toHaveCount(0); expect(writes).toEqual([]);
  await page.goto(estate.href!); await expect(page.getByText("Source Reviewed", { exact: true })).toBeVisible();
});
test("blocked storage does not break filtering or review; reload/leaving clears all preview state", async ({ page }) => {
  const errors: string[] = []; page.on("pageerror", (error) => errors.push(error.message));
  await page.addInitScript(() => { Object.defineProperty(window, "localStorage", { get() { throw new Error("No draft reads"); } }); Object.defineProperty(window, "sessionStorage", { get() { throw new Error("No storage reads"); } }); });
  await page.goto(route); await search(page).fill("gopal"); await page.getByRole("link", { name: "Open Verification Preview: Gopal Mishty Ghor", exact: true }).click();
  await outcome(page).check(); await page.getByRole("textbox", { name: "Review Notes" }).fill("Temporary note");
  await previewButton(page).click(); await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await page.reload();
  await expect(page.getByRole("textbox", { name: "Review Notes" })).toHaveValue(""); await expect(outcome(page)).not.toBeChecked();
  await page.getByRole("link", { name: "Back to Verification Manager", exact: true }).click(); await expect(search(page)).toHaveValue("");
  await page.getByRole("link", { name: `Open Verification Preview: ${estate.fields.title}`, exact: true }).click();
  await expect(page.getByRole("textbox", { name: "Review Notes" })).toHaveValue(""); expect(errors).toEqual([]);
});
test("shows bilingual JavaScript guidance before this page can be opened", async ({ browser, baseURL }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto(baseURL + "/admin/verification");
  await expect(page.locator('[data-language-selector]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'English', exact: true })).toBeDisabled();
  await expect(page.getByText('Enable JavaScript to select a language.', { exact: false })).toBeVisible();
  await expect(page.locator('form, input, textarea, select')).toHaveCount(0);
  await context.close();
});
for (const width of [320, 390, 540, 820, 1280]) test(`${width}px mobile-derived list, detail, preview and result are unclipped with safe actions`, async ({ page }) => {
  await page.setViewportSize({ width, height: 900 }); await page.goto(route); await unclip(page);
  expect((await page.locator("main").boundingBox())!.width).toBeLessThanOrEqual(620);
  for (const control of await page.locator("main button, main a, main input[type=search]").all()) expect((await control.boundingBox())!.height).toBeGreaterThanOrEqual(48);
  await page.goto(detail); await unclip(page);
  for (const label of await page.locator("main fieldset label").all()) expect((await label.boundingBox())!.height).toBeGreaterThanOrEqual(48);
  await outcome(page).check(); await previewButton(page).click(); await unclip(page);
  await expect(page.getByRole("heading", { name: "Outcome Preview Summary" })).toBeInViewport();
  await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await unclip(page);
  await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
  await expect(page.getByRole("link", { name: "Image credits & media rights", exact: true })).toBeInViewport();
});
for (const width of [320, 1280]) for (const factor of [1.3, 2]) test(`${factor * 100}% text at ${width}px fits filters, controls, preview and shared menu`, async ({ page }) => {
  await page.setViewportSize({ width, height: 900 }); await page.goto(route); await enlarge(page, factor); await unclip(page);
  if (width < 1024) { await page.getByRole("button", { name: "Open workspace menu" }).click(); await unclip(page); await page.getByRole("link", { name: "Verification Manager", exact: true }).press("Escape"); }
  await page.goto(detail); await enlarge(page, factor); await unclip(page);
  await outcome(page, "Request more information").check(); await page.getByRole("textbox", { name: "Review Notes" }).fill("Local review note");
  await previewButton(page).click(); await enlarge(page, factor); await unclip(page);
  await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await enlarge(page, factor); await unclip(page);
});
test("keyboard-sized viewport keeps notes, outcomes and preview action reachable; skip link focuses main", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 473 }); await page.goto(detail); await page.evaluate(() => document.fonts.ready);
  await page.getByRole("link", { name: "Skip to verification content" }).focus(); await page.keyboard.press("Enter"); await expect(page.locator("main")).toBeFocused();
  const notes = page.getByRole("textbox", { name: "Review Notes" }); await notes.fill("Keyboard review");
  await notes.evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
  const [field, header, dock] = await Promise.all([notes.boundingBox(), page.locator("header").boundingBox(), page.locator("[data-verification-actions]").boundingBox()]);
  expect(field!.y).toBeGreaterThanOrEqual(header!.height); expect(field!.y + field!.height).toBeLessThanOrEqual(dock!.y);
  await outcome(page).focus(); await page.keyboard.press("Space"); await expect(outcome(page)).toBeChecked();
  await previewButton(page).focus(); await expect(previewButton(page)).toHaveCSS("outline-style", "solid"); await previewButton(page).press("Enter");
  await expect(page.getByRole("heading", { name: "Outcome Preview Summary" })).toBeFocused();
});
