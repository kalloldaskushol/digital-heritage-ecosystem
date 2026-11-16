import { expect, test, type Page } from "./fixtures";
import { adminHeritageRecords } from "../src/lib/admin-heritage-records";
import { activityExamples } from "../src/lib/activity-audit-preview";
import { createNewTagPreview, createTagChangePreview, emptyNewTag, filterTagExamples, illustrativeTagRecord, initialTagFilters, newTagErrors, proposedTagChanges, tagExamples, tagHref, tagNameError } from "../src/lib/tag-preview";

const route = "/admin/tags";
const example = tagExamples[0];
const detail = tagHref(example.id);
const name = (page: Page) => page.getByRole("textbox", { name: "Proposed Tag Name", exact: true });
const previewButton = (page: Page) => page.getByRole("button", { name: "Preview Tag Changes", exact: true });
const summary = (page: Page, completed = false) => page.getByRole("region", { name: completed ? "Local preview completed." : "Tag Change Preview", exact: true });
const sheet = (page: Page) => page.getByRole("dialog", { name: "Preview New Tag", exact: true });
async function unclip(page: Page) {
  expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
  const clipped = await page.locator("main h1, main h2, main h3, main p, main dd, main dt, main a, main button, main label, header a, header button").evaluateAll((nodes) => nodes.filter((node) => !node.classList.contains("sr-only") && node.getClientRects().length && node.scrollWidth - node.clientWidth > 1).map((node) => node.textContent));
  expect(clipped).toEqual([]);
}
async function enlarge(page: Page, factor: number) {
  await page.evaluate((factor) => {
    const nodes = [...document.querySelectorAll<HTMLElement>("[data-admin-tags-screen] *, body > footer *")].filter((node) => !node.dataset.qaTextScaled && (["INPUT", "TEXTAREA", "SELECT"].includes(node.tagName) || [...node.childNodes].some((child) => child.nodeType === Node.TEXT_NODE && child.textContent?.trim())));
    const values = nodes.map((node) => ({ node, font: parseFloat(getComputedStyle(node).fontSize), line: parseFloat(getComputedStyle(node).lineHeight) }));
    for (const { node, font, line } of values) { node.dataset.qaTextScaled = "true"; node.style.fontSize = `${font * factor}px`; if (Number.isFinite(line)) node.style.lineHeight = `${line * factor}px`; }
  }, factor);
}
test.beforeEach(async ({ page }) => { await page.setViewportSize({ width: 390, height: 844 }); });

