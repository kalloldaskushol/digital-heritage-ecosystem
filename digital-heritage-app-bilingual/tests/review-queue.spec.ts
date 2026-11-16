import { expect, test, type Page } from "./fixtures";
import { defaultQueueFilters, filterReviewQueue, reviewQueueSamples, reviewStatuses } from "../src/lib/review-queue-preview";

const route = "/admin/review-queue";
const preview = `${route}?preview=samples`;
const titles = ["Example place contribution", "Example food contribution", "Example cultural contribution"];
const menu = (page: Page, desktop = false) => page.getByRole("navigation", { name: desktop ? "Administrative workspace" : "Mobile workspace" });

test.beforeEach(async ({ page }) => { await page.setViewportSize({ width: 390, height: 844 }); });

test("sample model filters without promoting examples to real submissions", () => {
  expect(reviewQueueSamples).toHaveLength(3);
  for (const sample of reviewQueueSamples) {
    expect(sample.purpose).toBe("ILLUSTRATIVE_WORKFLOW_ONLY");
    expect(sample.dataStatus).toBe("NON_AUTHORITATIVE_PROTOTYPE");
    expect(sample.location).toBe("Sylhet Pilot");
    expect(sample).not.toHaveProperty("trackingId");
    expect(sample).not.toHaveProperty("contributor");
    expect(sample).not.toHaveProperty("reviewer");
  }
  expect(filterReviewQueue(reviewQueueSamples, defaultQueueFilters)).toHaveLength(3);
  expect(filterReviewQueue(reviewQueueSamples, { ...defaultQueueFilters, search: "  FOOD  " }).map((sample) => sample.title)).toEqual([titles[1]]);
  expect(filterReviewQueue(reviewQueueSamples, { ...defaultQueueFilters, pillar: "Food", status: "Submitted" })).toEqual([]);
  expect(filterReviewQueue(reviewQueueSamples, { ...defaultQueueFilters, area: "kulaura" })).toEqual([]);
  expect(filterReviewQueue(reviewQueueSamples, { ...defaultQueueFilters, area: "sylhet-pilot" })).toHaveLength(3);
  expect(reviewStatuses).toEqual(["Submitted", "Under Review", "Changes Requested", "Approved", "Rejected"]);
});

test("opens from all dashboard entries and defaults to truthful disconnected state", async ({ page }) => {
  await page.goto("/admin");
  await page.getByRole("link", { name: "Open Review Queue", exact: true }).click();
  await expect(page).toHaveURL(route);
  await expect(page).toHaveTitle("Review Queue | Digital Heritage Ecosystem");
  await expect(page.getByRole("heading", { name: "Review Queue", exact: true })).toBeVisible();
  await expect(page.locator('main [lang="bn"]')).toHaveText("পর্যালোচনা তালিকা");
  await expect(page.getByText("No live review queue is connected.", { exact: true })).toBeVisible();
  await expect(page.getByRole("status", { name: "Queue results" })).toHaveText("Queue disconnected · Count unavailable");
  await expect(page.getByRole("link", { name: /^Review Contribution:/ })).toHaveCount(0);
  await expect(page.getByRole("navigation", { name: "Mobile primary" })).toHaveCount(0);
  await page.getByRole("button", { name: "Open workspace menu" }).click();
  await expect(menu(page).getByRole("link", { name: "Review Queue", exact: true })).toHaveAttribute("aria-current", "page");
  await expect(menu(page).getByRole("link", { name: "Dashboard", exact: true })).not.toHaveAttribute("aria-current", "page");
  await menu(page).getByRole("link", { name: "Dashboard", exact: true }).click();
  await expect(page).toHaveURL("/admin");
  await page.getByRole("region", { name: "Workspace Tools" }).getByRole("link", { name: /^Review Contributions/ }).click();
  await expect(page).toHaveURL(route);
  await expect(page.getByText("No scope assigned", { exact: true })).toBeVisible();
  expect(await page.locator("body").innerText()).not.toMatch(/SESSION|SYL-QUEUE|Custodial|Government|Directorate|Gazette|14|Real-time sync|certificate|cryptographic/i);
});

