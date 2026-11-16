import { expect, test } from "./fixtures";

const recordPath = "/places/irabati-panthashala";

test("finds Irabati through area filtering, saves it and opens its dossier", async ({
  page,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/places");
  await page.getByRole("button", { name: "Jaintiapur", exact: true }).click();
  await expect(page.locator("article")).toHaveCount(1);
  await page.getByRole("button", { name: "Save Irabati Panthashala" }).click();
  await expect(
    page.getByRole("button", { name: "Remove Irabati Panthashala" }),
  ).toHaveAttribute("aria-pressed", "true");
  await page.getByRole("link", { name: "Explore Record" }).click();
  await expect(page).toHaveURL(recordPath);
  await expect(page.getByText("ইরাবতী পান্থশালা", { exact: true })).toBeVisible();
  await expect(page.getByText(/construction date/i).first()).toBeVisible();
  await expect(page.getByText(/different interpretations of its original role/)).toBeVisible();
});

test("provides traceable sources and does not offer unverified coordinates to copy", async ({
  page,
}) => {
  await page.goto(recordPath);
  const location = page.getByRole("region", { name: "Record location" });
  await expect(location).toContainText("Near Sarighat, Sylhet–Tamabil Road");
  await expect(location).toContainText("Coordinates pending verification");
  await expect(page.getByRole("button", { name: "Copy", exact: true })).toHaveCount(0);

  const archaeology = page.getByRole("link", {
    name: /Archaeological site list — Department of Archaeology/,
  });
  await expect(archaeology).toHaveAttribute(
    "href",
    "https://archaeology.gov.bd/site/page/33b15f5f-82e4-426a-8028-c39f221a468d/সকল-তালিকা",
  );
  await expect(archaeology).toHaveAttribute("target", "_blank");
  await expect(page.getByRole("link", { name: /Sylhet District Administration/ }))
    .toHaveAttribute("href", "https://sylhet.gov.bd/pages/tourist-spot/696ca15383f6c1a51f3ab456");
  await expect(page.getByRole("link", { name: /The Daily Star/ }))
    .toHaveAttribute("href", "https://online-bn.thedailystar.net/news/bangladesh/news-662796");
  await expect(page.getByText(/not yet an officially verified project record/)).toBeVisible();
});

test("keeps deferred actions on the dossier and opens the existing report flow", async ({
  page,
}) => {
  await page.goto(recordPath);
  await page.getByRole("button", { name: "Get Directions" }).click();
  await expect(page.getByText("Directions will be available in a later build step."))
    .toBeVisible();
  await expect(page).toHaveURL(recordPath);
  await page.getByRole("button", { name: /Jaintapur Rajbari Ruins/ }).click();
  await expect(page.getByText("Jaintapur Rajbari Ruins will be available in a later build step."))
    .toBeVisible();
  await page.getByRole("link", { name: "Report Update" }).click();
  await expect(page).toHaveURL(/\/add\?mode=report$/);
  await page.goto(recordPath);
  await page.getByRole("link", { name: "Back to Places Vault" }).click();
  await expect(page).toHaveURL(/\/places$/);
});

for (const viewport of [
  { width: 320, height: 800 },
  { width: 390, height: 844 },
  { width: 820, height: 1180 },
  { width: 1280, height: 900 },
]) {
  test(`Irabati imagery and location fit at ${viewport.width}px`, async ({ page }) => {
    await page.setViewportSize(viewport);
    await page.goto(recordPath);
    const hero = page.getByRole("img", {
      name: "Weathered masonry building with a sloping roof and arched openings at Irabati Panthashala in Jaintiapur",
    });
    await expect.poll(() => hero.evaluate((element: HTMLImageElement) =>
      element.complete && element.naturalWidth > 0,
    )).toBe(true);
    const location = page.getByRole("region", { name: "Record location" });
    const locationFits = await location.evaluate((element) =>
      element.scrollWidth <= element.clientWidth,
    );
    expect(locationFits).toBe(true);
    const dimensions = await page.evaluate(() => ({
      viewport: innerWidth,
      page: document.documentElement.scrollWidth,
    }));
    expect(dimensions.page).toBeLessThanOrEqual(dimensions.viewport);
  });
}
