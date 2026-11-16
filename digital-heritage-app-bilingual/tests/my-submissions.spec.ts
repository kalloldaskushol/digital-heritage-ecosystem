import { expect, test, chooseEnglish, type Page } from "./fixtures";
import { CONTRIBUTION_DRAFT_KEY, decodeContributionDraft } from "../src/lib/contribution-draft";
import { type ContributionDraft } from "../src/lib/heritage-data";

const savedDraft: ContributionDraft = {
  pillar: "culture",
  title: "আমাদের ধামাইল · Community field note",
  location: "sreemangal",
  landmark: "A community courtyard",
  description: "A locally recorded song and dance.\nDetails still need community review.",
  hasTraditionBearer: true,
  traditionBearer: "A consenting local narrator",
};

async function seedDraft(page: Page, draft = savedDraft) {
  await page.goto("/my-submissions");
  await page.evaluate(({ key, draft }) => {
    localStorage.setItem(key, JSON.stringify(draft));
    window.dispatchEvent(new StorageEvent("storage", { key }));
  }, { key: CONTRIBUTION_DRAFT_KEY, draft });
  await expect(page.getByRole("heading", { name: draft.title, exact: true })).toBeVisible();
}

test.describe("Local contribution draft contract", () => {
  test("decodes the unchanged storage format without retaining invented metadata", () => {
    expect(decodeContributionDraft(JSON.stringify({ ...savedDraft, status: "Approved", attachments: ["remote.jpg"], savedAt: "yesterday" }))).toEqual(savedDraft);
    expect(decodeContributionDraft(JSON.stringify({ ...savedDraft, title: "", landmark: "", description: "", traditionBearer: "", hasTraditionBearer: false }))).toEqual({ ...savedDraft, title: "", landmark: "", description: "", traditionBearer: "", hasTraditionBearer: false });
  });

  test("rejects corrupt JSON, primitives, arrays, missing fields and unsupported values", () => {
    for (const raw of [null, "", "{broken", "null", "true", "42", '"text"', "[]", "{}", JSON.stringify({ title: "partial" }), JSON.stringify({ ...savedDraft, pillar: "map" }), JSON.stringify({ ...savedDraft, location: "unknown" }), JSON.stringify({ ...savedDraft, title: 42 }), JSON.stringify({ ...savedDraft, hasTraditionBearer: "yes" })]) {
      expect(decodeContributionDraft(raw)).toBeNull();
    }
  });
});

