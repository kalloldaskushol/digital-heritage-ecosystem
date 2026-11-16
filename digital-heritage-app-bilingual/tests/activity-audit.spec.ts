import { expect, test, type Page } from "./fixtures";
import { activityCategories, activityDetailHref, activityExamples, filterActivityExamples, findActivityExample } from "../src/lib/activity-audit-preview";
import { adminHeritageRecords } from "../src/lib/admin-heritage-records";
import { heritageImageEntries } from "../src/lib/heritage-images";
import { reviewQueueSamples } from "../src/lib/review-queue-preview";

const route = "/admin/activity-audit";
const recordRoute = activityDetailHref("record-edit");
const search = (page: Page) => page.getByRole("searchbox", { name: "Search example activity or heritage record" });
async function unclipped(page: Page) {
  expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
  for (const node of await page.locator("main h1, main h2, main h3, main p, main dt, main dd, main a, main button, header a, header button").all()) {
    if (!await node.isVisible()) continue;
    expect(await node.evaluate((element) => element.scrollWidth - element.clientWidth), await node.textContent() ?? "").toBeLessThanOrEqual(1);
  }
}
async function enlarged(page: Page, scale: number) {
  await page.evaluate((scale) => {
    const nodes = [...document.querySelectorAll<HTMLElement>("[data-admin-activity-screen] *, body > footer *")].filter((node) => node.tagName === "INPUT" || [...node.childNodes].some((child) => child.nodeType === Node.TEXT_NODE && child.textContent?.trim()));
    const sizes = nodes.map((node) => ({ node, size: parseFloat(getComputedStyle(node).fontSize), line: parseFloat(getComputedStyle(node).lineHeight) }));
    for (const { node, size, line } of sizes) { node.style.fontSize = `${size * scale}px`; if (Number.isFinite(line)) node.style.lineHeight = `${line * scale}px`; }
  }, scale);
}
test.beforeEach(async ({ page }) => { await page.setViewportSize({ width: 390, height: 844 }); });