test("tag models are three distinct illustrative examples, not saved taxonomy or record assignments", () => {
  const baseline = JSON.stringify([tagExamples, adminHeritageRecords, activityExamples]);
  expect(tagExamples).toHaveLength(3); expect(tagExamples.map((tag) => tag.purpose)).toEqual(Array(3).fill("ILLUSTRATIVE_TAG_ONLY"));
  expect(tagExamples.map((tag) => illustrativeTagRecord(tag)?.id)).toEqual(["prithimpasha-zamindar-bari", "gopal-mishty-ghor-sylhet", "sylheti-dhamail"]);
  for (const tag of tagExamples) { expect(illustrativeTagRecord(tag)?.pillar).toBe(tag.pillar); expect(illustrativeTagRecord(tag)?.href).toBeTruthy(); expect(tag.fields.banglaName).toBe(""); }
  expect(filterTagExamples({ ...initialTagFilters, search: "  HISTORIC  " })).toHaveLength(1);
  expect(filterTagExamples({ search: "Sweet", pillar: "Places" })).toHaveLength(0);
  expect(filterTagExamples({ ...initialTagFilters, pillar: "Culture" })[0].id).toBe("folk-dance");
  expect(tagHref("../bad?x=1")).toBe("/admin/tags/..%2Fbad%3Fx%3D1");
  expect(JSON.stringify([tagExamples, adminHeritageRecords, activityExamples])).toBe(baseline);
});
test("tag diff/validation preserve actual input without invented minimum lengths, assignments or classifications", () => {
  expect(tagNameError({ ...example.fields, name: "  " })).toBe("Enter a tag name.");
  expect(tagNameError({ name: "X", banglaName: "", description: "" })).toBe("");
  expect(newTagErrors(emptyNewTag)).toEqual({ name: "Enter a tag name.", pillar: "Choose a pillar for this preview." });
  expect(() => createNewTagPreview(emptyNewTag)).toThrow();
  const fields = { ...example.fields, name: "User label", banglaName: "আমার ট্যাগ" };
  const snapshot = createTagChangePreview(example, fields); fields.name = "Changed after snapshot";
  expect(snapshot.kind).toBe("edit"); if (snapshot.kind !== "edit") throw new Error("Unexpected kind");
  expect(snapshot.changes.map((change) => change.field)).toEqual(["name", "banglaName"]);
  expect(snapshot.changes[0].proposed).toBe("User label"); expect(snapshot.pillar).toBe("Places"); expect(snapshot.purpose).toBe("LOCAL_TAG_PREVIEW_ONLY");
  expect(proposedTagChanges(example.fields, { ...example.fields })).toEqual([]);
  const creation = { ...emptyNewTag, name: "X", pillar: "Food" as const };
  expect(newTagErrors(creation)).toEqual({}); const created = createNewTagPreview(creation); creation.name = "Other";
  expect(created.kind).toBe("new"); if (created.kind === "new") expect(created.fields.name).toBe("X");
  expect(created).not.toHaveProperty("recordIds"); expect(created).not.toHaveProperty("status");
});
test("manager reproduces mobile hierarchy without fabricated codes, classifications, sample controls or affiliation", async ({ page }) => {
  await page.goto(route); await expect(page).toHaveTitle("Tags Manager | Digital Heritage Ecosystem");
  await expect(page.locator("main h1, main h2")).toHaveText(["Tags Manager", "Tag management not connected.", "Example Tags"]);
  await expect(page.locator("main [lang=bn]")).toHaveText("ট্যাগ ব্যবস্থাপনা");
  await expect(page.getByText("Tags and record associations shown here are illustrative examples.")).toBeVisible();
  await expect(page.getByRole("status", { name: "Example tag results" })).toHaveText("3 of 3 local tag examples");
  for (const tag of tagExamples) { const card = page.getByRole("article", { name: tag.fields.name, exact: true }); await expect(card.getByText("Illustrative", { exact: true })).toBeVisible(); await expect(card.getByText(tag.fields.description)).toBeVisible(); }
  expect(await page.locator("main").innerText()).not.toMatch(/TAG-SYL|Ministry|Gazetted|ARCH-MB|Sylhet Archive|Deployment|v0\.4\.2|Load Sample Manor|Reset Sandbox|Session Memory Cleared|Prototype Mode Switcher/i);
  await expect(page.getByRole("navigation", { name: "Mobile primary" })).toHaveCount(0); await expect(page.locator("main form")).toHaveCount(0);
});
for (const width of [390, 1280]) test(`${width}px shared navigation and dashboard open Tags Manager with one active destination`, async ({ page }) => {
  await page.setViewportSize({ width, height: 900 }); await page.goto("/admin");
  const tool = page.getByRole("region", { name: "Workspace Tools" }).getByRole("link", { name: /^Tags Manager/ });
  await expect(tool).toHaveAttribute("href", route); await tool.focus(); await expect(tool).toHaveCSS("outline-style", "solid"); await tool.press("Enter"); await expect(page).toHaveURL(route);
  if (width < 1024) await page.getByRole("button", { name: "Open workspace menu" }).click();
  const menu = page.getByRole("navigation", { name: width < 1024 ? "Mobile workspace" : "Administrative workspace" });
  await expect(menu.locator("a")).toHaveCount(8); await expect(menu.locator('[aria-current="page"]')).toHaveCount(1);
  await expect(menu.getByRole("link", { name: "Tags Manager", exact: true })).toHaveAttribute("aria-current", "page");
  if (width < 1024) { await menu.getByRole("link", { name: "Tags Manager", exact: true }).press("Escape"); await expect(page.getByRole("button", { name: "Open workspace menu" })).toBeFocused(); }
});
test("search, pillar filtering, empty state and clear affect examples only", async ({ page }) => {
  await page.goto(route); const search = page.getByRole("searchbox", { name: "Search example tags" });
  await search.fill(" sweet "); await expect(page.locator("[data-tag-example]")).toHaveCount(1);
  await page.getByRole("button", { name: "Places", exact: true }).click(); await expect(page.getByRole("heading", { name: "No matching example tags." })).toBeVisible();
  await expect(page.getByRole("status", { name: "Example tag results" })).toHaveText("0 of 3 local tag examples");
  await page.getByRole("button", { name: "Clear Filters" }).click(); await expect(search).toHaveValue(""); await expect(page.locator("[data-tag-example]")).toHaveCount(3);
  await page.getByRole("button", { name: "Culture", exact: true }).click(); await expect(page.locator("[data-tag-example]")).toHaveCount(1);
  await expect(page.getByRole("button", { name: "Culture", exact: true })).toHaveAttribute("aria-pressed", "true"); await page.reload(); await expect(page.locator("[data-tag-example]")).toHaveCount(3);
});
for (const tag of tagExamples) test(`${tag.id} has its own baseline, record link, current photo and readonly pillar`, async ({ page }) => {
  const record = illustrativeTagRecord(tag)!; await page.goto(route);
  await page.getByRole("link", { name: `Open Tag Preview: ${tag.fields.name}`, exact: true }).click(); await expect(page).toHaveURL(tagHref(tag.id)); await expect(page).toHaveTitle("Tag Detail Preview | Digital Heritage Ecosystem");
  await expect(page.getByText("Illustrative tag — not an assigned record classification.")).toBeVisible();
  await expect(name(page)).toHaveValue(tag.fields.name); await expect(page.getByRole("textbox", { name: "Proposed Bangla Name", exact: true })).toHaveValue("");
  await expect(page.getByRole("textbox", { name: "Proposed Description", exact: true })).toHaveValue(tag.fields.description);
  await expect(page.getByText(`Pillar is fixed to ${tag.pillar}; this preview does not reclassify records.`)).toBeVisible(); await expect(page.getByRole("combobox")).toHaveCount(0);
  await expect(page.getByRole("article", { name: record.fields.title, exact: true })).toBeVisible();
  const image = page.getByRole("img", { name: record.image.alt, exact: true }); await expect(image).toHaveAttribute("src", record.image.src); await expect(image).toHaveCSS("object-fit", record.imageFit);
  await expect.poll(() => image.evaluate((node: HTMLImageElement) => node.complete && node.naturalWidth > 0 && new URL(node.currentSrc).origin === location.origin)).toBe(true);
  await expect(summary(page)).toHaveCount(0); await expect(summary(page, true)).toHaveCount(0); await expect(page.getByRole("status", { name: "Tag change feedback" })).toHaveText("");
  expect(await page.locator("main").innerText()).not.toMatch(/Gazetted|18th c|ARCH-MB|TAG-SYL|Manor Update|Sylhet Archive|Session Memory Cleared/i);
  await page.getByRole("link", { name: "Open Heritage Record", exact: true }).click(); await expect(page).toHaveURL(record.href!);
});
test("unchanged input gives no-change feedback and invalid name focuses the associated error", async ({ page }) => {
  await page.goto(detail); await previewButton(page).click(); await expect(page.getByRole("status", { name: "Tag change feedback" })).toHaveText("No changes to preview."); await expect(summary(page)).toHaveCount(0);
  await name(page).fill("  "); await previewButton(page).click(); await expect(name(page)).toBeFocused(); await expect(name(page)).toHaveAttribute("aria-invalid", "true"); await expect(name(page)).toHaveAttribute("aria-describedby", /tag-edit-name-error/);
  await expect(page.locator("main").getByRole("alert")).toHaveText("Enter a tag name."); await name(page).fill("X"); await expect(page.locator("main").getByRole("alert")).toHaveCount(0); await previewButton(page).click(); await expect(summary(page)).toBeVisible();
});
for (const field of ["name", "banglaName", "description"] as const) test(`diff previews only the changed ${field} and confirms no actual change`, async ({ page }) => {
  const labels = { name: "Proposed Tag Name", banglaName: "Proposed Bangla Name", description: "Proposed Description" };
  const values = { name: "Local estate labels", banglaName: "আমার ট্যাগ", description: "Local example description" };
  await page.goto(detail); await page.getByRole("textbox", { name: labels[field], exact: true }).fill(values[field]); await previewButton(page).click();
  await expect(page.getByRole("heading", { name: "Tag Change Preview", exact: true })).toBeFocused(); await expect(summary(page).getByRole("article")).toHaveCount(1); await expect(summary(page).getByText(values[field], { exact: true })).toBeVisible();
  await expect(name(page)).toHaveCount(0); await page.getByRole("button", { name: "Confirm Local Preview", exact: true }).click(); await expect(page.getByRole("heading", { name: "Local preview completed." })).toBeFocused();
  await expect(summary(page, true).getByText("No tag, record association or heritage classification was changed.")).toBeVisible(); await expect(page.getByRole("button", { name: "Confirm Local Preview" })).toHaveCount(0);
  await page.getByRole("link", { name: "Return to Tags Manager" }).click(); await expect(page.getByRole("heading", { name: "Historic Estates", exact: true })).toBeVisible(); await expect(page.getByText(values[field], { exact: true })).toHaveCount(0);
});
test("Edit Preview retains inputs, escapes literal notes, and Cancel Changes restores only the example", async ({ page }) => {
  const text = `<img src=x onerror=alert(1)> ${"long-word".repeat(35)}\nবাংলা`;
  await page.goto(detail); await page.getByRole("textbox", { name: "Proposed Description" }).fill(text); await previewButton(page).click(); await expect(summary(page).getByText(text, { exact: true })).toBeVisible(); await unclip(page);
  await page.getByRole("button", { name: "Edit Preview" }).click(); await expect(name(page)).toBeFocused(); await expect(page.getByRole("textbox", { name: "Proposed Description" })).toHaveValue(text);
  await previewButton(page).click(); await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await page.getByRole("button", { name: "Edit Preview" }).click(); await expect(summary(page, true)).toHaveCount(0);
  await page.getByRole("button", { name: "Cancel Changes" }).click(); await expect(name(page)).toHaveValue(example.fields.name); await expect(page.getByRole("textbox", { name: "Proposed Description" })).toHaveValue(example.fields.description);
  await expect(page.locator('main img[src="x"]')).toHaveCount(0); await expect(page.getByRole("status", { name: "Tag change feedback" })).toContainText("Changes discarded");
});
test("new-tag sheet traps keyboard focus and Escape, Cancel and backdrop restore its opener", async ({ page }) => {
  await page.goto(route); const opener = page.getByRole("button", { name: "Preview New Tag", exact: true }); await opener.click();
  const dialog = sheet(page); await expect(dialog).toHaveAttribute("aria-modal", "true"); await expect(dialog.getByRole("button", { name: "Close new tag preview" })).toBeFocused();
  await page.keyboard.press("Shift+Tab"); await expect(dialog.getByRole("button", { name: "Preview New Tag", exact: true })).toBeFocused(); await page.keyboard.press("Tab"); await expect(dialog.getByRole("button", { name: "Close new tag preview" })).toBeFocused();
  await dialog.getByRole("textbox", { name: "Tag name", exact: true }).fill("Discard this"); await page.keyboard.press("Escape"); await expect(dialog).toHaveCount(0); await expect(opener).toBeFocused();
  await opener.click(); await expect(sheet(page).getByRole("textbox", { name: "Tag name", exact: true })).toHaveValue(""); await sheet(page).getByRole("button", { name: "Cancel", exact: true }).click(); await expect(opener).toBeFocused();
  await opener.click(); await page.mouse.click(1, 1); await expect(sheet(page)).toHaveCount(0); await expect(opener).toBeFocused(); await expect(page.locator("body")).not.toHaveCSS("overflow", "hidden");
});
test("new-tag sheet validates name and explicit pillar, but optional fields and short names are accepted", async ({ page }) => {
  await page.goto(route); await page.getByRole("button", { name: "Preview New Tag", exact: true }).click(); const dialog = sheet(page);
  await expect(dialog.getByRole("combobox", { name: "Pillar", exact: true })).toHaveValue(""); await expect(dialog.getByRole("region", { name: "New Tag Preview" })).toHaveCount(0);
  await dialog.getByRole("button", { name: "Preview New Tag", exact: true }).click(); await expect(dialog.getByRole("textbox", { name: "Tag name", exact: true })).toBeFocused(); await expect(dialog.getByRole("alert")).toHaveCount(2);
  await dialog.getByRole("textbox", { name: "Tag name", exact: true }).fill("X"); await dialog.getByRole("button", { name: "Preview New Tag", exact: true }).click(); await expect(dialog.getByRole("combobox", { name: "Pillar", exact: true })).toBeFocused(); await expect(dialog.getByRole("alert")).toHaveCount(1);
  await dialog.getByRole("combobox", { name: "Pillar", exact: true }).selectOption("Food"); await dialog.getByRole("button", { name: "Preview New Tag", exact: true }).click();
  await expect(dialog.getByRole("heading", { name: "New Tag Preview", exact: true })).toBeFocused(); await expect(dialog.getByText("X", { exact: true })).toBeVisible(); await expect(dialog.getByText("None provided.", { exact: true })).toHaveCount(2);
  await dialog.getByRole("button", { name: "Confirm Local Preview", exact: true }).click(); await expect(dialog.getByRole("heading", { name: "Local preview completed." })).toBeFocused();
  await expect(dialog.getByText("No tag was created or assigned to a heritage record.")).toBeVisible(); await dialog.getByRole("button", { name: "Close Preview" }).click(); await expect(page.locator("[data-tag-example]")).toHaveCount(3); await expect(page.getByText("X", { exact: true })).toHaveCount(0);
});
test("new-tag Edit Preview preserves Bangla, description and pillar and resets when the sheet closes", async ({ page }) => {
  await page.goto(route); await page.getByRole("button", { name: "Preview New Tag", exact: true }).click(); const dialog = sheet(page);
  await dialog.getByRole("textbox", { name: "Tag name", exact: true }).fill("My tag"); await dialog.getByRole("textbox", { name: "Bangla name (optional)", exact: true }).fill("আমার ট্যাগ"); await dialog.getByRole("textbox", { name: "Description (optional)", exact: true }).fill("Local description"); await dialog.getByRole("combobox", { name: "Pillar", exact: true }).selectOption("Culture");
  await dialog.getByRole("button", { name: "Preview New Tag", exact: true }).click(); await dialog.getByRole("button", { name: "Edit Preview", exact: true }).click();
  await expect(dialog.getByRole("textbox", { name: "Tag name", exact: true })).toBeFocused(); await expect(dialog.getByRole("textbox", { name: "Bangla name (optional)", exact: true })).toHaveValue("আমার ট্যাগ"); await expect(dialog.getByRole("textbox", { name: "Description (optional)", exact: true })).toHaveValue("Local description"); await expect(dialog.getByRole("combobox", { name: "Pillar", exact: true })).toHaveValue("Culture");
  await dialog.getByRole("button", { name: "Cancel", exact: true }).click(); await page.getByRole("button", { name: "Preview New Tag", exact: true }).click(); await expect(sheet(page).getByRole("textbox", { name: "Tag name", exact: true })).toHaveValue("");
});
test("unknown tag has branded return and no editing or assignment controls", async ({ page }) => {
  await page.goto(`${route}/unknown`); await expect(page.getByRole("heading", { name: "Example tag not available" })).toBeVisible(); await expect(page.locator("main input, main textarea")).toHaveCount(0);
  await page.getByRole("link", { name: "Back to Tags Manager" }).click(); await expect(page).toHaveURL(route);
});
test("both previews leave private storage, fixtures, audit history and public records untouched", async ({ page }) => {
  await page.addInitScript(() => { localStorage.setItem("digital-heritage-contribution-draft-v1", "{corrupt untouched"); sessionStorage.setItem("tag-sentinel", "untouched"); });
  const writes: string[] = []; page.on("request", (request) => { if (request.method() !== "GET") writes.push(request.url()); });
  await page.goto(detail); const before = await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } })); await name(page).fill("Private local label"); await previewButton(page).click(); await page.getByRole("button", { name: "Confirm Local Preview" }).click();
  await page.getByRole("link", { name: "Return to Tags Manager" }).click(); await page.getByRole("button", { name: "Preview New Tag", exact: true }).click(); const dialog = sheet(page);
  await dialog.getByRole("textbox", { name: "Tag name", exact: true }).fill("Private new label"); await dialog.getByRole("combobox", { name: "Pillar", exact: true }).selectOption("Places"); await dialog.getByRole("button", { name: "Preview New Tag", exact: true }).click(); await dialog.getByRole("button", { name: "Confirm Local Preview" }).click(); await dialog.getByRole("button", { name: "Close Preview" }).click();
  expect(await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }))).toEqual(before); await page.goto("/admin/activity-audit"); await expect(page.locator("[data-activity-example]")).toHaveCount(3); await expect(page.getByText("Private local label")).toHaveCount(0);
  await page.goto(illustrativeTagRecord(example)!.href!); await expect(page.getByText("Source Reviewed", { exact: true })).toBeVisible(); await expect(page.getByText("Private local label")).toHaveCount(0); expect(writes).toEqual([]);
});
test("unavailable storage is safe and reload/client navigation discard edit and creation state", async ({ page }) => {
  const errors: string[] = []; page.on("pageerror", (error) => errors.push(error.message)); await page.addInitScript(() => { Object.defineProperty(window, "localStorage", { get() { throw new Error("No draft reads"); } }); Object.defineProperty(window, "sessionStorage", { get() { throw new Error("No storage reads"); } }); });
  await page.goto(detail); await name(page).fill("Private edit"); await previewButton(page).click(); await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await page.reload(); await expect(name(page)).toHaveValue(example.fields.name);
  await page.getByRole("link", { name: "Back to Tags Manager" }).click(); await page.getByRole("link", { name: "Open Tag Preview: Sweet Shops", exact: true }).click(); await expect(name(page)).toHaveValue("Sweet Shops");
  await page.getByRole("link", { name: "Back to Tags Manager" }).click(); await page.getByRole("button", { name: "Preview New Tag", exact: true }).click(); await sheet(page).getByRole("textbox", { name: "Tag name", exact: true }).fill("Private creation"); await page.reload(); await expect(sheet(page)).toHaveCount(0); expect(errors).toEqual([]);
});
test("shows bilingual JavaScript guidance before this page can be opened", async ({ browser, baseURL }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto(baseURL + "/admin/tags");
  await expect(page.locator('[data-language-selector]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'English', exact: true })).toBeDisabled();
  await expect(page.getByText('Enable JavaScript to select a language.', { exact: false })).toBeVisible();
  await expect(page.locator('form, input, textarea, select')).toHaveCount(0);
  await context.close();
});
for (const width of [320, 390, 540, 820, 1280]) test(`${width}px directory, detail, diff and new-tag sheet fit without clipped controls`, async ({ page }) => {
  await page.setViewportSize({ width, height: 900 }); await page.goto(route); await unclip(page); expect((await page.locator("main").boundingBox())!.width).toBeLessThanOrEqual(620);
  for (const control of await page.locator("main button, main a, main input[type=search]").all()) expect((await control.boundingBox())!.height).toBeGreaterThanOrEqual(48);
  await page.goto(detail); await unclip(page); await name(page).fill("Local example label"); await previewButton(page).click(); await unclip(page); await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await unclip(page);
  await page.getByRole("link", { name: "Return to Tags Manager" }).click(); await page.getByRole("button", { name: "Preview New Tag", exact: true }).click(); await unclip(page);
  await sheet(page).getByRole("textbox", { name: "Tag name", exact: true }).fill("Local new example"); await sheet(page).getByRole("combobox", { name: "Pillar", exact: true }).selectOption("Culture"); await sheet(page).getByRole("button", { name: "Preview New Tag", exact: true }).click(); await unclip(page); await sheet(page).getByRole("button", { name: "Confirm Local Preview" }).click(); await unclip(page); await sheet(page).getByRole("button", { name: "Close Preview" }).click();
  await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" })); await expect(page.getByRole("link", { name: "Image credits & media rights", exact: true })).toBeInViewport();
});
for (const width of [320, 1280]) for (const factor of [1.3, 2]) test(`${factor * 100}% text at ${width}px keeps the shared menu, edit diff and new-tag sheet readable`, async ({ page }) => {
  await page.setViewportSize({ width, height: 900 }); await page.goto(route); await enlarge(page, factor); await unclip(page);
  if (width < 1024) { await page.getByRole("button", { name: "Open workspace menu" }).click(); await unclip(page); await page.getByRole("link", { name: "Tags Manager", exact: true }).press("Escape"); }
  await page.goto(detail); await enlarge(page, factor); await unclip(page); await name(page).fill("Local example label"); await previewButton(page).click(); await enlarge(page, factor); await unclip(page); await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await enlarge(page, factor); await unclip(page);
  await page.getByRole("link", { name: "Return to Tags Manager" }).click(); await page.getByRole("button", { name: "Preview New Tag", exact: true }).click(); await enlarge(page, factor); await unclip(page); await sheet(page).getByRole("textbox", { name: "Tag name", exact: true }).fill("Local new example"); await sheet(page).getByRole("combobox", { name: "Pillar", exact: true }).selectOption("Culture"); await sheet(page).getByRole("button", { name: "Preview New Tag", exact: true }).click(); await enlarge(page, factor); await unclip(page);
});
test("short keyboard viewport, skip link and native focus keep detail fields and sheet inputs reachable", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 473 }); await page.goto(detail); await page.evaluate(() => document.fonts.ready); await page.getByRole("link", { name: "Skip to tag content" }).focus(); await page.keyboard.press("Enter"); await expect(page.locator("main")).toBeFocused();
  const description = page.getByRole("textbox", { name: "Proposed Description" }); await description.fill("Keyboard preview"); await description.evaluate((node) => node.scrollIntoView({ block: "center", behavior: "instant" }));
  const [field, header, dock] = await Promise.all([description.boundingBox(), page.locator("header").boundingBox(), page.locator("[data-tag-edit-actions]").boundingBox()]); expect(field!.y).toBeGreaterThanOrEqual(header!.height); expect(field!.y + field!.height).toBeLessThanOrEqual(dock!.y);
  await previewButton(page).focus(); await expect(previewButton(page)).toHaveCSS("outline-style", "solid"); await previewButton(page).press("Enter"); await expect(page.getByRole("heading", { name: "Tag Change Preview", exact: true })).toBeFocused();
  await page.getByRole("link", { name: "Back to Tags Manager" }).click();
  await page.getByRole("button", { name: "Preview New Tag", exact: true }).click(); await sheet(page).getByRole("textbox", { name: "Tag name", exact: true }).fill("Keyboard creation"); await sheet(page).getByRole("combobox", { name: "Pillar", exact: true }).selectOption("Places");
  const input = sheet(page).getByRole("textbox", { name: "Description (optional)", exact: true }); await input.fill("Keyboard description"); await expect(input).toBeInViewport(); await unclip(page);
});
