import { expect, test } from "./fixtures";

const draftKey = "digital-heritage-contribution-draft-v1";
const actualDraft = {
  pillar: "culture",
  title: "My actual local heritage draft",
  location: "sreemangal",
  landmark: "Local community courtyard",
  description: "A draft description, not a reviewed submission.",
  hasTraditionBearer: false,
  traditionBearer: "",
};

test.describe("Submission Status pilot and illustrative workflow", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
  });

  test("defaults to the truthful pilot state, uses local branding and enables zoom", async ({ page }) => {
    await page.goto("/submission-status");
    await expect(page).toHaveTitle("Submission Status | Digital Heritage Ecosystem");
    await expect(page.getByRole("heading", { name: "Submission Status", exact: true })).toBeVisible();
    await expect(page.getByText("জমাদানের অবস্থা", { exact: true })).toHaveAttribute("lang", "bn");
    await expect(page.getByRole("tab", { name: /Tracking Not Connected/ })).toHaveAttribute("aria-selected", "true");
    await expect(page.getByRole("heading", { name: "Submission tracking is coming later" })).toBeVisible();
    await expect(page.getByText("Pilot mode: submission tracking is not connected. Drafts are saved on this device.")).toBeVisible();
    await expect(page.getByRole("heading", { name: "Example heritage contribution" })).toBeHidden();
    await expect(page.getByRole("heading", { name: "Review Journey" })).toBeHidden();
    expect(await page.evaluate((key) => localStorage.getItem(key), draftKey)).toBeNull();
    const viewport = await page.locator('meta[name="viewport"]').getAttribute("content");
    expect(viewport).not.toMatch(/user-scalable=no|maximum-scale=1/);
    const logo = page.getByAltText("Digital Heritage Ecosystem emblem");
    await expect.poll(() => logo.evaluate((element: HTMLImageElement) => element.complete && element.naturalWidth > 0 && new URL(element.currentSrc).origin === location.origin)).toBe(true);
    expect(await page.locator("body").innerText()).not.toMatch(/Example heritage contribution|Under Review — Preview|Secure Archive|No remote telemetry|Directorate|workshops|v0\.4\.1/);
  });

  test("is discoverable from My Submissions and preserves the actual draft and zero submissions", async ({ page }) => {
    await page.goto("/my-submissions");
    const raw = JSON.stringify(actualDraft);
    await page.evaluate(({ key, raw }) => {
      localStorage.setItem(key, raw);
      window.dispatchEvent(new StorageEvent("storage", { key }));
    }, { key: draftKey, raw });
    await expect(page.getByRole("heading", { name: actualDraft.title })).toBeVisible();
    await page.getByRole("tab", { name: "Submissions (0)" }).click();
    await page.getByRole("link", { name: "View Submission Status", exact: true }).click();
    await expect(page).toHaveURL(/\/submission-status$/);
    await page.getByRole("tab", { name: /Workflow Preview/ }).click();
    await expect(page.getByRole("heading", { name: "Example heritage contribution" })).toBeVisible();
    await expect(page.getByText(actualDraft.title, { exact: true })).toHaveCount(0);
    expect(await page.evaluate((key) => localStorage.getItem(key), draftKey)).toBe(raw);
    await page.getByRole("link", { name: "Back to My Drafts", exact: true }).click();
    await expect(page).toHaveURL(/\/my-submissions$/);
    await expect(page.getByRole("heading", { name: actualDraft.title })).toBeVisible();
    await expect(page.getByRole("tab", { name: "Drafts (1)" })).toHaveAttribute("aria-selected", "true");
    await expect(page.getByRole("tab", { name: "Submissions (0)" })).toBeVisible();
    expect(await page.evaluate((key) => localStorage.getItem(key), draftKey)).toBe(raw);
  });

  test("clearly labels every example and keeps alternatives separate from publication", async ({ page }) => {
    await page.goto("/submission-status");
    await page.getByRole("tab", { name: /Workflow Preview/ }).click();
    const panel = page.getByRole("tabpanel", { name: /Workflow Preview/ });
    await expect(panel).toHaveAttribute("data-content-status", "NON_AUTHORITATIVE_PROTOTYPE");
    await expect(panel).toHaveAttribute("data-preview-purpose", "ILLUSTRATIVE_WORKFLOW_ONLY");
    await expect(page.getByRole("heading", { name: "Workflow Preview — Example Only" })).toBeVisible();
    await expect(page.getByText("This is a design preview, not a real submission or review decision.")).toBeVisible();
    await expect(page.getByText("Under Review — Preview", { exact: true })).toBeVisible();
    const stages = page.getByRole("list", { name: "Illustrative review stages" });
    await expect(stages.getByRole("listitem")).toHaveCount(3);
    await expect(stages.getByRole("heading")).toHaveText(["1. Draft", "2. Submitted", "3. Under Review"]);
    await expect(stages.getByText("Completed in example", { exact: true })).toHaveCount(2);
    await expect(stages.getByText("Current in example")).toBeVisible();
    const alternatives = page.getByRole("list", { name: "Alternative review outcomes" });
    await expect(alternatives.getByRole("listitem")).toHaveCount(3);
    await expect(alternatives.getByRole("heading")).toHaveText(["Changes Requested", "Approved", "Rejected"]);
    await expect(page.getByText(/alternative outcomes of a review, not consecutive completed stages/)).toBeVisible();
    await expect(page.getByText("Only if approved", { exact: true })).toBeVisible();
    await expect(page.getByText("Approval does not automatically publish a record. Public visibility requires a separate authorized decision.")).toBeVisible();
    await expect(page.getByText("Reviewer feedback is not connected in this pilot.")).toBeVisible();
    await expect(page.getByRole("button", { name: /^(Approve|Reject|Verify|Publish|Submit)$/ })).toHaveCount(0);
    expect(await page.locator("body").innerText()).not.toMatch(/ARCHIVE REF|PREVIEW-RECORD|Transmitted|archival gateway|National Vault|academic baseline|provincial|Secure Archive|No remote telemetry|Directorate|workshops|v0\.4\.1/);
  });

  test("supports keyboard-only tabs, a visible focus outline, and resetting to pilot after reload", async ({ page }) => {
    await page.goto("/submission-status");
    const pilot = page.getByRole("tab", { name: /Tracking Not Connected/ });
    const preview = page.getByRole("tab", { name: /Workflow Preview/ });
    await pilot.focus();
    await pilot.press("ArrowRight");
    await expect(preview).toBeFocused();
    await expect(preview).toHaveAttribute("aria-selected", "true");
    await expect(pilot).toHaveAttribute("tabindex", "-1");
    await expect(preview).toHaveAttribute("tabindex", "0");
    await expect(preview).toHaveCSS("outline-style", "solid");
    await expect(preview).toHaveCSS("outline-width", "3px");
    await preview.press("Home");
    await expect(pilot).toBeFocused();
    await pilot.press("End");
    await expect(preview).toBeFocused();
    await preview.press("ArrowLeft");
    await expect(pilot).toBeFocused();
    await pilot.press("ArrowLeft");
    await expect(preview).toBeFocused();
    await page.reload();
    await expect(pilot).toHaveAttribute("aria-selected", "true");
    await expect(page.getByRole("heading", { name: "Example heritage contribution" })).toBeHidden();
  });

  test("uses deterministic return links even when opened directly, and opens Add", async ({ page }) => {
    await page.goto("/submission-status");
    await page.getByRole("link", { name: "Back to My Submissions", exact: true }).click();
    await expect(page).toHaveURL(/\/my-submissions$/);
    await page.goto("/submission-status");
    await page.getByRole("link", { name: "View My Drafts", exact: true }).click();
    await expect(page).toHaveURL(/\/my-submissions$/);
    await page.goto("/submission-status");
    await page.getByRole("link", { name: "Add Heritage", exact: true }).click();
    await expect(page).toHaveURL(/\/add$/);
    await expect(page.getByRole("heading", { name: /Contribute Heritage/ })).toBeVisible();
  });

  test("keeps Add active, preserves the five navigation items, defers Map and opens Profile", async ({ page }) => {
    await page.goto("/submission-status");
    const nav = page.getByRole("navigation", { name: "Mobile primary" });
    await expect(nav.getByRole("link")).toHaveCount(4);
    await expect(nav.getByRole("button")).toHaveCount(1);
    await expect(nav.getByRole("link", { name: "Add", exact: true })).toHaveAttribute("aria-current", "page");
    await nav.getByRole("button", { name: "Map", exact: true }).click();
    await expect(page.getByRole("status")).toHaveText("Map will be available in a later build step.");
    await expect(page).toHaveURL(/\/submission-status$/);
    await page.getByRole("link", { name: "Open profile" }).click();
    await expect(page).toHaveURL(/\/profile$/);
    await expect(page.getByRole("heading", { name: "Account not connected" })).toBeVisible();
    await nav.getByRole("link", { name: "Registry", exact: true }).click();
    await expect(page).toHaveURL(/\/registry$/);
  });

  test("does not send submissions, store the preview, or fail when device storage is blocked", async ({ page }) => {
    const posts: string[] = [];
    const errors: string[] = [];
    page.on("request", (request) => { if (request.method() === "POST") posts.push(request.url()); });
    page.on("pageerror", (error) => errors.push(error.message));
    await page.addInitScript(() => {
      Storage.prototype.getItem = function () { throw new DOMException("Storage blocked", "SecurityError"); };
      Storage.prototype.setItem = function () { throw new DOMException("Storage blocked", "SecurityError"); };
    });
    await page.goto("/submission-status");
    await page.getByRole("tab", { name: /Workflow Preview/ }).click();
    await expect(page.getByRole("heading", { name: "Review Journey" })).toBeVisible();
    await page.getByRole("tab", { name: /Tracking Not Connected/ }).click();
    await expect(page.getByRole("heading", { name: "Submission tracking is coming later" })).toBeVisible();
    expect(posts).toEqual([]);
    expect(errors).toEqual([]);
  });

  for (const width of [320, 390, 540, 820, 1280]) {
    test(`fits both states at ${width}px with unobscured actions and responsive navigation`, async ({ page }) => {
      await page.setViewportSize({ width, height: width === 540 ? 870 : width === 820 ? 1180 : width >= 768 ? 900 : 844 });
      await page.goto("/submission-status");
      await page.evaluate(() => document.fonts.ready);
      const header = await page.locator("header").boundingBox();
      const tabs = await page.getByRole("tablist").boundingBox();
      expect(tabs!.y).toBeGreaterThanOrEqual(header!.y + header!.height);
      const nav = page.getByRole("navigation", { name: "Mobile primary" });
      for (const tab of [/Tracking Not Connected/, /Workflow Preview/]) {
        await page.getByRole("tab", { name: tab }).click();
        expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
        const panel = page.getByRole("tabpanel");
        expect(await panel.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
        const action = panel.getByRole("link").last();
        await action.evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
        const actionBox = await action.boundingBox();
        expect(actionBox!.height).toBeGreaterThanOrEqual(48);
        if (width < 768) {
          await expect(nav).toBeVisible();
          const navBox = await nav.boundingBox();
          expect(actionBox!.y + actionBox!.height).toBeLessThanOrEqual(navBox!.y);
          await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
          const credits = await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox();
          expect(credits!.y + credits!.height).toBeLessThanOrEqual(navBox!.y);
        } else {
          await expect(nav).toBeHidden();
          await expect(page.getByRole("navigation", { name: "Primary" }).getByRole("link", { name: "Add", exact: true })).toHaveAttribute("aria-current", "page");
        }
        await page.evaluate(() => window.scrollTo({ top: 0, behavior: "instant" }));
      }
      for (const tab of await page.getByRole("tab").all()) expect((await tab.boundingBox())!.height).toBeGreaterThanOrEqual(48);
    });
  }

  for (const scale of [1.3, 2]) {
    test(`keeps ${Math.round(scale * 100)}% enlarged text readable at 320px`, async ({ page }) => {
      await page.setViewportSize({ width: 320, height: 844 });
      await page.goto("/submission-status");
      await page.evaluate(() => document.fonts.ready);
      // Enlarge actual computed text sizes (including px-based utility text),
      // rather than only changing rem units while leaving the text unchanged.
      await page.evaluate((factor) => {
        const nodes = Array.from(document.querySelectorAll<HTMLElement>("[data-submission-status-screen] *"))
          .filter((element) => Array.from(element.childNodes).some((node) => node.nodeType === Node.TEXT_NODE && node.textContent?.trim()));
        const sizes = nodes.map((element) => ({ element, size: parseFloat(getComputedStyle(element).fontSize), line: parseFloat(getComputedStyle(element).lineHeight) }));
        for (const { element, size, line } of sizes) {
          element.style.fontSize = `${size * factor}px`;
          if (Number.isFinite(line)) element.style.lineHeight = `${line * factor}px`;
        }
      }, scale);
      for (const tab of [/Tracking Not Connected/, /Workflow Preview/]) {
        await page.getByRole("tab", { name: tab }).click();
        expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
        const panel = page.getByRole("tabpanel");
        expect(await panel.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
        await expect(panel.getByRole("link").last()).toBeVisible();
        const nav = page.getByRole("navigation", { name: "Mobile primary" });
        for (const control of await nav.locator("a, button").all()) {
          const label = control.locator("span").last();
          const [controlBox, labelBox] = await Promise.all([control.boundingBox(), label.boundingBox()]);
          expect(labelBox!.x).toBeGreaterThanOrEqual(controlBox!.x);
          expect(labelBox!.x + labelBox!.width).toBeLessThanOrEqual(controlBox!.x + controlBox!.width);
          expect(await label.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
        }
        await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
        const [creditsBox, navBox] = await Promise.all([page.getByRole("link", { name: "Image credits & media rights" }).boundingBox(), nav.boundingBox()]);
        expect(creditsBox!.y + creditsBox!.height).toBeLessThanOrEqual(navBox!.y);
        await page.evaluate(() => window.scrollTo({ top: 0, behavior: "instant" }));
      }
    });
  }
});
