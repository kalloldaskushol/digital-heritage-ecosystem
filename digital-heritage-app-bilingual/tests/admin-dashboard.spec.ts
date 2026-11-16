import { expect, test } from "./fixtures";

const path = "/admin";
const navLabels = ["Dashboard", "Review Queue", "Heritage Records", "Media Library", "Verification Manager", "Status Manager", "Tags Manager", "Activity & Audit"];
const draftKey = "digital-heritage-contribution-draft-v1";
const savedKey = "digital-heritage-saved-heritage-v1";

test.describe("Disconnected Admin Dashboard", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
  });

  test("opens from Profile by keyboard as a preview, not as an access grant", async ({ page }) => {
    await page.goto("/profile");
    const entry = page.getByRole("link", { name: "Admin Workspace Preview", exact: true });
    await expect(entry).toHaveAttribute("href", path);
    await expect(entry).toHaveAttribute("aria-describedby", "profile-admin-preview-note");
    await entry.focus();
    await expect(entry).toHaveCSS("outline-style", "solid");
    await entry.press("Enter");
    await expect(page).toHaveURL(path);
    await expect(page).toHaveTitle("Admin Dashboard | Digital Heritage Ecosystem");
    await expect(page.getByRole("heading", { name: "Admin Dashboard", exact: true })).toBeVisible();
    await expect(page.locator('main [lang="bn"]')).toHaveText("প্রশাসনিক ড্যাশবোর্ড");
    await expect(page.getByText("No scope assigned", { exact: true })).toBeVisible();
    await expect(page.getByText("Viewing this dashboard does not grant administrative control or permissions.")).toBeVisible();
    await expect(page.getByRole("link", { name: "Back to Citizen App", exact: true })).toBeVisible();
    await page.getByRole("link", { name: "Back to Citizen App", exact: true }).click();
    await expect(page).toHaveURL("/");
  });

  test("renders the supplied content hierarchy with unavailable counts and no invented identity, legal or live-data claims", async ({ page }) => {
    await page.goto(path);
    await expect(page.locator("main h1, main h2")).toHaveText(["Admin Dashboard", "Administration not connected", "Geographic Scope", "Overview", "Contribution Review", "Workspace Tools", "Review Workflow Guidance", "Recent Activity"]);
    await expect(page.getByRole("region", { name: "Overview" }).locator("dt")).toHaveText(["Contributions Awaiting Review", "Records Needing Updates", "Published Records", "Restricted Records"]);
    await expect(page.getByRole("region", { name: "Overview" }).locator("dd")).toHaveText(["—", "—", "—", "—"]);
    await expect(page.getByRole("region", { name: "Overview" }).getByText("Not connected", { exact: true })).toHaveCount(5);
    await expect(page.getByText("No live review queue is connected.", { exact: true })).toBeVisible();
    await expect(page.getByText("Activity logging is not connected.", { exact: true })).toBeVisible();
    expect(await page.locator("body").innerText()).not.toMatch(/SESSION #|01-SYL|ARCHIVAL DESK|Custodial|Government of Bangladesh|Directorate|Statutory|Constitutional|0 PENDING|perimeter bound|Logout|Sign Out|Verified Admin|Access Level/i);
    await expect(page.locator("form, input, time")).toHaveCount(0);
    await expect(page.getByRole("navigation", { name: "Mobile primary" })).toHaveCount(0);
    await expect(page.getByRole("button", { name: /^(approve|publish|assign|delete)(\s|$)/i })).toHaveCount(0);
    await expect(page.locator('[role="progressbar"]')).toHaveCount(0);
    await expect(page.getByRole("list", { name: "Planned review and publication workflow" }).locator("li")).toHaveText(["1Submission", "2Review", "3Verification", "4Publication"]);
    for (const text of ["Submission does not mean publication.", "Verification and publication are separate decisions.", "Sensitive cultural information may require restricted visibility.", "Administrators operate only within assigned permissions."]) await expect(page.getByText(text, { exact: true })).toBeVisible();
    expect(await page.locator('meta[name="viewport"]').getAttribute("content")).not.toMatch(/maximum-scale=1|user-scalable=no/);
    await expect(page.getByRole("link", { name: "Image credits & media rights" })).toHaveAttribute("href", "/image-credits");
    const logos = page.getByRole("img");
    await expect(logos).toHaveCount(1);
    expect(await logos.first().evaluate((node: HTMLImageElement) => node.complete && node.naturalWidth > 0 && new URL(node.currentSrc).origin === location.origin)).toBe(true);
  });

  test("opens/closes the mobile disclosure by keyboard and restores focus on Escape or same-page navigation", async ({ page }) => {
    await page.goto(path);
    const toggle = page.getByRole("button", { name: "Open workspace menu", exact: true });
    const menu = page.getByRole("navigation", { name: "Mobile workspace", includeHidden: true });
    await expect(toggle).toHaveAttribute("aria-expanded", "false");
    await expect(toggle).toHaveAttribute("aria-controls", "admin-mobile-menu");
    await expect(menu).toBeHidden();
    await toggle.focus();
    await toggle.press("Enter");
    await expect(page.getByRole("button", { name: "Close workspace menu" })).toHaveAttribute("aria-expanded", "true");
    await expect(menu).toBeVisible();
    await expect(menu.locator("a, button")).toHaveText(navLabels);
    await expect(menu.getByRole("link", { name: "Dashboard", exact: true })).toHaveAttribute("aria-current", "page");
    await expect(menu.locator('[aria-current="page"]')).toHaveCount(1);
    await menu.getByRole("link", { name: "Review Queue", exact: true }).focus();
    await menu.getByRole("link", { name: "Review Queue", exact: true }).press("Escape");
    await expect(menu).toBeHidden();
    await expect(toggle).toBeFocused();
    await toggle.press("Space");
    await menu.getByRole("link", { name: "Activity & Audit", exact: true }).focus();
    await page.keyboard.press("Escape");
    await expect(menu).toBeHidden();
    await expect(toggle).toBeFocused();
    await expect(page.getByRole("status", { name: "Workspace feedback" })).toHaveText("");
    await expect(page).toHaveURL(path);
    await toggle.click();
    await menu.getByRole("link", { name: "Dashboard", exact: true }).click();
    await expect(menu).toBeHidden();
  });

  for (const desktop of [false, true]) {
    test(`keeps every ${desktop ? "desktop" : "mobile"} navigation and tool action local without broken routes`, async ({ page }) => {
      if (desktop) await page.setViewportSize({ width: 1280, height: 900 });
      await page.goto(path);
      const menu = page.getByRole("navigation", { name: desktop ? "Administrative workspace" : "Mobile workspace" });
      if (!desktop) {
        const toggle = page.getByRole("button", { name: "Open workspace menu" });
        await toggle.focus();
        await toggle.press("Enter");
      }
      const activityLink = menu.getByRole("link", { name: "Activity & Audit", exact: true });
      await expect(activityLink).toHaveAttribute("href", "/admin/activity-audit");
      await activityLink.focus();
      await expect(activityLink).toHaveCSS("outline-style", "solid");
      await activityLink.press("Enter");
      await expect(page).toHaveURL("/admin/activity-audit");
      await page.goto(path);
      await expect(page.getByRole("link", { name: "Open Review Queue", exact: true })).toHaveAttribute("href", "/admin/review-queue");
      const tools = page.getByRole("region", { name: "Workspace Tools" });
      await expect(tools.getByRole("link", { name: /^Review Contributions/ })).toHaveAttribute("href", "/admin/review-queue");
      await expect(tools.getByRole("link", { name: /^Maintain Heritage Records/ })).toHaveAttribute("href", "/admin/heritage-records");
      await expect(tools.getByRole("link", { name: /^Review Media/ })).toHaveAttribute("href", "/admin/media-library");
      await expect(tools.getByRole("link", { name: /^Activity & Audit/ })).toHaveAttribute("href", "/admin/activity-audit");
      await expect(page.getByText("No scope assigned", { exact: true })).toBeVisible();
    });
  }

  test("does not transmit changes or touch drafts, bookmarks, accounts or permissions", async ({ page }) => {
    await page.addInitScript(({ draftKey, savedKey }) => {
      localStorage.setItem(draftKey, "{corrupt draft untouched");
      localStorage.setItem(savedKey, '{"version":1,"ids":["prithimpasha-zamindar-bari"]}');
    }, { draftKey, savedKey });
    const writes: string[] = [];
    page.on("request", (request) => { if (request.method() !== "GET") writes.push(request.url()); });
    await page.goto(path);
    const before = await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }));
    await page.getByRole("link", { name: /^Maintain Heritage Records/ }).click();
    await expect(page).toHaveURL("/admin/heritage-records");
    await page.goto(path);
    await page.getByRole("button", { name: "Open workspace menu" }).click();
    await page.getByRole("navigation", { name: "Mobile workspace" }).getByRole("link", { name: "Activity & Audit", exact: true }).click();
    await expect(page).toHaveURL("/admin/activity-audit");
    expect(await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }))).toEqual(before);
    expect(writes).toEqual([]);
    await page.goto(path);
    await page.reload();
    await expect(page.getByRole("status", { name: "Workspace feedback" })).toHaveText("");
    await expect(page.getByRole("button", { name: "Open workspace menu" })).toHaveAttribute("aria-expanded", "false");
    await expect(page.getByText("No scope assigned", { exact: true })).toBeVisible();
  });

  test("works with blocked browser storage and keeps no draft information in the admin preview", async ({ page }) => {
    const errors: string[] = [];
    page.on("pageerror", (error) => errors.push(error.message));
    await page.addInitScript(() => {
      Storage.prototype.getItem = function () { throw new DOMException("Blocked", "SecurityError"); };
      Storage.prototype.setItem = function () { throw new DOMException("Blocked", "SecurityError"); };
    });
    await page.goto(path);
    await page.getByRole("link", { name: "Open Review Queue", exact: true }).click();
    await expect(page).toHaveURL("/admin/review-queue");
    await expect(page.getByText("No live review queue is connected.", { exact: true })).toBeVisible();
    expect(errors).toEqual([]);
  });

  for (const width of [320, 390, 540, 820, 1024, 1280, 1600]) {
    test(`fits ${width}px with the supplied responsive columns and readable unclipped tools`, async ({ page }) => {
      await page.setViewportSize({ width, height: width === 540 ? 870 : width === 820 ? 1180 : width >= 1024 ? 900 : 844 });
      await page.goto(path);
      await page.evaluate(() => document.fonts.ready);
      const [header, intro] = await Promise.all([page.locator("header").boundingBox(), page.getByRole("region", { name: "Admin Dashboard", exact: true }).boundingBox()]);
      expect(intro!.y).toBeGreaterThanOrEqual(header!.y + header!.height + 10);
      expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
      const [scope, review, tools, activity] = await Promise.all([page.getByRole("region", { name: "Geographic Scope" }).boundingBox(), page.getByRole("region", { name: "Contribution Review" }).boundingBox(), page.getByRole("region", { name: "Workspace Tools" }).boundingBox(), page.getByRole("region", { name: "Recent Activity" }).boundingBox()]);
      if (width >= 1024) {
        await expect(page.getByRole("navigation", { name: "Administrative workspace" })).toBeVisible();
        await expect(page.getByRole("button", { name: "Open workspace menu" })).toBeHidden();
        expect(Math.abs(scope!.y - tools!.y)).toBeLessThanOrEqual(1);
        expect(tools!.x).toBeGreaterThan(scope!.x + scope!.width);
        expect(activity!.y).toBeGreaterThan(review!.y + review!.height);
        const sidebar = await page.getByRole("complementary", { name: "Workspace sidebar" }).boundingBox();
        expect(header!.x).toBeGreaterThanOrEqual(sidebar!.x + sidebar!.width);
        if (width > 1440) expect(sidebar!.x).toBe((width - 1440) / 2);
      } else {
        await expect(page.getByRole("navigation", { name: "Administrative workspace" })).toBeHidden();
        await expect(page.getByRole("button", { name: "Open workspace menu" })).toBeVisible();
        expect(tools!.y).toBeGreaterThan(review!.y + review!.height);
        await page.getByRole("button", { name: "Open workspace menu" }).click();
        for (const button of await page.getByRole("navigation", { name: "Mobile workspace" }).locator("a, button").all()) expect((await button.boundingBox())!.height).toBeGreaterThanOrEqual(48);
        await page.getByRole("button", { name: "Close workspace menu" }).click();
      }
      for (const control of await page.locator("main button").all()) {
        expect((await control.boundingBox())!.height).toBeGreaterThanOrEqual(48);
        expect(await control.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
        await expect(control.locator("span").last()).not.toHaveCSS("text-overflow", "ellipsis");
      }
      const button = page.getByRole("link", { name: "Open Review Queue", exact: true });
      await button.evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
      expect((await button.boundingBox())!.y).toBeGreaterThanOrEqual((await page.locator("header").boundingBox())!.y + (await page.locator("header").boundingBox())!.height);
      await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
      const credits = await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox();
      expect(credits!.y + credits!.height).toBeLessThanOrEqual(page.viewportSize()!.height);
    });
  }

  for (const width of [320, 1280]) for (const factor of [1.3, 2]) {
    test(`supports ${Math.round(factor * 100)}% actual text enlargement at ${width}px including navigation and long descriptions`, async ({ page }) => {
      const height = width >= 1024 ? 900 : 844;
      await page.setViewportSize({ width, height });
      await page.goto(path);
      await page.evaluate((scale) => {
        const nodes = Array.from(document.querySelectorAll<HTMLElement>("[data-admin-dashboard-screen] *, body > footer *"))
          .filter((element) => Array.from(element.childNodes).some((node) => node.nodeType === Node.TEXT_NODE && node.textContent?.trim()));
        const sizes = nodes.map((element) => ({ element, size: parseFloat(getComputedStyle(element).fontSize), line: parseFloat(getComputedStyle(element).lineHeight) }));
        for (const { element, size, line } of sizes) {
          element.style.fontSize = `${size * scale}px`;
          if (Number.isFinite(line)) element.style.lineHeight = `${line * scale}px`;
        }
      }, factor);
      if (width < 1024) await page.getByRole("button", { name: "Open workspace menu" }).click();
      const menu = page.getByRole("navigation", { name: width < 1024 ? "Mobile workspace" : "Administrative workspace" });
      for (const element of await menu.locator("a, button").all()) expect(await element.evaluate((node) => node.scrollWidth - node.clientWidth)).toBeLessThanOrEqual(1);
      await expect(menu.getByRole("link", { name: "Activity & Audit", exact: true })).toHaveAttribute("href", "/admin/activity-audit");
      if (width < 1024) await page.getByRole("button", { name: "Close workspace menu" }).click();
      expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
      for (const element of await page.locator("main h1, main h2, main p, main li, main dt, main button").all()) expect(await element.evaluate((node) => node.scrollWidth - node.clientWidth), (await element.textContent()) ?? "").toBeLessThanOrEqual(1);
      await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
      const credits = await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox();
      expect(credits!.y + credits!.height).toBeLessThanOrEqual(height);
    });
  }

  test("provides a keyboard skip link and a real citizen-profile destination on desktop", async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 900 });
    await page.goto(path);
    const skip = page.getByRole("link", { name: "Skip to dashboard content", exact: true });
    await skip.focus();
    await expect(skip).toBeVisible();
    await skip.press("Enter");
    await expect(page.locator("main")).toBeFocused();
    await page.getByRole("link", { name: "Open citizen profile", exact: true }).click();
    await expect(page).toHaveURL(/\/profile$/);
    await expect(page.getByRole("heading", { name: "Account not connected" })).toBeVisible();
  });
});