test("provides separate sample preview without a debugging switcher, and browser back works", async ({ page }) => {
  await page.goto(route);
  await page.getByRole("link", { name: "View illustrative samples" }).click();
  await expect(page).toHaveURL(preview);
  await expect(page.getByRole("heading", { name: "Sample contributions — preview only" })).toBeVisible();
  await expect(page.getByRole("status", { name: "Queue results" })).toHaveText("Showing 3 of 3 sample contributions");
  await expect(page.locator("article h3")).toHaveText(titles);
  await expect(page.locator("article")).toHaveCount(3);
  await expect(page.locator("article").first().getByText("Submitted", { exact: true })).toBeVisible();
  await expect(page.locator("article").nth(1).getByText("Under Review", { exact: true })).toBeVisible();
  await expect(page.locator("article").nth(2).getByText("Changes Requested", { exact: true })).toBeVisible();
  expect(await page.locator("main").innerText()).not.toMatch(/REC-SYL|Upazila:|Real-time sync|Prototype Mode Switcher/);
  await page.getByRole("link", { name: "Back to disconnected queue" }).click();
  await expect(page).toHaveURL(route);
  await expect(page.getByText("No live review queue is connected.", { exact: true })).toBeVisible();
  await page.goBack();
  await expect(page).toHaveURL(preview);
  await expect(page.locator("article")).toHaveCount(3);
  await page.goto(`${route}?preview=unknown`);
  await expect(page.getByRole("status", { name: "Queue results" })).toHaveText("Queue disconnected · Count unavailable");
});

for (const desktop of [false, true]) {
  test(`combines search/pillar/status/area and clears filters on ${desktop ? "desktop" : "mobile"}`, async ({ page }) => {
    if (desktop) await page.setViewportSize({ width: 1280, height: 900 });
    await page.goto(preview);
    const results = page.getByRole("status", { name: "Queue results" });
    const search = page.getByRole("searchbox", { name: "Search contributions" });
    await search.fill("   FOOD   ");
    await expect(results).toHaveText("Showing 1 of 3 sample contributions");
    await expect(page.getByRole("link", { name: `Review Contribution: ${titles[1]}`, exact: true })).toBeVisible();
    await page.getByRole("button", { name: "Places", exact: true }).click();
    await expect(page.getByRole("button", { name: "Places", exact: true })).toHaveAttribute("aria-pressed", "true");
    await expect(page.getByRole("heading", { name: "No matching sample contributions" })).toBeVisible();
    await page.getByRole("button", { name: "Clear Filters", exact: true }).last().click();
    await expect(search).toHaveValue("");
    await expect(results).toHaveText("Showing 3 of 3 sample contributions");
    await page.getByRole("combobox", { name: "Status filter" }).selectOption("Changes Requested");
    await expect(results).toHaveText("Showing 1 of 3 sample contributions");
    await expect(page.getByRole("link", { name: `Review Contribution: ${titles[2]}`, exact: true })).toBeVisible();
    await page.getByRole("combobox", { name: "Status filter" }).selectOption("Approved");
    await expect(results).toHaveText("Showing 0 of 3 sample contributions");
    await page.getByRole("combobox", { name: "Status filter" }).selectOption("Rejected");
    await expect(results).toHaveText("Showing 0 of 3 sample contributions");
    await page.getByRole("button", { name: "Clear Filters", exact: true }).first().click();
    await page.getByRole("combobox", { name: "Area filter" }).selectOption("sylhet-pilot");
    await expect(results).toHaveText("Showing 3 of 3 sample contributions");
    await page.getByRole("combobox", { name: "Area filter" }).selectOption("kulaura");
    await expect(results).toHaveText("Showing 0 of 3 sample contributions");
    await expect(page.getByText("Try another search or clear your filters. Sample locations are regional placeholders, not assigned local areas.")).toBeVisible();
    await page.getByRole("button", { name: "Clear Filters", exact: true }).last().click();
    await search.fill("NO-MATCH");
    await expect(results).toHaveText("Showing 0 of 3 sample contributions");
    await page.getByRole("button", { name: "Clear Filters", exact: true }).last().click();
    await expect(page.getByRole("button", { name: "All", exact: true })).toHaveAttribute("aria-pressed", "true");
    await expect(page.getByRole("combobox", { name: "Area filter" })).toHaveValue("all");
    await expect(page.getByRole("combobox", { name: "Status filter" })).toHaveValue("All");
  });
}

