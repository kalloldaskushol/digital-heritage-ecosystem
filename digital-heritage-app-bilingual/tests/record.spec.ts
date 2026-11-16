import { expect, test } from "./fixtures";

const retiredFoodTerm = ["sat", "kara"].join("");

test.describe("Prithimpasha heritage-place dossier", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto("/places/prithimpasha-zamindar-bari");
  });

  test("renders the complete source-reviewed record hierarchy", async ({ page }) => {
    await expect(page.getByRole("heading", { name: "Prithimpasha Zamindar Bari" })).toBeVisible();
    await expect(page.getByText("পৃথিমপাশা জমিদার বাড়ি")).toBeVisible();
    await expect(page.getByText("Source Reviewed", { exact: true })).toBeVisible();
    await expect(
      page.getByRole("img", {
        name: "White heritage building with arched verandas and a red roof at Prithimpasha Zamindar Bari",
      }),
    ).toBeVisible();
    await expect(page.getByRole("heading", { name: "Historical Lineage" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Why It Matters" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Visitor Guide & Stewardship" })).toBeVisible();
    await expect(page.getByText("Site Conditions", { exact: true })).toBeVisible();
    await expect(page.getByText("Visitor Etiquette:", { exact: true })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Connected Heritage" })).toBeVisible();
    await expect(page.getByText("Related", { exact: true })).toBeVisible();
    await expect(page.getByText("Ali Amjad's Clock & Keane Bridge")).toBeVisible();
    await expect(
      page.getByText(new RegExp(retiredFoodTerm, "i")),
    ).toHaveCount(0);
    await expect(page.getByRole("heading", { name: "Sources & Verification" })).toBeVisible();
    await expect(page.getByRole("link", { name: /Moulvibazar District Administration/ })).toBeVisible();
    await expect(page.getByRole("link", { name: /Beautiful Bangladesh/ })).toBeVisible();
    await expect(page.getByRole("link", { name: /Government portal/ })).toBeVisible();
    await expect(page.getByRole("link", { name: /Jugantor/ })).toBeVisible();
  });

  test("copies coordinates and protects deferred actions", async ({ page }) => {
    await page.getByRole("button", { name: "Copy" }).click();
    await expect(
      page.getByText(/Coordinates(?: copied)?: 24\.440881° N, 91\.995096° E/),
    ).toBeVisible();
    await page.getByRole("button", { name: /Get Directions/ }).click();
    await expect(page.getByText("Directions will be available in a later build step.")).toBeVisible();
  });

  test("returns to the Places Vault", async ({ page }) => {
    await page.getByRole("link", { name: "Back to Places Vault" }).click();
    await expect(page).toHaveURL(/\/places$/);
  });
});

test("record dossier reflows without horizontal overflow", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/places/prithimpasha-zamindar-bari");
  const widths = await page.evaluate(() => ({ viewport: innerWidth, document: document.documentElement.scrollWidth }));
  expect(widths.document).toBeLessThanOrEqual(widths.viewport);
  await expect(page.getByText("Source-reviewed prototype:")).toBeVisible();
});

test("redirects the former Jaintapur dossier URL", async ({ page }) => {
  await page.goto("/places/jaintapur-megalithic-tombs");
  await expect(page).toHaveURL(/\/places\/prithimpasha-zamindar-bari$/);
  await expect(page.getByRole("heading", { name: "Prithimpasha Zamindar Bari" })).toBeVisible();
});