test.describe("My Submissions", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
  });

  test("starts empty, keeps Add active and never navigates to a deferred map", async ({ page }) => {
    await page.goto("/my-submissions");
    await expect(page.getByRole("heading", { name: "My Submissions", exact: true })).toBeVisible();
    await expect(page.getByRole("heading", { name: "No draft saved yet" })).toBeVisible();
    await expect(page.getByRole("tab", { name: "Drafts (0)" })).toHaveAttribute("aria-selected", "true");
    await expect(page.locator("main article")).toHaveCount(0);
    const nav = page.getByRole("navigation", { name: "Mobile primary" });
    await expect(nav.getByRole("link")).toHaveCount(4);
    await expect(nav.getByRole("link", { name: "Add", exact: true })).toHaveAttribute("aria-current", "page");
    await expect(nav.getByRole("link", { name: "Registry" })).toHaveAttribute("href", "/registry");
    const navBox = await nav.boundingBox();
    const addBox = await page.getByRole("link", { name: "Add Heritage", exact: true }).boundingBox();
    expect(addBox!.y + addBox!.height).toBeLessThanOrEqual(navBox!.y);
    await page.getByRole("tab", { name: "Submissions (0)" }).click();
    const returnBox = await page.getByRole("button", { name: "View Drafts", exact: true }).boundingBox();
    expect(returnBox!.y + returnBox!.height).toBeLessThanOrEqual(navBox!.y);
    await page.getByRole("button", { name: "View Drafts", exact: true }).click();
    await nav.getByRole("button", { name: "Map", exact: true }).click();
    await expect(page.getByRole("status")).toHaveText("Map will be available in a later build step.");
    await expect(page).toHaveURL(/\/my-submissions$/);
    await expect(page.getByText(/Local Simulator|Archival State Controls|synced with server|Bhobanipur Ancient Menhir/)).toHaveCount(0);
    expect(await page.evaluate((key) => localStorage.getItem(key), CONTRIBUTION_DRAFT_KEY)).toBeNull();
    await page.getByRole("link", { name: "Add Heritage", exact: true }).click();
    await expect(page).toHaveURL(/\/add$/);
  });

  test("uses actual persisted values and continues editing without losing fields", async ({ page }) => {
    await seedDraft(page);
    await expect(page.getByRole("tab", { name: "Drafts (1)" })).toBeVisible();
    await expect(page.getByText("1 local draft stored on this device")).toBeVisible();
    await expect(page.getByText(/Sreemangal, Moulvibazar.*A community courtyard/)).toBeVisible();
    await page.reload();
    await expect(page.getByRole("heading", { name: savedDraft.title })).toBeVisible();
    await page.getByRole("link", { name: "Continue Editing", exact: true }).click();
    await expect(page).toHaveURL(/\/add$/);
    await expect(page.getByLabel(/Asset Title/)).toHaveValue(savedDraft.title);
    await expect(page.getByLabel("Upazila or region")).toHaveValue(savedDraft.location);
    await expect(page.getByLabel("Village, mauza, or local landmark")).toHaveValue(savedDraft.landmark);
    await expect(page.getByLabel(/Description & Cultural Lore/)).toHaveValue(savedDraft.description);
    await expect(page.getByLabel("Tradition bearer name")).toHaveValue(savedDraft.traditionBearer);
    await expect(page.getByRole("button", { name: "Culture লোকসংস্কৃতি" })).toHaveAttribute("aria-pressed", "true");
  });

  test("connects manual save and 700ms autosave, and flushes pending edits on leaving Add", async ({ page }) => {
    await page.goto("/add");
    await expect(page.getByText("Loading draft…")).toHaveCount(0);
    const title = page.getByLabel(/Asset Title/);
    await title.fill("Manual saved contribution");
    await page.getByRole("button", { name: /Save Offline Draft/ }).click();
    await expect(page.getByText("Offline prototype draft saved on this device.")).toBeVisible();
    await page.getByRole("link", { name: "My Submissions", exact: true }).click();
    await expect(page.getByRole("heading", { name: "Manual saved contribution" })).toBeVisible();
    await page.getByRole("link", { name: "Continue Editing", exact: true }).click();
    await expect(title).toHaveValue("Manual saved contribution");
    await title.fill("Auto saved contribution");
    await expect.poll(() => page.evaluate((key) => JSON.parse(localStorage.getItem(key)!).title, CONTRIBUTION_DRAFT_KEY)).toBe("Auto saved contribution");
    await title.fill("Latest pending edit");
    await page.getByRole("link", { name: "My Submissions", exact: true }).click();
    await expect(page.getByRole("heading", { name: "Latest pending edit" })).toBeVisible();
    await page.reload();
    await expect(page.getByRole("heading", { name: "Latest pending edit" })).toBeVisible();
  });

  test("shows a real accessible summary, traps focus, closes on Escape/backdrop and restores focus", async ({ page }) => {
    await seedDraft(page);
    const view = page.getByRole("button", { name: "View Draft", exact: true });
    await view.click();
    const sheet = page.getByRole("dialog", { name: "Draft Summary" });
    const close = sheet.getByRole("button", { name: "Close draft summary" });
    const edit = sheet.getByRole("link", { name: "Continue Editing" });
    await expect(sheet).toBeVisible();
    await expect(close).toBeFocused();
    await expect(sheet.getByText(savedDraft.description)).toBeVisible();
    await expect(sheet.getByText(savedDraft.traditionBearer)).toBeVisible();
    await expect(sheet.getByText(/attachments are session-only/)).toBeVisible();
    await expect(sheet.getByText(/not a submitted or published heritage record/)).toBeVisible();
    expect(await page.evaluate(() => document.body.style.overflow)).toBe("hidden");
    await close.press("Shift+Tab");
    await expect(edit).toBeFocused();
    await edit.press("Tab");
    await expect(close).toBeFocused();
    await page.keyboard.press("Escape");
    await expect(sheet).toHaveCount(0);
    await expect(view).toBeFocused();
    expect(await page.evaluate(() => document.body.style.overflow)).not.toBe("hidden");
    await view.click();
    await page.mouse.click(5, 5);
    await expect(sheet).toHaveCount(0);
    await expect(view).toBeFocused();
    await view.click();
    await sheet.getByRole("link", { name: "Continue Editing" }).click();
    await expect(page).toHaveURL(/\/add$/);
    await expect(page.getByLabel(/Asset Title/)).toHaveValue(savedDraft.title);
    expect(await page.evaluate(() => document.body.style.overflow)).not.toBe("hidden");
  });

  test("shows honest fallbacks for incomplete fields and an excluded tradition bearer", async ({ page }) => {
    await page.goto("/my-submissions");
    await page.evaluate(({ key, draft }) => {
      localStorage.setItem(key, JSON.stringify({ ...draft, title: "  ", landmark: "", description: "", hasTraditionBearer: false }));
      window.dispatchEvent(new StorageEvent("storage", { key }));
    }, { key: CONTRIBUTION_DRAFT_KEY, draft: savedDraft });
    await expect(page.getByRole("heading", { name: "Untitled draft" })).toBeVisible();
    await page.getByRole("button", { name: "View Draft", exact: true }).click();
    const sheet = page.getByRole("dialog");
    await expect(sheet.getByText("Not provided yet", { exact: true })).toHaveCount(2);
    await expect(sheet.getByText("Not included in this draft")).toBeVisible();
    await expect(sheet.getByText(savedDraft.traditionBearer)).toHaveCount(0);
  });

  test("supports roving keyboard tabs and the disconnected submissions state", async ({ page }) => {
    await seedDraft(page);
    const drafts = page.getByRole("tab", { name: "Drafts (1)" });
    const submissions = page.getByRole("tab", { name: "Submissions (0)" });
    await drafts.focus();
    await drafts.press("ArrowRight");
    await expect(submissions).toBeFocused();
    await expect(submissions).toHaveAttribute("aria-selected", "true");
    await expect(drafts).toHaveAttribute("tabindex", "-1");
    await expect(page.getByRole("heading", { name: "Submission tracking is coming later" })).toBeVisible();
    await expect(page.getByText(/does not send contributions to a server/)).toBeVisible();
    await expect(page.getByRole("heading", { name: savedDraft.title })).toBeHidden();
    await submissions.press("Home");
    await expect(drafts).toBeFocused();
    await drafts.press("End");
    await expect(submissions).toBeFocused();
    await submissions.press("ArrowLeft");
    await expect(drafts).toBeFocused();
    await submissions.click();
    await page.getByRole("button", { name: "View Drafts", exact: true }).click();
    await expect(drafts).toBeFocused();
    await expect(page.getByRole("heading", { name: savedDraft.title })).toBeVisible();
  });

  test("does not mistake simulated submission for a server submission", async ({ page }) => {
    const posts: string[] = [];
    page.on("request", (request) => { if (request.method() === "POST") posts.push(request.url()); });
    await page.goto("/add");
    await expect(page.getByText("Loading draft…")).toHaveCount(0);
    await page.getByRole("button", { name: /Review & Submit Asset/ }).click();
    await expect(page.getByText(/No data was sent to a server/)).toBeVisible();
    await page.getByRole("link", { name: "My Submissions", exact: true }).click();
    await expect(page.getByRole("tab", { name: "Drafts (1)" })).toBeVisible();
    await page.getByRole("tab", { name: "Submissions (0)" }).click();
    await expect(page.getByRole("heading", { name: "Submission tracking is coming later" })).toBeVisible();
    expect(posts).toEqual([]);
  });

  test("leaves corrupt drafts untouched until an explicit manual save", async ({ page }) => {
    await page.goto("/my-submissions");
    for (const raw of ["{broken json", "[]", JSON.stringify({ ...savedDraft, title: 42 })]) {
      await page.evaluate(({ key, raw }) => {
        localStorage.setItem(key, raw);
        window.dispatchEvent(new StorageEvent("storage", { key }));
      }, { key: CONTRIBUTION_DRAFT_KEY, raw });
      await expect(page.getByRole("heading", { name: "Your saved draft needs attention" })).toBeVisible();
      await expect(page.getByRole("tab", { name: "Drafts (0)" })).toBeVisible();
      await page.getByRole("link", { name: "Add Heritage", exact: true }).click();
      await expect(page.getByText(/Use Save Offline Draft to replace it/)).toBeVisible();
      await page.waitForTimeout(850);
      expect(await page.evaluate((key) => localStorage.getItem(key), CONTRIBUTION_DRAFT_KEY)).toBe(raw);
      await page.getByRole("link", { name: "My Submissions", exact: true }).click();
      await expect(page.getByRole("heading", { name: "Your saved draft needs attention" })).toBeVisible();
      expect(await page.evaluate((key) => localStorage.getItem(key), CONTRIBUTION_DRAFT_KEY)).toBe(raw);
    }
    await page.getByRole("link", { name: "Add Heritage", exact: true }).click();
    await expect(page.getByText(/Use Save Offline Draft to replace it/)).toBeVisible();
    await page.getByLabel(/Asset Title/).fill("Replacement explicitly saved by user");
    await page.getByRole("button", { name: /Save Offline Draft/ }).click();
    await expect(page.getByText("Offline prototype draft saved on this device.")).toBeVisible();
    await page.getByRole("link", { name: "My Submissions", exact: true }).click();
    await expect(page.getByRole("heading", { name: "Replacement explicitly saved by user" })).toBeVisible();
  });

  test("handles blocked storage without claiming persistence or losing unsaved edits on navigation", async ({ page }) => {
    const errors: string[] = [];
    page.on("pageerror", (error) => errors.push(error.message));
    await page.addInitScript((key) => {
      const getItem = Storage.prototype.getItem;
      const setItem = Storage.prototype.setItem;
      Storage.prototype.getItem = function (name) {
        if (name === key) throw new DOMException("Storage blocked", "SecurityError");
        return getItem.call(this, name);
      };
      Storage.prototype.setItem = function (name, value) {
        if (name === key) throw new DOMException("Storage blocked", "SecurityError");
        return setItem.call(this, name, value);
      };
    }, CONTRIBUTION_DRAFT_KEY);
    await page.goto("/my-submissions");
    await expect(page.getByRole("heading", { name: "Drafts are unavailable on this device" })).toBeVisible();
    await expect(page.getByText(/Saved drafts cannot be read or restored here/)).toBeVisible();
    await page.getByRole("link", { name: "Add Heritage", exact: true }).click();
    await expect(page.getByText(/cannot be saved or restored after leaving/)).toBeVisible();
    await page.getByLabel(/Asset Title/).fill("Unsaved local edit");
    await page.getByRole("button", { name: /Save Offline Draft/ }).click();
    await expect(page.getByText("Draft could not be saved. Your edits remain on this page only.", { exact: true })).toBeVisible();
    await page.getByRole("link", { name: "My Submissions", exact: true }).click();
    await expect(page).toHaveURL(/\/add$/);
    await expect(page.getByLabel(/Asset Title/)).toHaveValue("Unsaved local edit");
    await expect(page.getByText("Offline prototype draft saved on this device.")).toHaveCount(0);
    expect(errors).toEqual([]);
  });

  test("updates the one local draft across tabs and when storage is cleared", async ({ page, context }) => {
    await seedDraft(page);
    const second = await context.newPage();
    await second.goto("/my-submissions");
    await chooseEnglish(second);
    await expect(second.getByRole("heading", { name: savedDraft.title })).toBeVisible();
    await page.getByRole("link", { name: "Continue Editing", exact: true }).click();
    await expect(page.getByLabel(/Asset Title/)).toHaveValue(savedDraft.title);
    await page.getByLabel(/Asset Title/).fill("Updated in another tab");
    await page.getByRole("button", { name: /Save Offline Draft/ }).click();
    await expect(second.getByRole("heading", { name: "Updated in another tab" })).toBeVisible();
    // Leave the form before clearing storage so its autosave cannot recreate it.
    await page.getByRole("link", { name: "My Submissions", exact: true }).click();
    await expect(page.getByRole("heading", { name: "Updated in another tab" })).toBeVisible();
    await page.evaluate(() => localStorage.clear());
    await expect(second.getByRole("heading", { name: "No draft saved yet" })).toBeVisible();
    await expect(second.getByRole("tab", { name: "Drafts (0)" })).toBeVisible();
    await second.close();
  });

  for (const width of [320, 390, 540, 820, 1280]) {
    test(`fits ${width}px without header overlap, clipped cards or obscured actions`, async ({ page }) => {
      await page.setViewportSize({ width, height: width === 540 ? 870 : width === 820 ? 1180 : width >= 768 ? 900 : 844 });
      await seedDraft(page, { ...savedDraft, title: "A-long-unbroken-draft-title-".repeat(8), landmark: "Long-landmark-".repeat(10) });
      await page.evaluate(() => document.fonts.ready);
      const header = await page.locator("header").boundingBox();
      const intro = await page.locator("main > section").first().boundingBox();
      expect(intro!.y).toBeGreaterThanOrEqual(header!.y + header!.height);
      expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
      const nav = page.getByRole("navigation", { name: "Mobile primary" });
      if (width < 768) {
        await expect(nav).toBeVisible();
        const view = page.getByRole("button", { name: "View Draft", exact: true });
        // Account for fixed navigation when bringing the action into view;
        // Playwright's "if needed" only considers the raw viewport bounds.
        await view.evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
        const [action, navigation] = await Promise.all([view.boundingBox(), nav.boundingBox()]);
        expect(action!.y + action!.height).toBeLessThanOrEqual(navigation!.y);
        expect(action!.height).toBeGreaterThanOrEqual(44);
        await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
        const credits = await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox();
        expect(credits!.y + credits!.height).toBeLessThanOrEqual(navigation!.y);
      } else {
        await expect(nav).toBeHidden();
        await expect(page.getByRole("navigation", { name: "Primary" }).getByRole("link", { name: "Add", exact: true })).toHaveAttribute("aria-current", "page");
      }
      await page.getByRole("button", { name: "View Draft", exact: true }).click();
      const sheet = page.getByRole("dialog");
      const box = await sheet.boundingBox();
      expect(box!.x).toBeGreaterThanOrEqual(0);
      expect(box!.x + box!.width).toBeLessThanOrEqual(width);
      expect(await sheet.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
      await expect(sheet.getByRole("link", { name: "Continue Editing" })).toBeVisible();
      await sheet.getByRole("button", { name: "Close draft summary" }).click();
    });
  }
});