test("disconnected search never suggests the live queue is empty or populated", async ({ page }) => {
  await page.goto(route);
  await page.getByRole("searchbox", { name: "Search contributions" }).fill("food");
  await page.getByRole("button", { name: "Culture", exact: true }).click();
  await page.getByRole("combobox", { name: "Status filter" }).selectOption("Approved");
  await expect(page.getByRole("status", { name: "Queue results" })).toHaveText("Queue disconnected · Count unavailable");
  await expect(page.getByText("No live review queue is connected.", { exact: true })).toBeVisible();
  await expect(page.getByRole("heading", { name: "No matching sample contributions" })).toHaveCount(0);
});

test("keyboard menu, sample review links and activity navigation work without broken routes", async ({ page }) => {
  await page.goto(preview);
  const toggle = page.getByRole("button", { name: "Open workspace menu" });
  await toggle.focus();
  await toggle.press("Enter");
  await menu(page).getByRole("link", { name: "Review Queue", exact: true }).press("Escape");
  await expect(menu(page, false)).toBeHidden();
  await expect(toggle).toBeFocused();
  await toggle.press("Enter");
  const recordsLink = menu(page).getByRole("link", { name: "Heritage Records", exact: true });
  await recordsLink.focus();
  await recordsLink.press("Enter");
  await expect(page).toHaveURL("/admin/heritage-records");
  await page.goto(preview);
  await toggle.press("Enter");
  const activity = menu(page).getByRole("link", { name: "Activity & Audit", exact: true });
  await activity.focus();
  await expect(activity).toHaveCSS("outline-style", "solid");
  await activity.press("Enter");
  await expect(page).toHaveURL("/admin/activity-audit");
  await page.goto(preview);
  for (const title of titles) {
    const action = page.getByRole("link", { name: `Review Contribution: ${title}`, exact: true });
    await expect(action).toHaveAttribute("aria-describedby", "queue-preview-notice");
    await action.focus();
    await action.press("Enter");
    await expect(page.getByRole("heading", { name: "Submission Review", exact: true })).toBeVisible();
    await expect(page.getByRole("heading", { name: title, exact: true })).toBeVisible();
    await page.getByRole("link", { name: "Back to Review Queue", exact: true }).click();
    await expect(page).toHaveURL(preview);
  }
  await expect(page.getByRole("button", { name: /^(approve|reject|publish|delete|assign)(\s|$)/i })).toHaveCount(0);
  await page.reload();
  await expect(page.getByRole("status", { name: "Workspace feedback" })).toHaveText("");
  await expect(toggle).toHaveAttribute("aria-expanded", "false");
});

test("does not transmit changes, read citizen drafts or modify storage and permissions", async ({ page }) => {
  await page.addInitScript(() => {
    localStorage.setItem("digital-heritage-contribution-draft-v1", '{"private":"DO NOT DISPLAY THIS DRAFT"}');
    localStorage.setItem("digital-heritage-saved-heritage-v1", '{"version":1,"ids":["prithimpasha-zamindar-bari"]}');
    sessionStorage.setItem("permission-sentinel", "no-access");
  });
  const writes: string[] = [];
  page.on("request", (request) => { if (request.method() !== "GET") writes.push(request.url()); });
  await page.goto(preview);
  const before = await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }));
  await page.getByRole("searchbox", { name: "Search contributions" }).fill("food");
  await page.getByRole("link", { name: `Review Contribution: ${titles[1]}`, exact: true }).click();
  await page.getByRole("link", { name: "Back to Review Queue", exact: true }).click();
  await page.getByRole("button", { name: "Clear Filters", exact: true }).click();
  await page.getByRole("link", { name: "Back to disconnected queue" }).click();
  await page.getByRole("link", { name: "View illustrative samples" }).click();
  expect(await page.locator("body").innerText()).not.toContain("DO NOT DISPLAY THIS DRAFT");
  expect(await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }))).toEqual(before);
  expect(writes).toEqual([]);
});

test("works when browser storage is blocked", async ({ page }) => {
  const errors: string[] = [];
  page.on("pageerror", (error) => errors.push(error.message));
  await page.addInitScript(() => {
    Storage.prototype.getItem = function () { throw new DOMException("Blocked", "SecurityError"); };
    Storage.prototype.setItem = function () { throw new DOMException("Blocked", "SecurityError"); };
  });
  await page.goto(preview);
  await page.getByRole("button", { name: "Food", exact: true }).click();
  await expect(page.getByRole("status", { name: "Queue results" })).toHaveText("Showing 1 of 3 sample contributions");
  await page.getByRole("link", { name: `Review Contribution: ${titles[1]}`, exact: true }).click();
  expect(errors).toEqual([]);
});

