import { expect, test } from "./fixtures";

test.describe("Ali Amjad and Keane Bridge heritage-place dossier", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto("/places/ali-amjad-clock-keane-bridge");
  });

  test("renders the paired landmarks with distinct chronology", async ({ page }) => {
    await expect(
      page.getByRole("heading", {
        name: "Ali Amjad's Clock & Keane Bridge",
      }),
    ).toBeVisible();
    await expect(page.getByText("আলী আমজাদের ঘড়ি ও কীন ব্রিজ")).toBeVisible();
    await expect(page.getByText("Source Reviewed", { exact: true })).toBeVisible();
    await expect(
      page.getByRole("img", {
        name: "Keane Bridge and Ali Amjad's Clock beside the Surma River in Sylhet",
      }).first(),
    ).toBeVisible();
    await expect(page.getByText(/Clock tower: 1874/)).toBeVisible();
    await expect(page.getByText(/Keane Bridge: opened 1936/)).toBeVisible();
    await expect(page.getByText(/differ on whether Ali Amjad Khan/)).toBeVisible();
    await expect(page.getByText("Engineering Heritage", { exact: true })).toBeVisible();
    await expect(page.getByText("Visitor Etiquette:", { exact: true })).toBeVisible();
  });

  test("publishes sources and links to the connected Prithimpasha record", async ({
    page,
  }) => {
    await expect(
      page.getByRole("link", { name: /Sylhet district heritage — District Administration/ }),
    ).toBeVisible();
    await expect(
      page.getByRole("link", { name: /Bangladesh National Portal/ }),
    ).toBeVisible();
    await expect(
      page.getByRole("link", { name: /IABSE-JSCE conference/ }),
    ).toBeVisible();
    await expect(page.getByRole("link", { name: /Prothom Alo/ })).toBeVisible();
    await expect(
      page.getByRole("link", { name: /The Financial Express/ }),
    ).toBeVisible();

    await page.getByRole("link", { name: /Prithimpasha Zamindar Bari/ }).click();
    await expect(page).toHaveURL(/\/places\/prithimpasha-zamindar-bari$/);
  });

  test("copies the bridge reference point and keeps directions deferred", async ({
    page,
  }) => {
    await page.getByRole("button", { name: "Copy" }).click();
    await expect(
      page.getByText(/Coordinates(?: copied)?: 24\.887970° N, 91\.867934° E/),
    ).toBeVisible();

    await page.getByRole("button", { name: /Get Directions/ }).click();
    await expect(
      page.getByText("Directions will be available in a later build step."),
    ).toBeVisible();
  });
});

test("Ali Amjad and Keane Bridge dossier reflows without overflow", async ({
  page,
}) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/places/ali-amjad-clock-keane-bridge");

  const widths = await page.evaluate(() => ({
    viewport: innerWidth,
    document: document.documentElement.scrollWidth,
  }));
  expect(widths.document).toBeLessThanOrEqual(widths.viewport);
  await expect(page.getByText("Source-reviewed prototype:")).toBeVisible();
});
