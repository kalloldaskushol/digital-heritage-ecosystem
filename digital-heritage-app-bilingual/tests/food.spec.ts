import { expect, test } from "./fixtures";

test.describe("Food Heritage Vault", () => {
  test.beforeEach(async ({ page }) => {
    await page.goto("/food");
  });

  test("shows the approved Gopal candidate without reintroducing Satkara", async ({ page }) => {
    await expect(page.getByRole("heading", { name: "Food Heritage Vault" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Gopal Mishty Ghor" })).toBeVisible();
    await expect(page.getByText("Under Review", { exact: true })).toBeVisible();
    await expect(page.getByText(/satkara/i)).toHaveCount(0);

    const image = page.getByRole("img", {
      name: "Bowls and trays displaying orange and white sweets at Gopal Misti Ghor",
    });
    await expect(image).toBeVisible();
    await expect(image).toHaveCSS("object-fit", "contain");
  });

  test("searches local candidates and provides a recoverable empty state", async ({ page }) => {
    const search = page.getByRole("searchbox", { name: "Search Food Vault" });
    await search.fill("not in the pilot");
    await expect(page.getByRole("heading", { name: "No food candidates found" })).toBeVisible();
    await page.getByRole("button", { name: "Show all candidates" }).click();
    await expect(page.getByRole("heading", { name: "Gopal Mishty Ghor" })).toBeVisible();
  });

  test("opens the candidate dossier and keeps map behavior deferred", async ({ page }) => {
    await page.getByRole("link", { name: "Review Candidate" }).click();
    await expect(page).toHaveURL(/\/food\/gopal-mishty-ghor-sylhet$/);
    await expect(page.getByRole("heading", { name: "What is currently known" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Verification still needed" })).toBeVisible();
    await expect(page.getByText("Founding history and establishment date")).toBeVisible();
    await expect(page.getByRole("link", { name: /Google Maps listing/ })).toHaveAttribute(
      "href",
      /query_place_id=ChIJTQrFXgBVUDcR11cSClLYZek/,
    );

    await page.getByRole("button", { name: "Directions" }).click();
    await expect(page.getByText("Directions remain deferred until the map phase.")).toBeVisible();
  });

  test("is reachable from Explore and fits narrow mobile widths", async ({ page }) => {
    await page.setViewportSize({ width: 320, height: 844 });
    await page.goto("/");
    await page.getByRole("link", { name: /Food 18 Recipes/ }).click();
    await expect(page).toHaveURL(/\/food$/);
    const overflow = await page.evaluate(
      () => document.documentElement.scrollWidth - document.documentElement.clientWidth,
    );
    expect(overflow).toBeLessThanOrEqual(1);
  });
});