for (const width of [320, 390, 540, 820, 1024, 1280, 1600]) {
  test(`fits ${width}px with mobile cards/desktop table, safe header and touch targets`, async ({ page }) => {
    const height = width === 820 ? 1180 : width >= 1024 ? 900 : 844;
    await page.setViewportSize({ width, height });
    for (const url of [route, preview]) {
      await page.goto(url);
      await page.evaluate(() => document.fonts.ready);
      const header = (await page.locator("header").boundingBox())!;
      const hero = (await page.getByRole("region", { name: "Review Queue", exact: true }).boundingBox())!;
      expect(hero.y).toBeGreaterThanOrEqual(header.y + header.height + 10);
      expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
      if (width === 390) {
        const pills = await page.getByRole("group", { name: "Pillar filter" }).getByRole("button").all();
        const rowY = (await pills[0].boundingBox())!.y;
        for (const pill of pills) expect((await pill.boundingBox())!.y).toBe(rowY);
      }
      if (width >= 1024) {
        await expect(menu(page, true).getByRole("link", { name: "Review Queue", exact: true })).toHaveAttribute("aria-current", "page");
        await expect(page.getByRole("button", { name: "Open workspace menu" })).toBeHidden();
      } else {
        await expect(page.getByRole("button", { name: "Open workspace menu" })).toBeVisible();
      }
      if (url === preview) {
        if (width >= 1024) {
          await expect(page.getByRole("table")).toBeVisible();
          await expect(page.getByRole("columnheader")).toHaveText(["Contribution title", "Pillar", "Location", "Status", "Action"]);
        } else {
          await expect(page.getByRole("table")).toBeHidden();
          await expect(page.getByRole("article")).toHaveCount(3);
        }
      }
      for (const control of await page.locator("main button, main a, main input, main select").all()) {
        if (!(await control.isVisible())) continue;
        expect((await control.boundingBox())!.height).toBeGreaterThanOrEqual(48);
        expect(await control.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
      }
      await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
      const credits = (await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox())!;
      expect(credits.y + credits.height).toBeLessThanOrEqual(height);
    }
  });
}

for (const width of [320, 1280]) for (const factor of [1.3, 2]) {
  test(`${width}px supports ${factor * 100}% actual text enlargement without clipping`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    await page.goto(preview);
    await page.evaluate(() => document.fonts.ready);
    await page.evaluate((scale) => {
      const nodes = Array.from(document.querySelectorAll<HTMLElement>("[data-review-queue-screen] *, body > footer *")).filter((element) => element.tagName === "SELECT" || Array.from(element.childNodes).some((node) => node.nodeType === Node.TEXT_NODE && node.textContent?.trim()));
      const sizes = nodes.map((element) => ({ element, size: parseFloat(getComputedStyle(element).fontSize), line: parseFloat(getComputedStyle(element).lineHeight) }));
      for (const { element, size, line } of sizes) {
        element.style.fontSize = `${size * scale}px`;
        if (Number.isFinite(line)) element.style.lineHeight = `${line * scale}px`;
      }
    }, factor);
    expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
    for (const node of await page.locator("main h1, main h2, main h3, main p, main li, main button, main a, main td, main th").all()) {
      if (!(await node.isVisible())) continue;
      expect(await node.evaluate((element) => element.scrollWidth - element.clientWidth), await node.textContent() ?? "").toBeLessThanOrEqual(1);
    }
    await page.getByRole("link", { name: `Review Contribution: ${titles[0]}`, exact: true }).click();
    await expect(page.getByRole("heading", { name: "Submission Review", exact: true })).toBeVisible();
    await page.getByRole("link", { name: "Back to Review Queue", exact: true }).click();
    if (width < 1024) await page.getByRole("button", { name: "Open workspace menu" }).click();
    await menu(page, width >= 1024).getByRole("link", { name: "Activity & Audit", exact: true }).click();
    await expect(page).toHaveURL("/admin/activity-audit");
    await expect(page.getByRole("heading", { name: "Activity logging not connected" })).toBeVisible();
  });
}

test("keyboard skip link focuses content and citizen return is a real destination", async ({ page }) => {
  await page.goto(route);
  const skip = page.getByRole("link", { name: "Skip to review queue content" });
  await skip.focus();
  await skip.press("Enter");
  await expect(page.locator("main")).toBeFocused();
  await page.getByRole("link", { name: "Back to Citizen App", exact: true }).click();
  await expect(page).toHaveURL("/");
});