test("models are three immutable interface examples, never decisions or historical audit entries", () => {
  expect(activityCategories).toEqual(["All", "Record Edits", "Contribution Reviews"]);
  expect(activityExamples).toHaveLength(3);
  expect(new Set(activityExamples.map((example) => example.key)).size).toBe(3);
  expect(activityExamples.every((example) => example.purpose === "ILLUSTRATIVE_ACTIVITY_ONLY" && example.actor === "Example reviewer" && example.time === "Illustrative time")).toBe(true);
  const record = findActivityExample("record-edit")!;
  expect(record.target).toMatchObject({ kind: "record", label: "Prithimpasha Zamindar Bari", recordHref: "/places/prithimpasha-zamindar-bari", editHref: "/admin/heritage-records/prithimpasha-zamindar-bari/edit" });
  expect(record.changes).toHaveLength(2);
  expect(record.changes.every((change) => change.current.startsWith("Example current") && change.proposed.startsWith("Example proposed"))).toBe(true);
  expect(activityExamples.slice(1).every((example) => example.target.kind === "sample-contribution" && example.changes.length === 0)).toBe(true);
  expect(findActivityExample("unknown")).toBeUndefined();
  expect(activityDetailHref("../a?x=1")).toBe("/admin/activity-audit/..%2Fa%3Fx%3D1");
});
test("filters search actions, subjects, pillars and Bangla without mutating source fixtures", () => {
  const before = JSON.stringify([activityExamples, adminHeritageRecords, heritageImageEntries, reviewQueueSamples]);
  expect(filterActivityExamples("", "All")).toHaveLength(3);
  expect(filterActivityExamples("", "Record Edits")).toHaveLength(1);
  expect(filterActivityExamples("", "Contribution Reviews")).toHaveLength(2);
  expect(filterActivityExamples("  PRITHIMPASHA  ", "All").map((example) => example.key)).toEqual(["record-edit"]);
  expect(filterActivityExamples("পৃথিমপাশা", "All").map((example) => example.key)).toEqual(["record-edit"]);
  expect(filterActivityExamples("culture", "Contribution Reviews").map((example) => example.key)).toEqual(["request-changes"]);
  expect(filterActivityExamples("prithimpasha", "Contribution Reviews")).toEqual([]);
  expect(JSON.stringify([activityExamples, adminHeritageRecords, heritageImageEntries, reviewQueueSamples])).toBe(before);
});
test("matches supplied mobile hierarchy while omitting fabricated affiliation, codes and history", async ({ page }) => {
  await page.goto(route);
  await expect(page).toHaveTitle("Activity & Audit | Digital Heritage Ecosystem");
  await expect(page.locator("main h1, main h2")).toHaveText(["Activity & Audit", "Activity logging not connected", "Illustrative Activity Examples"]);
  await expect(page.locator('main [lang="bn"]')).toHaveText("কার্যক্রম ও অডিট");
  await expect(page.getByText("Activity logging is not connected. No live administrative history is available.")).toBeVisible();
  await expect(page.getByText("Reviewing a local preview does not create an audit event.")).toBeVisible();
  await expect(page.getByText("These examples explain the planned interface. They are not actual administrative history.")).toBeVisible();
  await expect(page.getByRole("status", { name: "Example activity results" })).toHaveText("3 of 3 illustrative examples");
  await expect(page.locator("[data-activity-example]")).toHaveCount(3);
  await expect(page.locator("[data-activity-example]").getByText("Illustrative example", { exact: true })).toHaveCount(3);
  expect(await page.locator("body").innerText()).not.toMatch(/Government of Bangladesh|Directorate|NULL_STREAMS|ARCHIVAL LEDGER|LOG-REF|EX-80|SYS-CODE|uncommitted on client|Prototype Mode Switcher/i);
  await expect(page.getByRole("navigation", { name: "Mobile primary" })).toHaveCount(0);
  await expect(page.locator("main form, main textarea, main time, main img, dialog")).toHaveCount(0);
  await expect(page.getByRole("button", { name: /^(approve|reject|publish|restore|undo|delete|export)(\s|$)/i })).toHaveCount(0);
  await expect(page.locator('main [class*="function"]')).toHaveCount(0);
});
for (const width of [390, 1280]) {
  test(`dashboard and ${width}px workspace navigation open the real Activity page`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    await page.goto("/admin");
    const tool = page.getByRole("region", { name: "Workspace Tools" }).getByRole("link", { name: /^Activity & Audit/ });
    await expect(tool).toHaveAttribute("href", route);
    await tool.focus(); await expect(tool).toHaveCSS("outline-style", "solid"); await tool.press("Enter");
    await expect(page).toHaveURL(route);
    if (width < 1024) await page.getByRole("button", { name: "Open workspace menu" }).click();
    const menu = page.getByRole("navigation", { name: width < 1024 ? "Mobile workspace" : "Administrative workspace" });
    await expect(menu.getByRole("link", { name: "Activity & Audit", exact: true })).toHaveAttribute("aria-current", "page");
    await expect(menu.locator('[aria-current="page"]')).toHaveCount(1);
    await expect(menu.locator("a")).toHaveCount(8);
    if (width < 1024) {
      await menu.getByRole("link", { name: "Activity & Audit", exact: true }).focus();
      await page.keyboard.press("Escape");
      await expect(page.getByRole("button", { name: "Open workspace menu" })).toBeFocused();
    }
  });
}
test("View Example Activity focuses the labelled section below the sticky header", async ({ page }) => {
  await page.goto(route);
  const action = page.getByRole("link", { name: "View Example Activity", exact: true });
  await expect(action).toHaveAttribute("href", "#activity-examples");
  await action.focus(); await action.press("Enter");
  await expect(page.getByRole("region", { name: "Illustrative Activity Examples" })).toBeFocused();
  const [examples, header] = await Promise.all([page.locator("#activity-examples").boundingBox(), page.locator("header").boundingBox()]);
  expect(examples!.y).toBeGreaterThanOrEqual(header!.y + header!.height);
  await expect(page.getByRole("heading", { name: "Illustrative Activity Examples", exact: true })).toBeInViewport();
});
test("search/filter/clear and empty state apply only to examples, not live history", async ({ page }) => {
  await page.goto(route);
  await search(page).fill("prithimpasha");
  await expect(page.locator("[data-activity-example]")).toHaveCount(1);
  const reviews = page.getByRole("button", { name: "Contribution Reviews", exact: true });
  await reviews.focus(); await expect(reviews).toHaveCSS("outline-style", "solid"); await reviews.press("Enter");
  await expect(reviews).toHaveAttribute("aria-pressed", "true");
  await expect(page.getByRole("heading", { name: "No illustrative matches found" })).toBeVisible();
  await expect(page.getByRole("status", { name: "Example activity results" })).toHaveText("0 of 3 illustrative examples");
  await expect(page.getByRole("heading", { name: "Activity logging not connected" })).toBeVisible();
  await page.getByRole("button", { name: "Clear Filters" }).click();
  await expect(search(page)).toHaveValue("");
  await expect(page.getByRole("button", { name: "All", exact: true })).toHaveAttribute("aria-pressed", "true");
  await expect(page.locator("[data-activity-example]")).toHaveCount(3);
  await page.getByRole("button", { name: "Record Edits", exact: true }).click();
  await expect(page.locator("[data-activity-example]")).toHaveCount(1);
  await reviews.click(); await expect(page.locator("[data-activity-example]")).toHaveCount(2);
  await search(page).fill("culture"); await expect(page.getByRole("heading", { name: "Request-changes example" })).toBeVisible();
  await page.reload(); await expect(search(page)).toHaveValue("");
});
for (const example of activityExamples) {
  test(`detail ${example.key} shows its own read-only target and truthful comparisons`, async ({ page }) => {
    await page.goto(route);
    await page.getByRole("link", { name: `View Example Details: ${example.action}`, exact: true }).click();
    await expect(page).toHaveURL(activityDetailHref(example.key));
    await expect(page).toHaveTitle("Activity Detail Preview | Digital Heritage Ecosystem");
    await expect(page.getByRole("heading", { name: "Activity Detail Preview", exact: true })).toBeVisible();
    await expect(page.getByRole("heading", { name: example.action, exact: true })).toBeVisible();
    await expect(page.getByRole("heading", { name: example.target.label, exact: true })).toBeVisible();
    await expect(page.getByText("This is an illustrative event, not a saved edit or a live audit entry.")).toBeVisible();
    await expect(page.getByText("Viewing this example does not update a record, grant permissions or create an audit log.")).toBeVisible();
    await expect(page.getByRole("heading", { name: "Example Change Comparison" })).toHaveCSS("font-family", /Noto Serif/);
    await expect(page.getByRole("region", { name: "Example Review Note" }).getByText(example.note)).toBeVisible();
    if (example.target.kind === "record") {
      await expect(page.locator('main [lang="bn"]').last()).toHaveText(example.target.titleBangla);
      for (const change of example.changes) {
        const card = page.getByRole("article", { name: `Example change: ${change.field}` });
        await expect(card.locator("dt")).toHaveText(["Current Wording (Example)", "Proposed Wording (Example)"]);
        await expect(card.locator("dd")).toHaveText([change.current, change.proposed]);
      }
      await expect(page.getByRole("link", { name: "Open Heritage Record", exact: true })).toHaveAttribute("href", example.target.recordHref);
      await expect(page.getByRole("link", { name: "Open Record Edit Preview", exact: true })).toHaveAttribute("href", example.target.editHref);
      await expect(page.getByRole("link", { name: "Open Sample Submission Review" })).toHaveCount(0);
    } else {
      await expect(page.getByText("No field-level change comparison is included in this review example.")).toBeVisible();
      await expect(page.getByRole("link", { name: "Open Sample Submission Review", exact: true })).toHaveAttribute("href", example.target.sampleHref);
      await expect(page.getByRole("link", { name: "Open Heritage Record", exact: true })).toHaveCount(0);
      await expect(page.getByText("Prithimpasha Zamindar Bari", { exact: true })).toHaveCount(0);
    }
    await expect(page.locator("main input, main textarea, main button, main form, main img, main time")).toHaveCount(0);
    await expect(page.locator('main [class*="function"]')).toHaveCount(0);
    expect(await page.locator("main").innerText()).not.toMatch(/Mughal|late medieval|09:30|16:30|daylight hours|Division Curatorial Desk|ST-SYNC|LOG-REF|Screen Ref|Policy • Protocol/i);
    await page.getByRole("link", { name: "Back to Activity & Audit", exact: true }).click();
    await expect(page).toHaveURL(route);
  });
}
test("record-related destinations open the built dossier and edit preview", async ({ page }) => {
  await page.goto(recordRoute);
  await page.getByRole("link", { name: "Open Heritage Record", exact: true }).click();
  await expect(page).toHaveURL("/places/prithimpasha-zamindar-bari");
  await expect(page.getByRole("heading", { name: "Prithimpasha Zamindar Bari", exact: true })).toBeVisible();
  await page.goto(recordRoute);
  await page.getByRole("link", { name: "Open Record Edit Preview", exact: true }).click();
  await expect(page).toHaveURL("/admin/heritage-records/prithimpasha-zamindar-bari/edit");
  await expect(page.getByRole("textbox", { name: "English Title", exact: true })).toHaveValue("Prithimpasha Zamindar Bari");
});
for (const key of ["contribution-review", "request-changes"]) {
  test(`review destination for ${key} opens the matching sample, not an estate record`, async ({ page }) => {
    const example = findActivityExample(key)!;
    await page.goto(activityDetailHref(key));
    await page.getByRole("link", { name: "Open Sample Submission Review", exact: true }).click();
    await expect(page.getByRole("heading", { name: "Submission Review", exact: true })).toBeVisible();
    await expect(page.getByRole("heading", { name: example.target.label, exact: true })).toBeVisible();
  });
}
test("unknown event key gives a branded fallback and working return link", async ({ page }) => {
  await page.goto(`${route}/unknown`);
  await expect(page.getByRole("heading", { name: "Activity example not found" })).toBeVisible();
  await page.getByRole("link", { name: "Back to Activity & Audit", exact: true }).click();
  await expect(page).toHaveURL(route);
});
test("activity browsing never reads private storage, transmits actions or persists filters", async ({ page }) => {
  await page.addInitScript(() => {
    localStorage.setItem("digital-heritage-contribution-draft-v1", "{corrupt untouched");
    localStorage.setItem("digital-heritage-saved-heritage-v1", "{bookmarks untouched");
    sessionStorage.setItem("activity-sentinel", "untouched");
  });
  const writes: string[] = [];
  page.on("request", (request) => { if (request.method() !== "GET") writes.push(request.url()); });
  await page.goto(route);
  const before = await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }));
  await search(page).fill("prithimpasha");
  await page.getByRole("link", { name: "View Example Details: Record edit example", exact: true }).click();
  await page.getByRole("link", { name: "Back to Activity & Audit", exact: true }).click();
  await expect(search(page)).toHaveValue("");
  expect(await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }))).toEqual(before);
  expect(writes).toEqual([]);
});
test("static examples and filtering work with unavailable storage", async ({ page }) => {
  await page.addInitScript(() => {
    Object.defineProperty(window, "localStorage", { get() { throw new Error("No private storage access"); } });
    Object.defineProperty(window, "sessionStorage", { get() { throw new Error("No private storage access"); } });
  });
  await page.goto(route); await search(page).fill("culture");
  await page.getByRole("link", { name: "View Example Details: Request-changes example", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Request-changes example" })).toBeVisible();
});
test("local record-edit confirmation and review decisions never create audit activity", async ({ page }) => {
  await page.goto("/admin/heritage-records/prithimpasha-zamindar-bari/edit");
  await page.getByRole("textbox", { name: "English Title", exact: true }).fill("Local transient edit sentinel");
  await page.getByRole("button", { name: "Preview Changes", exact: true }).click();
  await page.getByRole("button", { name: "Confirm Local Preview", exact: true }).click();
  await page.goto(route);
  await expect(page.locator("[data-activity-example]")).toHaveCount(3);
  await expect(page.getByText("Local transient edit sentinel")).toHaveCount(0);
  await page.goto("/admin/review-queue/example-place");
  await page.getByRole("button", { name: "Approve Contribution", exact: true }).click();
  await page.getByRole("dialog").getByRole("button", { name: "Confirm Decision Preview", exact: true }).click();
  await page.goto(route);
  await expect(page.getByRole("status", { name: "Example activity results" })).toHaveText("3 of 3 illustrative examples");
  await expect(page.getByText("Approved", { exact: true })).toHaveCount(0);
  await expect(page.getByRole("heading", { name: "Activity logging not connected" })).toBeVisible();
});
test("shows bilingual JavaScript guidance before this page can be opened", async ({ browser, baseURL }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto(baseURL + "/admin/activity-audit");
  await expect(page.locator('[data-language-selector]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'English', exact: true })).toBeDisabled();
  await expect(page.getByText('Enable JavaScript to select a language.', { exact: false })).toBeVisible();
  await expect(page.locator('form, input, textarea, select')).toHaveCount(0);
  await context.close();
});
for (const width of [320, 390, 540, 820, 1280]) {
  test(`mobile-derived list/details fit ${width}px with readable controls and footer`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    for (const path of [route, ...activityExamples.map((example) => activityDetailHref(example.key))]) {
      await page.goto(path); await unclipped(page);
      expect((await page.locator("main").boundingBox())!.width).toBeLessThanOrEqual(620);
      for (const control of await page.locator("main input, main a, main button").all()) expect((await control.boundingBox())!.height).toBeGreaterThanOrEqual(48);
      await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
      await expect(page.getByRole("link", { name: "Image credits & media rights", exact: true })).toBeInViewport();
    }
  });
}
for (const scale of [1.3, 2]) for (const width of [320, 1280]) {
  test(`actual text ${scale * 100}% wraps at ${width}px, including filters, comparisons and menu`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    for (const path of [route, recordRoute]) {
      await page.goto(path); await enlarged(page, scale); await unclipped(page);
      if (path === route) {
        await page.getByRole("link", { name: "View Example Activity", exact: true }).click();
        const [examples, header] = await Promise.all([page.locator("#activity-examples").boundingBox(), page.locator("header").boundingBox()]);
        expect(examples!.y).toBeGreaterThanOrEqual(header!.height);
        await page.getByRole("button", { name: "Contribution Reviews", exact: true }).click();
        await page.getByRole("button", { name: "Clear Filters", exact: true }).click();
        await unclipped(page);
      }
      if (width < 1024) {
        await page.getByRole("button", { name: "Open workspace menu" }).click();
        await unclipped(page);
        await page.getByRole("navigation", { name: "Mobile workspace" }).getByRole("link", { name: "Activity & Audit", exact: true }).press("Escape");
        await expect(page.getByRole("button", { name: "Open workspace menu" })).toBeFocused();
      }
    }
  });
}
test("search is reachable in a short keyboard-sized viewport and skip link works", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 473 });
  await page.goto(route); await page.evaluate(() => document.fonts.ready);
  await page.getByRole("link", { name: "Skip to activity and audit content" }).focus();
  await page.keyboard.press("Enter"); await expect(page.locator("main")).toBeFocused();
  await search(page).fill("prithimpasha");
  await search(page).evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
  const [field, header] = await Promise.all([search(page).boundingBox(), page.locator("header").boundingBox()]);
  expect(field!.y).toBeGreaterThanOrEqual(header!.height);
  expect(field!.y + field!.height).toBeLessThanOrEqual(473);
});
