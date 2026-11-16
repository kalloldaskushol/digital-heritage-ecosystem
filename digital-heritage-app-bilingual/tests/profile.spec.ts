import { expect, test } from "./fixtures";

const draftKey = "digital-heritage-contribution-draft-v1";
const savedKey = "digital-heritage-saved-heritage-v1";
const draft = {
  pillar: "culture", title: "My preserved local draft", location: "sreemangal",
  landmark: "Community courtyard", description: "Local draft text, not a reviewed submission.",
  hasTraditionBearer: false, traditionBearer: "",
};
const destinations = [
  { name: "Saved Heritage", href: "/registry" },
  { name: "My Submissions", href: "/my-submissions" },
  { name: "Submission Status", href: "/submission-status" },
];

test.describe("User Profile local pilot", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
  });

  test("renders the approved hierarchy, full copy, local logo and Bangla without invented identity", async ({ page }) => {
    await page.goto("/profile");
    await expect(page).toHaveTitle("User Profile | Digital Heritage Ecosystem");
    await expect(page.locator("main").getByRole("heading")).toHaveText([
      "User Profile", "Account not connected", "Your Workspace", "Support local heritage", "On this device",
    ]);
    await expect(page.getByText("ব্যবহারকারীর প্রোফাইল", { exact: true })).toHaveAttribute("lang", "bn");
    await expect(page.getByText("Access your saved heritage and local contribution workspace.")).toBeVisible();
    await expect(page.getByText("Accounts and sign-in are not connected in this pilot. You can still browse heritage, save records, and prepare a local draft.")).toBeVisible();
    await expect(page.getByText("Saved heritage and drafts are local to this browser. They are not synced across devices. Submission tracking is not connected.")).toBeVisible();
    const logo = page.getByAltText("Digital Heritage Ecosystem emblem");
    await expect.poll(() => logo.evaluate((element: HTMLImageElement) => element.complete && element.naturalWidth > 0 && new URL(element.currentSrc).origin === location.origin)).toBe(true);
    await expect(page.getByRole("img")).toHaveCount(1);
    await expect(page.locator("form, input")).toHaveCount(0);
    expect(await page.locator("body").innerText()).not.toMatch(/Ministry|Field Desk|Phase 2|Cloud identity|Member ID|Verified Citizen|Logout|Sign Out|Achievements|Total Contributions/);
    await expect(page.getByRole("link", { name: "Image credits & media rights" })).toHaveAttribute("href", "/image-credits");
    expect(await page.locator('meta[name="viewport"]').getAttribute("content")).not.toMatch(/user-scalable=no|maximum-scale=1/);
  });

  test("opens the account-access preview by keyboard without authentication or storage writes", async ({ page }) => {
    const posts: string[] = [];
    page.on("request", (request) => { if (request.method() === "POST") posts.push(request.url()); });
    await page.goto("/profile");
    const link = page.getByRole("link", { name: "Sign In / Register", exact: true });
    await link.focus();
    await expect(link).toHaveCSS("outline-style", "solid");
    await expect(link).toHaveAttribute("aria-describedby", "profile-auth-feedback");
    await expect(link).toHaveAttribute("href", "/auth");
    await link.press("Enter");
    await expect(page).toHaveURL(/\/auth$/);
    await expect(page.getByRole("heading", { name: "Account Access" })).toBeVisible();
    expect(await page.evaluate(() => localStorage.length)).toBe(0);
    expect(posts).toEqual([]);
    await page.getByRole("link", { name: "Back to User Profile" }).last().click();
    await expect(page).toHaveURL(/\/profile$/);
    await expect(page.getByText("Prototype preview — authentication not connected.")).toBeVisible();
  });

  test("opens each real workspace route and uses a deterministic Explore return", async ({ page }) => {
    for (const { name, href } of destinations) {
      await page.goto("/profile");
      const link = page.getByRole("region", { name: "Your Workspace" }).getByRole("link", { name: new RegExp(`^${name}`) });
      await expect(link).toHaveAttribute("href", href);
      await link.focus();
      await link.press("Enter");
      await expect(page).toHaveURL(new RegExp(`${href}$`));
    }
    await expect(page.getByRole("tab", { name: /Tracking Not Connected/ })).toHaveAttribute("aria-selected", "true");
    await page.goto("/profile");
    await page.getByRole("link", { name: "Back to Explore", exact: true }).click();
    await expect(page).toHaveURL("/");
  });

  test("preserves the actual saved draft and bookmarks through all workspace links", async ({ page }) => {
    const rawDraft = JSON.stringify(draft);
    const rawSaved = JSON.stringify({ version: 1, ids: ["prithimpasha-zamindar-bari"] });
    await page.addInitScript(({ draftKey, savedKey, rawDraft, rawSaved }) => {
      if (!localStorage.getItem(draftKey)) localStorage.setItem(draftKey, rawDraft);
      if (!localStorage.getItem(savedKey)) localStorage.setItem(savedKey, rawSaved);
    }, { draftKey, savedKey, rawDraft, rawSaved });
    await page.goto("/profile");
    await expect(page.getByText(draft.title, { exact: true })).toHaveCount(0);
    await page.getByRole("link", { name: "Sign In / Register" }).click();
    await page.getByRole("link", { name: "Back to User Profile" }).last().click();
    for (const { name } of destinations) {
      await page.getByRole("region", { name: "Your Workspace" }).getByRole("link", { name: new RegExp(`^${name}`) }).click();
      if (name === "Saved Heritage") await expect(page.getByRole("heading", { name: "Prithimpasha Zamindar Bari", exact: true })).toBeVisible();
      if (name === "My Submissions") {
        await expect(page.getByRole("heading", { name: draft.title })).toBeVisible();
        await expect(page.getByRole("tab", { name: "Drafts (1)" })).toBeVisible();
        await expect(page.getByRole("tab", { name: "Submissions (0)" })).toBeVisible();
      }
      expect(await page.evaluate((key) => localStorage.getItem(key), draftKey)).toBe(rawDraft);
      expect(await page.evaluate((key) => localStorage.getItem(key), savedKey)).toBe(rawSaved);
      await page.getByRole("link", { name: "Open profile" }).click();
      await expect(page).toHaveURL(/\/profile$/);
    }
  });

  test("flushes pending Add edits when the new profile link is used", async ({ page }) => {
    await page.goto("/add");
    await expect(page.getByText("Loading draft…")).toHaveCount(0);
    await page.getByLabel(/Asset Title/).fill("Pending edit before opening profile");
    await page.getByRole("link", { name: "Open profile" }).click();
    await expect(page).toHaveURL(/\/profile$/);
    await page.getByRole("region", { name: "Your Workspace" }).getByRole("link", { name: /^My Submissions/ }).click();
    await expect(page.getByRole("heading", { name: "Pending edit before opening profile" })).toBeVisible();
  });

  test("leaves corrupt draft data untouched when opening Profile from Add", async ({ page }) => {
    await page.addInitScript((key) => { localStorage.setItem(key, "{corrupt draft"); }, draftKey);
    await page.goto("/add");
    await expect(page.getByText(/The saved draft could not be read/)).toBeVisible();
    await page.getByLabel(/Asset Title/).fill("Must not overwrite corrupt data");
    await page.getByRole("link", { name: "Open profile" }).click();
    await expect(page).toHaveURL(/\/profile$/);
    expect(await page.evaluate((key) => localStorage.getItem(key), draftKey)).toBe("{corrupt draft");
  });

  test("keeps unsaved Add edits on the form when profile navigation cannot save them", async ({ page }) => {
    await page.addInitScript(() => {
      Storage.prototype.getItem = function () { throw new DOMException("Storage blocked", "SecurityError"); };
      Storage.prototype.setItem = function () { throw new DOMException("Storage blocked", "SecurityError"); };
    });
    await page.goto("/add");
    await expect(page.getByText(/Device storage is unavailable/)).toBeVisible();
    const title = page.getByLabel(/Asset Title/);
    await title.fill("Keep this unsaved edit");
    await page.getByRole("link", { name: "Open profile" }).click();
    await expect(page).toHaveURL(/\/add$/);
    await expect(title).toHaveValue("Keep this unsaved edit");
    await expect(page.getByText("Draft could not be saved. Your edits remain on this page only.", { exact: true })).toBeVisible();
  });

  test("works with blocked device storage without creating identity or errors", async ({ page }) => {
    const errors: string[] = [];
    page.on("pageerror", (error) => errors.push(error.message));
    await page.addInitScript(() => {
      Storage.prototype.getItem = function () { throw new DOMException("Storage blocked", "SecurityError"); };
      Storage.prototype.setItem = function () { throw new DOMException("Storage blocked", "SecurityError"); };
    });
    await page.goto("/profile");
    await page.getByRole("link", { name: "Sign In / Register" }).click();
    await page.getByRole("link", { name: "Back to User Profile" }).last().click();
    await expect(page.getByRole("heading", { name: "Account not connected" })).toBeVisible();
    await page.getByRole("navigation", { name: "Mobile primary" }).getByRole("button", { name: "Map" }).click();
    await expect(page.getByRole("status", { name: "Pilot feedback" })).toHaveText("Map will be available in a later build step.");
    expect(errors).toEqual([]);
  });

  for (const path of ["/", "/places", "/culture", "/add", "/registry", "/my-submissions", "/submission-status", "/places/prithimpasha-zamindar-bari", "/places/shah-jalal-dargah-complex", "/places/ali-amjad-clock-keane-bridge", "/places/irabati-panthashala"]) {
    test(`connects the existing profile control on ${path}`, async ({ page }) => {
      await page.goto(path);
      await page.getByRole("link", { name: "Open profile", exact: true }).click();
      await expect(page).toHaveURL(/\/profile$/);
      await expect(page.getByRole("heading", { name: "Account not connected" })).toBeVisible();
    });
  }

  for (const width of [320, 390, 540, 820, 1280]) {
    test(`fits ${width}px with correct nav, wrapped descriptions and unobscured controls`, async ({ page }) => {
      await page.setViewportSize({ width, height: width === 540 ? 870 : width === 820 ? 1180 : width >= 768 ? 900 : 844 });
      await page.goto("/profile");
      await page.evaluate(() => document.fonts.ready);
      const headerBox = await page.locator("header").boundingBox();
      const heroBox = await page.getByRole("region", { name: "User Profile", exact: true }).boundingBox();
      expect(heroBox!.y).toBeGreaterThanOrEqual(headerBox!.y + headerBox!.height + 10);
      expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
      const mobile = page.getByRole("navigation", { name: "Mobile primary" });
      const nav = width < 768 ? mobile : page.getByRole("navigation", { name: "Primary", exact: true });
      await expect(nav).toBeVisible();
      await expect(nav.locator("a, button")).toHaveText(["Explore", "Places", "Map", "Add", "Registry"]);
      await expect(nav.locator('[aria-current="page"]')).toHaveCount(0);
      await nav.getByRole("button", { name: "Map", exact: true }).click();
      await expect(page.getByRole("status", { name: "Pilot feedback" })).toHaveText("Map will be available in a later build step.");
      await expect(page).toHaveURL(/\/profile$/);
      const workspace = page.getByRole("region", { name: "Your Workspace" });
      const links = await workspace.getByRole("link").all();
      const boxes = await Promise.all(links.map((link) => link.boundingBox()));
      if (width >= 1024) expect(Math.max(...boxes.map((box) => box!.y)) - Math.min(...boxes.map((box) => box!.y))).toBeLessThanOrEqual(1);
      else expect(boxes[1]!.y).toBeGreaterThan(boxes[0]!.y);
      for (const link of links) {
        expect((await link.boundingBox())!.height).toBeGreaterThanOrEqual(48);
        expect(await link.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
        for (const text of await link.locator("span > span").all()) {
          expect(await text.evaluate((element) => getComputedStyle(element).textOverflow)).not.toBe("ellipsis");
          expect(await text.evaluate((element) => getComputedStyle(element).getPropertyValue("-webkit-line-clamp"))).not.toBe("1");
        }
      }
      const authLink = page.getByRole("link", { name: "Sign In / Register" });
      expect((await authLink.boundingBox())!.height).toBeGreaterThanOrEqual(48);
      if (width < 768) {
        await links[2].evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
        const [lastBox, navBox] = await Promise.all([links[2].boundingBox(), mobile.boundingBox()]);
        expect(lastBox!.y + lastBox!.height).toBeLessThanOrEqual(navBox!.y);
        await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
        const creditsBox = await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox();
        expect(creditsBox!.y + creditsBox!.height).toBeLessThanOrEqual(navBox!.y);
      } else await expect(mobile).toBeHidden();
    });
  }

  for (const factor of [1.3, 2]) {
    test(`supports ${Math.round(factor * 100)}% actual text enlargement at 320px`, async ({ page }) => {
      await page.setViewportSize({ width: 320, height: 844 });
      await page.goto("/profile");
      await page.evaluate(() => document.fonts.ready);
      await page.evaluate((scale) => {
        const nodes = Array.from(document.querySelectorAll<HTMLElement>("[data-profile-screen] *, body > footer *"))
          .filter((element) => Array.from(element.childNodes).some((node) => node.nodeType === Node.TEXT_NODE && node.textContent?.trim()));
        const sizes = nodes.map((element) => ({ element, size: parseFloat(getComputedStyle(element).fontSize), line: parseFloat(getComputedStyle(element).lineHeight) }));
        for (const { element, size, line } of sizes) {
          element.style.fontSize = `${size * scale}px`;
          if (Number.isFinite(line)) element.style.lineHeight = `${line * scale}px`;
        }
      }, factor);
      await page.getByRole("link", { name: "Sign In / Register" }).focus();
      expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
      for (const text of await page.locator("main h1, main h2, main p, main a span span").all()) {
        expect(await text.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
      }
      const nav = page.getByRole("navigation", { name: "Mobile primary" });
      for (const control of await nav.locator("a, button").all()) {
        const label = control.locator("span").last();
        const [controlBox, labelBox] = await Promise.all([control.boundingBox(), label.boundingBox()]);
        expect(labelBox!.x).toBeGreaterThanOrEqual(controlBox!.x);
        expect(labelBox!.x + labelBox!.width).toBeLessThanOrEqual(controlBox!.x + controlBox!.width);
        expect(await label.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
      }
      await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
      const [credits, navBox] = await Promise.all([page.getByRole("link", { name: "Image credits & media rights" }).boundingBox(), nav.boundingBox()]);
      expect(credits!.y + credits!.height).toBeLessThanOrEqual(navBox!.y);
    });
  }
});
