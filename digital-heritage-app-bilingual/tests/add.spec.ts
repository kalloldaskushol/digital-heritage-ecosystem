import { expect, test } from "./fixtures";

test.describe("Add heritage contribution screen", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto("/add");
  });

  test("reproduces the supplied contribution hierarchy", async ({ page }) => {
    await expect(page.getByRole("heading", { name: /Contribute Heritage/ })).toBeVisible();
    await expect(page.getByText("Unverified Draft • খসড়া")).toBeVisible();
    await expect(page.getByRole("heading", { name: "1. Select Heritage Pillar" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "2. Heritage Details" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "3. Field Evidence" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "4. Tradition Bearer" })).toBeVisible();
    await expect(page.getByRole("button", { name: "Places স্থান ও স্থাপত্য" })).toHaveAttribute("aria-pressed", "true");
    await expect(page.getByText("2 / 3 added")).toBeVisible();
  });

  test("switches pillars and preserves an offline draft", async ({ page }) => {
    await page.getByRole("button", { name: "Culture লোকসংস্কৃতি" }).click();
    await expect(page.getByRole("button", { name: "Culture লোকসংস্কৃতি" })).toHaveAttribute("aria-pressed", "true");

    const title = page.getByLabel(/Asset Title/);
    await title.fill("Test community heritage");
    await page.getByRole("button", { name: /Save Offline Draft/ }).click();
    await expect(page.getByText("Offline prototype draft saved on this device.")).toBeVisible();
    await page.reload();
    await expect(title).toHaveValue("Test community heritage");
  });

  test("manages local field evidence within the three-item limit", async ({ page }) => {
    await page.locator('input[type="file"]').setInputFiles({
      name: "field-note.png",
      mimeType: "image/png",
      buffer: Buffer.from("local prototype image"),
    });
    await expect(page.getByText("3 / 3 added")).toBeVisible();
    await expect(page.getByText("field-note.png")).toBeVisible();

    await page.getByRole("button", { name: "Remove IMG_0921.jpg" }).click();
    await expect(page.getByText("2 / 3 added")).toBeVisible();
  });

  test("keeps the Tradition Bearer switch thumb inside its track", async ({ page }) => {
    const traditionSwitch = page.getByRole("switch", {
      name: "Include a tradition bearer",
    });
    const thumb = traditionSwitch.locator("span");

    for (const checked of ["true", "false"]) {
      await expect(traditionSwitch).toHaveAttribute("aria-checked", checked);
      const [trackBox, thumbBox] = await Promise.all([
        traditionSwitch.boundingBox(),
        thumb.boundingBox(),
      ]);
      expect(trackBox).not.toBeNull();
      expect(thumbBox).not.toBeNull();
      expect(thumbBox!.x).toBeGreaterThanOrEqual(trackBox!.x);
      expect(thumbBox!.x + thumbBox!.width).toBeLessThanOrEqual(
        trackBox!.x + trackBox!.width,
      );
      if (checked === "true") await traditionSwitch.click();
    }

    await expect(page.getByLabel("Tradition bearer name")).toBeHidden();
  });

  test("validates required information and simulates curation submission", async ({ page }) => {
    const title = page.getByLabel(/Asset Title/);
    await title.fill("");
    await page.getByRole("button", { name: /Review & Submit Asset/ }).click();
    await expect(page.getByText("Add an asset title before continuing.")).toBeVisible();

    await title.fill("Bhobanipur Ancient Menhir");
    await page.getByRole("button", { name: /Review & Submit Asset/ }).click();
    await expect(page.getByRole("button", { name: /Submitted for Curation/ })).toBeVisible();
    await expect(page.getByText(/No data was sent to a server/)).toBeVisible();
  });
});

test("Add screen reflows without horizontal overflow", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/add");
  const widths = await page.evaluate(() => ({ viewport: innerWidth, document: document.documentElement.scrollWidth }));
  expect(widths.document).toBeLessThanOrEqual(widths.viewport);
  await expect(page.getByRole("heading", { name: "2. Heritage Details" })).toBeVisible();
  await expect(page.getByRole("heading", { name: "3. Field Evidence" })).toBeVisible();
});
