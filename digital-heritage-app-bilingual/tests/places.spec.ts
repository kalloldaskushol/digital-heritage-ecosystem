import { expect, test } from "./fixtures";

test.describe("Places Vault", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto("/places");
  });

  test("renders the supplied vault and active Places navigation", async ({ page }) => {
    await expect(page.getByRole("button", { name: /Heritage Vault/ })).toHaveAttribute("aria-pressed", "true");
    await expect(page.getByRole("heading", { name: "Prithimpasha Zamindar Bari" })).toBeVisible();
    await expect(page.getByText("Jaintapur Megalithic Tombs")).toHaveCount(0);
    await expect(page.getByRole("heading", { name: "Irabati Panthashala" })).toBeVisible();

    const mobileNav = page.getByRole("navigation", { name: "Mobile primary" });
    await expect(mobileNav.getByRole("link", { name: "Places" })).toHaveAttribute("aria-current", "page");
    await expect(mobileNav.getByRole("link", { name: "Add" })).toBeVisible();
  });

  test("renders the cache-busted Shah Jalal Dargah replacement", async ({ page }) => {
    const image = page.getByAltText(
      "Blue-and-white entrance building at the Shah Jalal Dargah complex beneath palm trees",
    );

    await image.scrollIntoViewIfNeeded();
    await expect(image).toBeVisible();
    await expect
      .poll(() =>
        image.evaluate((element: HTMLImageElement) => {
          const optimizedUrl = new URL(element.currentSrc || element.src);
          return optimizedUrl.searchParams.get("url");
        }),
      )
      .toBe("/images/shah-jalal-dargah.jpg?v=20260923");
  });

  test("filters by area and searches local fixtures", async ({ page }) => {
    await page.getByRole("button", { name: "Kulaura", exact: true }).click();
    await expect(page.locator("article")).toHaveCount(1);
    await expect(page.getByRole("heading", { name: "Prithimpasha Zamindar Bari" })).toBeVisible();

    await page.getByRole("button", { name: "Search archive" }).click();
    await page.getByRole("searchbox", { name: "Search Places Vault" }).fill("Prithimpasha");
    await expect(page.locator("article")).toHaveCount(1);
    await expect(page.getByRole("heading", { name: "Prithimpasha Zamindar Bari" })).toBeVisible();
  });

  test("supports bookmarks and safe deferred modes", async ({ page }) => {
    await page.getByRole("button", { name: "Save Prithimpasha Zamindar Bari" }).click();
    await expect(page.getByText(/saved to your prototype registry/)).toBeVisible();

    await page.getByRole("button", { name: /Tourism Vault/ }).click();
    await expect(page.getByRole("heading", { name: "Tourism Vault coming later" })).toBeVisible();
    await expect(page.getByText(/Tourism Vault records will be added/)).toBeVisible();
  });

  test("opens the supplied record route", async ({ page }) => {
    await page.getByRole("link", { name: "Explore Record" }).first().click();
    await expect(page).toHaveURL(/\/places\/prithimpasha-zamindar-bari$/);
    await expect(page.getByRole("heading", { name: "Heritage Place Detail" })).toBeVisible();
  });

  test("opens the Shah Jalal dossier from its place card", async ({ page }) => {
    const card = page.locator("article").filter({
      has: page.getByRole("heading", { name: "Shah Jalal Dargah Complex" }),
    });

    await card.getByRole("link", { name: "Explore Record" }).click();
    await expect(page).toHaveURL(/\/places\/shah-jalal-dargah-complex$/);
    await expect(
      page.getByRole("heading", { name: "Shah Jalal Dargah Complex" }),
    ).toBeVisible();
  });

  test("opens the Ali Amjad and Keane Bridge dossier from its place card", async ({
    page,
  }) => {
    const card = page.locator("article").filter({
      has: page.getByRole("heading", {
        name: "Ali Amjad's Clock & Keane Bridge",
      }),
    });

    await card.getByRole("link", { name: "Explore Record" }).click();
    await expect(page).toHaveURL(/\/places\/ali-amjad-clock-keane-bridge$/);
    await expect(
      page.getByRole("heading", {
        name: "Ali Amjad's Clock & Keane Bridge",
      }),
    ).toBeVisible();
  });
});

test("Places Vault reflows without horizontal overflow", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/places");
  await expect(page.getByRole("navigation", { name: "Primary" })).toBeVisible();
  await expect(page.getByRole("navigation", { name: "Mobile primary" })).toBeHidden();
  await expect(page.locator("article")).toHaveCount(4);
  const widths = await page.evaluate(() => ({ viewport: innerWidth, document: document.documentElement.scrollWidth }));
  expect(widths.document).toBeLessThanOrEqual(widths.viewport);
});
