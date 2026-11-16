import { expect, test } from "./fixtures";

const retiredFoodTerm = ["sat", "kara"].join("");

const implementedRoutes = [
  "/",
  "/places",
  "/places/prithimpasha-zamindar-bari",
  "/places/shah-jalal-dargah-complex",
  "/places/ali-amjad-clock-keane-bridge",
  "/places/irabati-panthashala",
  "/food",
  "/food/gopal-mishty-ghor-sylhet",
  "/culture",
  "/culture/sylheti-dhamail",
  "/add",
];

test.describe("real prototype photography", () => {
  for (const route of implementedRoutes) {
    test(`loads every local photograph on ${route}`, async ({ page }) => {
      await page.goto(route);

      const contentImages = page.locator('img:not([alt="Digital Heritage Ecosystem emblem"])');
      await expect(contentImages.first()).toBeVisible();
      const imageCount = await contentImages.count();

      for (let index = 0; index < imageCount; index += 1) {
        const image = contentImages.nth(index);
        await image.scrollIntoViewIfNeeded();
        await expect.poll(() => image.evaluate((element: HTMLImageElement) => element.complete && element.naturalWidth > 0)).toBe(true);
        await expect.poll(() => image.evaluate((element: HTMLImageElement) => new URL(element.currentSrc || element.src).origin === window.location.origin)).toBe(true);
        await expect(image).toHaveAttribute("alt", /\S+/);
      }
    });
  }

  test("publishes complete image credits and prototype warnings", async ({ page }) => {
    await page.goto("/image-credits");

    await expect(page.getByRole("heading", { name: "Image Credits & Rights" })).toBeVisible();
    await expect(page.getByText("Prototype media—rights review pending")).toBeVisible();
    await expect(page.getByText("Prototype only", { exact: true })).toHaveCount(6);
    await expect(page.getByText("Cleared", { exact: true })).toHaveCount(3);
    await expect(page.locator("main article")).toHaveCount(9);
    await expect(page.getByRole("link", { name: "Open original source ↗" })).toHaveCount(4);
    await expect(page.getByText("User-supplied file; original source not provided.")).toHaveCount(5);
    await expect(
      page.getByText(new RegExp(retiredFoodTerm, "i")),
    ).toHaveCount(0);
  });

  test("exposes the credits register from an implemented screen", async ({ page }) => {
    await page.goto("/");
    await page.getByRole("link", { name: "Image credits & media rights" }).click();
    await expect(page).toHaveURL(/\/image-credits$/);
  });
});
