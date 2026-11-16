import { expect, test, type Page } from "./fixtures";
import { adminHeritageRecords, contentStatuses, editRecordHref, filterAdminRecords, findAdminRecord, initialRecordFilters, proposedRecordChanges, recordPreviewErrors } from "../src/lib/admin-heritage-records";
import { prithimpashaMonumentRecord } from "../src/lib/heritage-data";

const directory = "/admin/heritage-records";
const record = findAdminRecord("prithimpasha-zamindar-bari")!;
const route = editRecordHref(record.id);
const title = (page: Page) => page.getByRole("textbox", { name: "English Title", exact: true });
const description = (page: Page) => page.getByRole("textbox", { name: "Short Description", exact: true });
const preview = (page: Page) => page.getByRole("button", { name: "Preview Changes", exact: true });
async function changeAndConfirm(page: Page) {
  await title(page).fill("Local proposed title");
  await preview(page).click();
  await page.getByRole("button", { name: "Confirm Local Preview", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Changes Previewed", exact: true })).toBeVisible();
}
async function unclipped(page: Page) {
  expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
  for (const node of await page.locator("main h1, main h2, main h3, main p, main a, main button, main td, main th, main dd, dialog h2, dialog p, dialog dd, dialog button").all()) {
    if (!await node.isVisible()) continue;
    expect(await node.evaluate((element) => element.scrollWidth - element.clientWidth), (await node.textContent()) ?? "").toBeLessThanOrEqual(1);
  }
}
test.beforeEach(async ({ page }) => { await page.setViewportSize({ width: 390, height: 844 }); });

test("record projection preserves fixture information and separates content/workflow status", () => {
  expect(adminHeritageRecords).toHaveLength(7);
  expect(new Set(adminHeritageRecords.map((item) => item.id)).size).toBe(7);
  expect(adminHeritageRecords.every((item) => item.dataStatus === "NON_AUTHORITATIVE_PROTOTYPE")).toBe(true);
  expect(contentStatuses).toEqual(["Source Reviewed", "Source Review Pending", "Under Review"]);
  expect(record.fields.historicalContext).toBe(prithimpashaMonumentRecord.historicalLineage.join("\n\n"));
  expect(record.fields.visitingHours).toBe("No fixed public hours; prior permission advised");
  expect(findAdminRecord("sylheti-dhamail")?.status).toBe("Source Review Pending");
  expect(findAdminRecord("gopal-mishty-ghor-sylhet")?.fields.historicalContext).toBe("");
  expect(findAdminRecord("unknown")).toBeUndefined();
  expect(editRecordHref("../a?x=1")).toBe("/admin/heritage-records/..%2Fa%3Fx%3D1/edit");
});
test("filters combine search, pillar, area, status and Bangla without changing fixtures", () => {
  const baseline = JSON.stringify(adminHeritageRecords);
  expect(filterAdminRecords(initialRecordFilters)).toHaveLength(7);
  expect(filterAdminRecords({ ...initialRecordFilters, search: "  prithimpasha  ", pillar: "Places", area: "Kulaura", status: "Source Reviewed" }).map((item) => item.id)).toEqual([record.id]);
  expect(filterAdminRecords({ ...initialRecordFilters, search: "পৃথিমপাশা" }).map((item) => item.id)).toEqual([record.id]);
  expect(filterAdminRecords({ ...initialRecordFilters, pillar: "Food", area: "Jaintiapur" })).toEqual([]);
  expect(filterAdminRecords({ ...initialRecordFilters, status: "Source Review Pending" })).toHaveLength(1);
  expect(JSON.stringify(adminHeritageRecords)).toBe(baseline);
});
test("diff/validation use actual edits, preserve whitespace and do not invent notes", () => {
  expect(proposedRecordChanges(record.fields, { ...record.fields })).toEqual([]);
  expect(proposedRecordChanges(record.fields, { ...record.fields, titleBangla: "বাংলা পর্যবেক্ষণ", historicalContext: "" })).toEqual([
    { field: "titleBangla", label: "Bangla Title", current: record.fields.titleBangla, proposed: "বাংলা পর্যবেক্ষণ" },
    { field: "historicalContext", label: "Historical Context", current: record.fields.historicalContext, proposed: "" },
  ]);
  expect(recordPreviewErrors({ ...record.fields, title: " \n ", description: "\t " })).toEqual({ title: "Enter an English title.", description: "Enter a short description." });
  expect(recordPreviewErrors({ ...record.fields, titleBangla: "" })).toEqual({});
});

for (const desktop of [false, true]) {
  test(`directory ${desktop ? "desktop" : "mobile"} shows all real fixtures with safe navigation`, async ({ page }) => {
    if (desktop) await page.setViewportSize({ width: 1280, height: 900 });
    await page.goto("/admin");
    const tool = page.getByRole("link", { name: /^Maintain Heritage Records/ });
    await expect(tool).toHaveAttribute("href", directory);
    await tool.focus(); await tool.press("Enter");
    await expect(page).toHaveURL(directory);
    await expect(page).toHaveTitle("Heritage Records | Digital Heritage Ecosystem");
    await expect(page.getByRole("heading", { name: "Heritage Records", exact: true })).toBeVisible();
    await expect(page.getByRole("status", { name: "Record results" })).toHaveText("7 of 7 prototype records");
    const menu = page.getByRole("navigation", { name: desktop ? "Administrative workspace" : "Mobile workspace" });
    if (!desktop) await page.getByRole("button", { name: "Open workspace menu" }).click();
    await expect(menu.getByRole("link", { name: "Heritage Records", exact: true })).toHaveAttribute("aria-current", "page");
    await menu.getByRole("link", { name: "Activity & Audit", exact: true }).click();
    await expect(page).toHaveURL("/admin/activity-audit");
    await page.goto(directory);
    for (const item of adminHeritageRecords) {
      await expect(page.getByRole("link", { name: `Edit Preview: ${item.fields.title}`, exact: true })).toHaveAttribute("href", editRecordHref(item.id));
      if (item.href) await expect(page.getByRole("link", { name: `View Record: ${item.fields.title}`, exact: true })).toHaveAttribute("href", item.href);
    }
    await page.getByRole("button", { name: "View Record: Khasi Seng Kut Snem", exact: true }).click();
    await expect(page.getByRole("status", { name: "Workspace feedback" })).toContainText("detail will be available in a later build step");
    await expect.poll(async () => (await page.getByRole("status", { name: "Workspace feedback" }).boundingBox())!.y).toBeGreaterThanOrEqual((await page.locator("header").boundingBox())!.height);
    expect(await page.locator("main").innerText()).not.toMatch(/SYL-KL-001|REC-SYL|LIVE|Gazette|Ministry|Archival Ledger|baseline catalog|Updated on/i);
    await page.getByRole("link", { name: `View Record: ${record.fields.title}`, exact: true }).click();
    await expect(page).toHaveURL(record.href!);
  });
}
test("directory combines filters, searches Bangla and recovers from empty results", async ({ page }) => {
  await page.goto(directory);
  await page.getByRole("group", { name: "Record pillar filter" }).getByRole("button", { name: "Places", exact: true }).click();
  await page.getByRole("combobox", { name: "Record area filter" }).selectOption("Kulaura");
  await page.getByRole("combobox", { name: "Record status filter" }).selectOption("Source Reviewed");
  await page.getByRole("searchbox", { name: "Search title or location" }).fill("পৃথিমপাশা");
  await expect(page.getByRole("status", { name: "Record results" })).toHaveText("1 of 7 prototype records");
  await page.getByRole("searchbox").fill("no-match");
  await expect(page.getByRole("heading", { name: "No matching records", exact: true })).toBeVisible();
  await page.getByRole("button", { name: "Clear Filters", exact: true }).last().click();
  await expect(page.getByRole("status", { name: "Record results" })).toHaveText("7 of 7 prototype records");
  await page.getByRole("combobox", { name: "Record status filter" }).selectOption("Source Review Pending");
  await expect(page.getByRole("link", { name: "Edit Preview: Sylheti Dhamail Folk Dance", exact: true })).toBeVisible();
  await expect(page.getByRole("status", { name: "Record results" })).toHaveText("1 of 7 prototype records");
});
for (const item of adminHeritageRecords) {
  test(`edit ${item.id} loads its own information, local image and immutable classification`, async ({ page }) => {
    await page.goto(editRecordHref(item.id));
    await expect(title(page)).toHaveValue(item.fields.title);
    await expect(description(page)).toHaveValue(item.fields.description);
    await expect(page.getByRole("textbox", { name: "Historical Context", exact: true })).toHaveValue(item.fields.historicalContext);
    await expect(page.getByRole("textbox", { name: "Access & Visiting Hours", exact: true })).toHaveValue(item.fields.visitingHours);
    await expect(page.getByRole("textbox", { name: "Bangla Title", exact: true })).toHaveValue(item.fields.titleBangla);
    await expect(page.getByRole("textbox", { name: "Descriptive Alt Text", exact: true })).toHaveValue(item.image.alt);
    const summary = page.getByRole("region", { name: item.fields.title, exact: true });
    await expect(summary.getByText(item.status, { exact: true })).toBeVisible();
    await expect(page.getByRole("region", { name: "2 Location Data", exact: true }).locator("dd")).toHaveText([item.district || "Not supplied", item.upazila || "Not supplied", item.locality || "Not supplied"]);
    await expect(page.locator("main select, main input[type=file], main [name], main a[href*=maps]")).toHaveCount(0);
    const image = page.getByRole("img", { name: item.image.alt, exact: true });
    await expect(image).toBeVisible();
    await expect.poll(() => image.evaluate((node: HTMLImageElement) => node.complete && node.naturalWidth > 0 && new URL(node.currentSrc).origin === location.origin)).toBe(true);
    await expect(image).toHaveCSS("object-fit", item.imageFit);
    await title(page).fill("Temporary proposal");
    await page.getByRole("link", { name: "Cancel", exact: true }).click();
    await expect(page).toHaveURL(directory);
    await page.getByRole("link", { name: `Edit Preview: ${item.fields.title}`, exact: true }).click();
    await expect(title(page)).toHaveValue(item.fields.title);
  });
}
test("required fields reject whitespace, associate errors and focus the first missing value", async ({ page }) => {
  await page.goto(route);
  await title(page).fill(" \n "); await description(page).fill("\t ");
  await preview(page).click();
  await expect(page.locator("main").getByRole("alert")).toHaveText(["Enter an English title.", "Enter a short description."]);
  await expect(title(page)).toBeFocused();
  await expect(title(page)).toHaveAttribute("aria-describedby", "record-error-title");
  await title(page).fill("Proposed title");
  await preview(page).click();
  await expect(description(page)).toBeFocused();
  await expect(description(page)).toHaveAttribute("aria-invalid", "true");
  await description(page).fill("Proposed description");
  await expect(page.locator("main").getByRole("alert")).toHaveCount(0);
  await preview(page).click();
  await expect(page.getByRole("dialog")).toBeVisible();
});
test("unchanged fields and a note alone do not fabricate a change preview", async ({ page }) => {
  await page.goto(route);
  await page.getByRole("textbox", { name: "Describe your proposed changes" }).fill("A note only");
  await preview(page).click();
  await expect(page.getByRole("status", { name: "Workspace feedback" })).toHaveText("No field changes to preview. Edit a record field first.");
  await expect.poll(async () => (await page.getByRole("status", { name: "Workspace feedback" }).boundingBox())!.y).toBeLessThan(844);
  await expect(page.getByRole("dialog")).toHaveCount(0);
  await expect(page.getByRole("heading", { name: "Changes Previewed", exact: true })).toHaveCount(0);
});
test("confirmation shows only changed fields and actual notes, supports keyboard cancel and focus restoration", async ({ page }) => {
  await page.goto(route);
  await title(page).fill("Proposed title");
  await page.getByRole("textbox", { name: "Describe your proposed changes" }).fill("বাংলা change note");
  await preview(page).click();
  const dialog = page.getByRole("dialog", { name: "Preview Proposed Changes", exact: true });
  await expect(dialog.getByRole("region")).toHaveCount(1);
  await expect(dialog.getByRole("region", { name: "Change: English Title" }).locator("dd")).toHaveText([record.fields.title, "Proposed title"]);
  await expect(dialog.getByText("বাংলা change note", { exact: true })).toBeVisible();
  const close = dialog.getByRole("button", { name: "Close changes preview" });
  await expect(close).toBeFocused();
  await close.press("Shift+Tab");
  await expect(dialog.getByRole("button", { name: "Confirm Local Preview" })).toBeFocused();
  await page.keyboard.press("Tab"); await expect(close).toBeFocused();
  await page.keyboard.press("Escape"); await expect(dialog).toHaveCount(0);
  await expect(preview(page)).toBeFocused();
  await expect(title(page)).toHaveValue("Proposed title");
  await preview(page).click(); await page.mouse.click(1, 1); await expect(dialog).toHaveCount(0);
  await preview(page).click(); await dialog.getByRole("button", { name: "Back to Editing", exact: true }).click();
  await expect(preview(page)).toBeFocused();
});
test("confirmed result escapes input, retains edits for correction and resets on reload/return", async ({ page }) => {
  await page.goto(route);
  const text = '<img src=x onerror="window.previewExecuted=true"> বাংলা';
  await title(page).fill(text);
  await page.getByRole("textbox", { name: "Visitor Etiquette", exact: true }).fill("");
  await preview(page).click();
  await page.getByRole("button", { name: "Confirm Local Preview" }).click();
  await expect(page.getByRole("heading", { name: "Changes Previewed", exact: true })).toBeFocused();
  await expect(page.getByText("No record was updated or published.", { exact: true })).toBeVisible();
  await expect(page.getByRole("region", { name: "Change: English Title" }).locator("dd").last()).toHaveText(text);
  await expect(page.getByRole("region", { name: "Change: Visitor Etiquette" }).locator("dd").last()).toHaveText("Not provided");
  await expect(page.getByText("No change note entered.", { exact: true })).toBeVisible();
  expect(await page.evaluate(() => "previewExecuted" in window)).toBe(false);
  await expect(page.locator("main img")).toHaveCount(0);
  await page.getByRole("button", { name: "Back to Editing", exact: true }).click();
  await expect(title(page)).toHaveValue(text);
  await page.reload(); await expect(title(page)).toHaveValue(record.fields.title);
  await changeAndConfirm(page);
  await page.getByRole("link", { name: "Return to Heritage Records", exact: true }).click();
  await page.getByRole("link", { name: `Edit Preview: ${record.fields.title}`, exact: true }).click();
  await expect(title(page)).toHaveValue(record.fields.title);
  await expect(page.getByRole("region", { name: record.fields.title, exact: true }).getByText(record.status, { exact: true })).toBeVisible();
});
test("all preview actions avoid transmission, storage changes, fixture mutation and public record changes", async ({ page }) => {
  await page.addInitScript(() => {
    localStorage.setItem("digital-heritage-contribution-draft-v1", '{"private":"DO NOT DISPLAY"}');
    localStorage.setItem("digital-heritage-saved-heritage-v1", '{"version":1,"ids":["prithimpasha-zamindar-bari"]}');
    sessionStorage.setItem("permissions", "unchanged");
  });
  const writes: string[] = [];
  page.on("request", (request) => { if (request.method() !== "GET") writes.push(request.url()); });
  const baseline = JSON.stringify(adminHeritageRecords);
  await page.goto(route);
  const storage = await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }));
  await changeAndConfirm(page);
  expect(await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }))).toEqual(storage);
  expect(await page.locator("main").innerText()).not.toContain("DO NOT DISPLAY");
  expect(JSON.stringify(adminHeritageRecords)).toBe(baseline);
  expect(writes).toEqual([]);
  await page.goto(record.href!);
  await expect(page.getByRole("heading", { name: record.fields.title, exact: true })).toBeVisible();
  await expect(page.getByText("Local proposed title", { exact: true })).toHaveCount(0);
});
test("storage failure does not prevent list search or the editing preview", async ({ page }) => {
  const errors: string[] = []; page.on("pageerror", (error) => errors.push(error.message));
  await page.addInitScript(() => { Storage.prototype.getItem = function () { throw new DOMException("Blocked", "SecurityError"); }; Storage.prototype.setItem = function () { throw new DOMException("Blocked", "SecurityError"); }; });
  await page.goto(directory); await page.getByRole("searchbox").fill("prithimpasha");
  await page.getByRole("link", { name: `Edit Preview: ${record.fields.title}`, exact: true }).click();
  await changeAndConfirm(page); expect(errors).toEqual([]);
});
test("unknown record has branded fallback without editable fields or a broken return", async ({ page }) => {
  await page.goto("/admin/heritage-records/missing/edit");
  await expect(page.getByRole("heading", { name: "Heritage record not available" })).toBeVisible();
  await expect(page.locator("main form, main input, main textarea")).toHaveCount(0);
  await page.getByRole("link", { name: "Back to Heritage Records", exact: true }).click(); await expect(page).toHaveURL(directory);
});
test("shows bilingual JavaScript guidance before this page can be opened", async ({ browser, baseURL }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto(baseURL + "/admin/heritage-records/prithimpasha-zamindar-bari/edit");
  await expect(page.locator('[data-language-selector]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'English', exact: true })).toBeDisabled();
  await expect(page.getByText('Enable JavaScript to select a language.', { exact: false })).toBeVisible();
  await expect(page.locator('form, input, textarea, select')).toHaveCount(0);
  await context.close();
});
for (const width of [320, 390, 540, 820, 1024, 1280, 1600]) {
  test(`records, edit, confirmation and result fit ${width}px with safe actions`, async ({ page }) => {
    const height = width === 820 ? 1180 : width >= 1024 ? 900 : 844;
    await page.setViewportSize({ width, height });
    await page.goto(directory); await page.evaluate(() => document.fonts.ready); await unclipped(page);
    await expect(page.getByRole("table")).toHaveCount(width >= 1024 ? 1 : 0);
    await page.getByRole("link", { name: `Edit Preview: ${record.fields.title}`, exact: true }).click();
    await unclipped(page);
    for (const node of await page.locator("main button, main a, main input, main textarea").all()) if (await node.isVisible()) expect((await node.boundingBox())!.height).toBeGreaterThanOrEqual(48);
    await page.getByRole("textbox", { name: "Describe your proposed changes" }).evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
    if (width < 1024) { const field = (await page.getByRole("textbox", { name: "Describe your proposed changes" }).boundingBox())!; const bar = (await page.locator("[data-record-edit-actions]").boundingBox())!; expect(field.y + field.height).toBeLessThanOrEqual(bar.y); }
    await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
    if (width < 1024) { const credits = (await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox())!; const bar = (await page.locator("[data-record-edit-actions]").boundingBox())!; expect(credits.y + credits.height).toBeLessThanOrEqual(bar.y); }
    await title(page).fill("Local title"); await preview(page).click(); await unclipped(page);
    const box = (await page.getByRole("dialog").boundingBox())!; expect(box.x).toBeGreaterThanOrEqual(0); expect(box.x + box.width).toBeLessThanOrEqual(width); expect(box.y + box.height).toBeLessThanOrEqual(height);
    await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await unclipped(page);
    await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
    const credits = (await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox())!; expect(credits.y + credits.height).toBeLessThanOrEqual(height);
  });
}
for (const width of [320, 1280]) for (const scale of [1.3, 2]) {
  test(`${width}px with ${scale * 100}% text keeps records/edit/dialog/result unclipped`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    const enlarge = () => page.evaluate((factor) => {
      const nodes = [...document.querySelectorAll<HTMLElement>("[data-admin-records-screen] *, body > footer *")].filter((element) => ["INPUT", "TEXTAREA", "SELECT"].includes(element.tagName) || [...element.childNodes].some((node) => node.nodeType === Node.TEXT_NODE && node.textContent?.trim()));
      const sizes = nodes.filter((element) => !element.dataset.textEnlarged).map((element) => ({ element, font: parseFloat(getComputedStyle(element).fontSize), line: parseFloat(getComputedStyle(element).lineHeight) }));
      for (const { element, font, line } of sizes) { element.dataset.textEnlarged = "true"; element.style.fontSize = `${font * factor}px`; if (Number.isFinite(line)) element.style.lineHeight = `${line * factor}px`; }
    }, scale);
    await page.goto(directory); await page.evaluate(() => document.fonts.ready); await enlarge(); await unclipped(page);
    await page.getByRole("link", { name: `Edit Preview: ${record.fields.title}`, exact: true }).click(); await enlarge(); await unclipped(page);
    await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
    if (width < 1024) { const credits = (await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox())!; const bar = (await page.locator("[data-record-edit-actions]").boundingBox())!; expect(credits.y + credits.height).toBeLessThanOrEqual(bar.y); }
    await title(page).fill("বাংলা local title"); await preview(page).click(); await enlarge(); await unclipped(page);
    await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await enlarge(); await unclipped(page);
    await page.getByRole("button", { name: "Back to Editing", exact: true }).click(); await expect(title(page)).toHaveValue("বাংলা local title");
  });
}
test("keyboard-sized viewport keeps validation and final form fields above sticky controls", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 450 }); await page.goto(route);
  await description(page).fill(""); await preview(page).click(); await expect(description(page)).toBeFocused();
  await expect.poll(async () => (await description(page).boundingBox())!.y).toBeGreaterThanOrEqual((await page.locator("header").boundingBox())!.height);
  await description(page).fill("A short local description."); await preview(page).click();
  await expect(page.getByRole("dialog")).toBeVisible();
  await page.getByRole("button", { name: "Confirm Local Preview" }).click(); await expect(page.getByRole("heading", { name: "Changes Previewed", exact: true })).toBeVisible();
});
