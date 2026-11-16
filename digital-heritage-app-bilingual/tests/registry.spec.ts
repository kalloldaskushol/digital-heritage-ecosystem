import { expect, test, chooseEnglish, type Page } from "./fixtures";

const savedKey = "digital-heritage-saved-heritage-v1";
const exampleIds = ["prithimpasha-zamindar-bari", "gopal-mishty-ghor-sylhet", "sylheti-dhamail"];

async function seedRegistry(page: Page, ids = exampleIds) {
  await page.goto("/");
  await page.evaluate(({ key, ids }) => localStorage.setItem(key, JSON.stringify({ version: 1, ids })), { key: savedKey, ids });
  await page.goto("/registry");
  await expect(page.getByRole("heading", { name: "Saved Heritage", exact: true })).toBeVisible();
  await expect(page.locator("main article")).toHaveCount(ids.length);
}

test.describe("Saved Heritage Registry", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
  });

  test("starts empty with active Registry, labelled Add, and safe deferred navigation", async ({ page }) => {
    await page.goto("/");
    await page.getByRole("navigation", { name: "Mobile primary" }).getByRole("link", { name: "Registry" }).click();
    await expect(page).toHaveURL(/\/registry$/);
    await expect(page.getByRole("heading", { name: "Your saved heritage starts here" })).toBeVisible();
    await expect(page.locator("main article")).toHaveCount(0);
    const nav = page.getByRole("navigation", { name: "Mobile primary" });
    await expect(nav.getByRole("link", { name: "Registry" })).toHaveAttribute("aria-current", "page");
    await expect(nav.getByRole("link", { name: "Add" })).toBeVisible();
    await nav.getByRole("button", { name: "Map", exact: true }).click();
    await expect(page.getByRole("status")).toHaveText("Map will be available in a later build step.");
    await expect(page).toHaveURL(/\/registry$/);
    await page.getByRole("link", { name: "Explore Heritage", exact: true }).click();
    await expect(page).toHaveURL(/\/$/);
  });

  test("saves across all three vaults, persists after reload, and synchronizes removal", async ({ page }) => {
    for (const [route, title] of [["/places", "Prithimpasha Zamindar Bari"], ["/food", "Gopal Mishty Ghor"], ["/culture", "Sylheti Dhamail Folk Dance"]]) {
      await page.goto(route);
      const save = page.getByRole("button", { name: `Save ${title}`, exact: true });
      await save.click();
      await expect(page.getByRole("button", { name: `Remove ${title}`, exact: true })).toHaveAttribute("aria-pressed", "true");
    }
    await page.getByRole("navigation", { name: "Mobile primary" }).getByRole("link", { name: "Registry" }).click();
    await expect(page.locator("main article")).toHaveCount(3);
    await page.reload();
    await expect(page.locator("main article")).toHaveCount(3);
    await expect(page.getByText("3 saved records in your collection", { exact: true })).toBeVisible();

    await page.getByRole("button", { name: "Remove Gopal Mishty Ghor from saved heritage" }).click();
    await expect(page.getByRole("status")).toHaveText("Removed Gopal Mishty Ghor from Saved Heritage.");
    await expect(page.getByRole("button", { name: "All saved heritage" })).toBeFocused();
    await expect(page.locator("main article")).toHaveCount(2);
    await page.goto("/food");
    await expect(page.getByRole("button", { name: "Save Gopal Mishty Ghor", exact: true })).toHaveAttribute("aria-pressed", "false");
    await page.goto("/places");
    await expect(page.getByRole("button", { name: "Remove Prithimpasha Zamindar Bari", exact: true })).toHaveAttribute("aria-pressed", "true");
  });

  test("filters, searches titles, locations, and Bangla, and recovers from no results", async ({ page }) => {
    await seedRegistry(page);
    await page.getByRole("button", { name: "Food saved heritage" }).click();
    await expect(page.locator("main article")).toHaveCount(1);
    await expect(page.getByRole("heading", { name: "Gopal Mishty Ghor" })).toBeVisible();
    await expect(page.getByRole("button", { name: "Food saved heritage" })).toHaveAttribute("aria-pressed", "true");
    await page.getByRole("button", { name: "All saved heritage" }).click();
    const search = page.getByRole("searchbox", { name: "Search saved heritage" });
    for (const [query, title] of [[" GOPAL ", "Gopal Mishty Ghor"], ["Kulaura", "Prithimpasha Zamindar Bari"], ["ধামাইল", "Sylheti Dhamail Folk Dance"]]) {
      await search.fill(query);
      await expect(page.locator("main article")).toHaveCount(1);
      await expect(page.getByRole("heading", { name: title, exact: true })).toBeVisible();
    }
    await search.fill("not a saved heritage record");
    await expect(page.getByRole("heading", { name: "No saved records match your search." })).toBeVisible();
    await page.getByRole("button", { name: "Clear search", exact: true }).click();
    await expect(search).toHaveValue("");
    await expect(search).toBeFocused();
    await expect(page.locator("main article")).toHaveCount(3);
  });

  test("updates category counts and distinguishes an empty category from an empty collection", async ({ page }) => {
    await seedRegistry(page, [exampleIds[0]]);
    await expect(page.getByRole("button", { name: "All saved heritage" })).toHaveText("All(1)");
    await expect(page.getByRole("button", { name: "Food saved heritage" })).toHaveText("Food(0)");
    await page.getByRole("button", { name: "Food saved heritage" }).click();
    await expect(page.getByRole("heading", { name: "No saved records in this category" })).toBeVisible();
    await page.getByRole("button", { name: "Show all saved" }).click();
    await page.getByRole("button", { name: "Remove Prithimpasha Zamindar Bari from saved heritage" }).click();
    await expect(page.getByRole("heading", { name: "Your saved heritage starts here" })).toBeVisible();
    await page.reload();
    await expect(page.getByRole("heading", { name: "Your saved heritage starts here" })).toBeVisible();
  });

  test("opens canonical dossiers and uses safe feedback for the unbuilt culture candidate", async ({ page }) => {
    await seedRegistry(page);
    for (const [title, route] of [["Prithimpasha Zamindar Bari", "/places/prithimpasha-zamindar-bari"], ["Gopal Mishty Ghor", "/food/gopal-mishty-ghor-sylhet"], ["Sylheti Dhamail Folk Dance", "/culture/sylheti-dhamail"]]) {
      await page.goto("/registry");
      const card = page.locator("main article").filter({ has: page.getByRole("heading", { name: title, exact: true }) });
      await card.getByRole("link", { name: "Open Record", exact: true }).click();
      await expect(page).toHaveURL(new RegExp(`${route}$`));
    }
    await page.goto("/culture");
    await page.getByRole("button", { name: "Save Khasi Seng Kut Snem", exact: true }).click();
    await page.goto("/registry");
    await page.getByRole("button", { name: "Review Candidate", exact: true }).click();
    await expect(page.getByRole("status")).toHaveText("Khasi Seng Kut Snem dossier will be available in a later build step.");
    await expect(page).toHaveURL(/\/registry$/);
  });

  test("uses current local photos, proper alt text, and contain fitting without invented metadata", async ({ page }) => {
    await seedRegistry(page);
    const images = page.locator("main article img");
    await expect(images).toHaveCount(3);
    for (const image of await images.all()) {
      await image.scrollIntoViewIfNeeded();
      await expect(image).toHaveAttribute("alt", /\S+/);
      await expect.poll(() => image.evaluate((element: HTMLImageElement) => element.complete && element.naturalWidth > 0 && new URL(element.currentSrc || element.src).origin === location.origin)).toBe(true);
    }
    await expect(page.getByAltText("Bowls and trays displaying orange and white sweets at Gopal Misti Ghor")).toHaveCSS("object-fit", "contain");
    await expect(page.getByText("সিলেটি ধামাইল", { exact: true })).toBeVisible();
    await expect(page.getByText(/Online Sync|1932|SYL-KL-0042|CUL-SYL-018|Archival UX States/)).toHaveCount(0);
  });

  test("recovers from corrupt storage and ignores duplicate, retired, and invalid identifiers", async ({ page }) => {
    await page.goto("/");
    for (const raw of ["{broken json", JSON.stringify({ version: 99, ids: exampleIds }), JSON.stringify({ version: 1, ids: "invalid" })]) {
      await page.evaluate(({ key, raw }) => localStorage.setItem(key, raw), { key: savedKey, raw });
      await page.goto("/registry");
      await expect(page.getByRole("heading", { name: "Your saved heritage starts here" })).toBeVisible();
    }
    await page.evaluate(({ key, id }) => localStorage.setItem(key, JSON.stringify({ version: 1, ids: [id, id, "retired-record", null, 42] })), { key: savedKey, id: exampleIds[0] });
    await page.goto("/registry");
    await expect(page.locator("main article")).toHaveCount(1);
    await page.getByRole("button", { name: "Remove Prithimpasha Zamindar Bari from saved heritage" }).click();
    await expect.poll(() => page.evaluate((key) => JSON.parse(localStorage.getItem(key)!).ids, savedKey)).toEqual([]);
  });

  test("synchronizes the collection between tabs, including external storage clearing", async ({ page, context }) => {
    await seedRegistry(page, [exampleIds[0]]);
    const second = await context.newPage();
    await second.goto("/registry");
    await chooseEnglish(second);
    await expect(second.locator("main article")).toHaveCount(1);
    await page.getByRole("button", { name: "Remove Prithimpasha Zamindar Bari from saved heritage" }).click();
    await expect(second.getByRole("heading", { name: "Your saved heritage starts here" })).toBeVisible();
    await page.goto("/places");
    await page.getByRole("button", { name: "Save Prithimpasha Zamindar Bari", exact: true }).click();
    await expect(second.locator("main article")).toHaveCount(1);
    await page.evaluate(() => localStorage.clear());
    await expect(second.getByRole("heading", { name: "Your saved heritage starts here" })).toBeVisible();
    await second.close();
  });

  test("keeps failed writes usable temporarily and clearly warns that persistence is unavailable", async ({ page }) => {
    await page.addInitScript((key) => {
      const setItem = Storage.prototype.setItem;
      Storage.prototype.setItem = function (name, value) {
        if (name === key) throw new DOMException("Storage is full", "QuotaExceededError");
        return setItem.call(this, name, value);
      };
    }, savedKey);
    await page.goto("/food");
    await page.getByRole("button", { name: "Save Gopal Mishty Ghor", exact: true }).click();
    await expect(page.getByText("Gopal Mishty Ghor saved temporarily. Device storage is unavailable.", { exact: true })).toBeVisible();
    await page.getByRole("navigation", { name: "Mobile primary" }).getByRole("link", { name: "Registry" }).click();
    await expect(page.locator("main article")).toHaveCount(1);
    await expect(page.getByText("Temporary collection", { exact: true })).toBeVisible();
    await expect(page.getByText(/bookmarks may be lost when this page is reloaded/)).toBeVisible();
    await page.reload();
    await expect(page.getByRole("heading", { name: "Your saved heritage starts here" })).toBeVisible();
  });

  for (const width of [320, 390, 540, 820, 1280]) {
    test(`fits ${width}px with large photos, the correct grid, and unobscured final actions`, async ({ page }) => {
      await page.setViewportSize({ width, height: width >= 768 ? 900 : 844 });
      await seedRegistry(page);
      const grid = page.getByRole("region", { name: "Saved heritage records" });
      // A labelled section is exposed as a region and its native grid adapts at the app breakpoints.
      await expect(grid).toBeVisible();
      const columns = await grid.evaluate((element) => getComputedStyle(element).gridTemplateColumns.split(" ").length);
      expect(columns).toBe(width >= 1024 ? 3 : width >= 768 ? 2 : 1);
      const overflow = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
      expect(overflow).toBeLessThanOrEqual(1);
      const mobileNav = page.getByRole("navigation", { name: "Mobile primary" });
      if (width < 768) {
        await expect(mobileNav).toBeVisible();
        await expect(mobileNav.getByRole("link", { name: "Add" })).toBeVisible();
        const action = page.locator("main article").last().getByRole("link", { name: "Open Record" });
        await action.scrollIntoViewIfNeeded();
        const actionBox = await action.boundingBox();
        const navBox = await mobileNav.boundingBox();
        expect(actionBox!.y + actionBox!.height).toBeLessThanOrEqual(navBox!.y);
        await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
        const creditsBox = await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox();
        expect(creditsBox!.y + creditsBox!.height).toBeLessThanOrEqual(navBox!.y);
        const mapLabel = mobileNav.getByRole("button", { name: "Map", exact: true }).locator("span").last();
        await expect(mapLabel).toHaveCSS("font-size", "9px");
      } else {
        await expect(mobileNav).toBeHidden();
        await expect(page.getByRole("navigation", { name: "Primary" }).getByRole("link", { name: "Registry" })).toHaveAttribute("aria-current", "page");
      }
      for (const image of await page.locator("main article img").all()) {
        expect((await image.boundingBox())!.height).toBeGreaterThanOrEqual(230);
      }
    });
  }
});
