import { expect, test } from "./fixtures";

test.describe("Shah Jalal heritage-place dossier", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto("/places/shah-jalal-dargah-complex");
  });

  test("renders a complete source-reviewed record", async ({ page }) => {
    await expect(
      page.getByRole("heading", { name: "Shah Jalal Dargah Complex" }),
    ).toBeVisible();
    await expect(page.getByText("হযরত শাহজালাল (র.)-এর দরগাহ")).toBeVisible();
    await expect(page.getByText("Source Reviewed", { exact: true })).toBeVisible();
    await expect(
      page.getByRole("img", {
        name: "Blue-and-white entrance building at the Shah Jalal Dargah complex beneath palm trees",
      }),
    ).toBeVisible();
    await expect(page.getByRole("heading", { name: "Historical Lineage" })).toBeVisible();
    await expect(page.getByText("Living Pilgrimage Site", { exact: true })).toBeVisible();
    await expect(page.getByText("Visitor Etiquette:", { exact: true })).toBeVisible();
    await expect(page.getByText(/community traditions/)).toBeVisible();
    await expect(
      page.getByRole("link", { name: /Bangladesh Tourism Board/ }),
    ).toBeVisible();
    await expect(
      page.getByRole("link", { name: /Sylhet District Administration/ }),
    ).toBeVisible();
    await expect(page.getByRole("link", { name: /Banglapedia/ })).toBeVisible();
    await expect(
      page.getByRole("link", { name: /Archaeological Survey of India archive/ }),
    ).toBeVisible();
  });

  test("copies record-specific coordinates and protects deferred directions", async ({
    page,
  }) => {
    await page.getByRole("button", { name: "Copy" }).click();
    await expect(
      page.getByText(/Coordinates(?: copied)?: 24\.902592° N, 91\.866589° E/),
    ).toBeVisible();

    await page.getByRole("button", { name: /Get Directions/ }).click();
    await expect(
      page.getByText("Directions will be available in a later build step."),
    ).toBeVisible();
  });

  test("returns to the Places Vault", async ({ page }) => {
    await page.getByRole("link", { name: "Back to Places Vault" }).click();
    await expect(page).toHaveURL(/\/places$/);
  });
});

test("Shah Jalal dossier reflows without horizontal overflow", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/places/shah-jalal-dargah-complex");

  const widths = await page.evaluate(() => ({
    viewport: innerWidth,
    document: document.documentElement.scrollWidth,
  }));
  expect(widths.document).toBeLessThanOrEqual(widths.viewport);
  await expect(page.getByText("Source-reviewed prototype:")).toBeVisible();
});
