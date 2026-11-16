import { expect, test } from "./fixtures";

const retiredFoodTerm = ["sat", "kara"].join("");

test.describe("Sylhet Explore screen", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto("/");
  });

  test("renders the approved mobile structure and Add navigation label", async ({ page }) => {
    await expect(
      page.getByRole("heading", { name: "Living Tapestry of Sylhet" }),
    ).toBeVisible();
    await expect(
      page.getByRole("img", { name: "Digital Heritage Ecosystem emblem" }),
    ).toBeVisible();

    const mobileNav = page.getByRole("navigation", { name: "Mobile primary" });
    await expect(mobileNav.getByText("Explore", { exact: true })).toBeVisible();
    await expect(mobileNav.getByText("Add", { exact: true })).toBeVisible();

    const viewportMetrics = await page.evaluate(() => ({
      viewport: window.innerWidth,
      document: document.documentElement.scrollWidth,
    }));
    expect(viewportMetrics.document).toBeLessThanOrEqual(viewportMetrics.viewport);
  });

  test("filters local fixtures and provides a useful empty state", async ({ page }) => {
    const search = page.getByRole("searchbox", {
      name: "Search pilot heritage records",
    });

    await search.fill("gopal");
    await expect(page.getByText("Gopal Mishty Ghor")).toBeVisible();
    await expect(page.getByText("Under Review", { exact: true })).toBeVisible();
    await expect(
      page.getByRole("img", {
        name: "Bowls and trays displaying orange and white sweets at Gopal Misti Ghor",
      }),
    ).toBeVisible();
    await expect(page.getByText("Jaintapur Rajbari Ruins")).toHaveCount(0);

    await search.fill(retiredFoodTerm);
    await expect(
      page.getByRole("heading", { name: "No pilot records found" }),
    ).toBeVisible();

    await page.getByText("Clear search", { exact: true }).click();
    await expect(page.getByText("Jaintapur Rajbari Ruins")).toBeVisible();
    await expect(
      page.getByText(new RegExp(retiredFoodTerm, "i")),
    ).toHaveCount(0);
  });

  test("shows the Gopal photograph at a readable size without cropping it", async ({ page }) => {
    const card = page.locator("article").filter({ hasText: "Gopal Mishty Ghor" });
    const image = card.getByRole("img", {
      name: "Bowls and trays displaying orange and white sweets at Gopal Misti Ghor",
    });

    await expect(image).toBeVisible();
    const box = await image.boundingBox();
    expect(box?.height).toBeGreaterThanOrEqual(220);
    await expect(image).toHaveCSS("object-fit", "contain");
    await expect
      .poll(() =>
        image.evaluate((element: HTMLImageElement) => {
          const optimizedUrl = new URL(element.currentSrc || element.src);
          return optimizedUrl.searchParams.get("url");
        }),
      )
      .toBe("/images/Gopal Misti Ghor.png?v=2cf28ad9");
  });

  test("shows the complete Rajbari ruin without a zoomed crop", async ({ page }) => {
    const card = page.locator("article").filter({ hasText: "Jaintapur Rajbari Ruins" });
    const image = card.getByRole("img", {
      name: "Overgrown domed brick ruin at Jaintapur Rajbari",
    });

    await expect(image).toBeVisible();
    await expect(image).toHaveCSS("object-fit", "contain");
  });

  test("opens the location sheet, changes scope, and closes with Escape", async ({ page }) => {
    await page.getByRole("button", { name: /Switch/ }).click();
    const dialog = page.getByRole("dialog", { name: "Choose survey scope" });
    await expect(dialog).toBeVisible();

    await dialog.getByRole("button", { name: /Sylhet Sadar/ }).click();
    await expect(page.getByText("Sylhet > Sylhet Sadar")).toBeVisible();
    await expect(page.getByText("Survey scope changed to Sylhet Sadar.")).toBeVisible();

    await page.getByRole("button", { name: /Sylhet Division/ }).click();
    await expect(dialog).toBeVisible();
    await page.keyboard.press("Escape");
    await expect(dialog).toBeHidden();
  });

  test("opens the implemented Places and Add destinations", async ({ page }) => {
    await page.getByRole("link", { name: /Places 24 Dossiers/ }).click();
    await expect(page).toHaveURL(/\/places$/);
    await page.getByRole("link", { name: "Add", exact: true }).click();
    await expect(page).toHaveURL(/\/add$/);
    await expect(page.getByRole("heading", { name: /Contribute Heritage/ })).toBeVisible();
  });
});

test("reflows cleanly on desktop", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await page.goto("/");

  await expect(page.getByRole("navigation", { name: "Primary" })).toBeVisible();
  await expect(page.getByRole("navigation", { name: "Mobile primary" })).toBeHidden();
  await expect(page.locator("article")).toHaveCount(3);

  const viewportMetrics = await page.evaluate(() => ({
    viewport: window.innerWidth,
    document: document.documentElement.scrollWidth,
  }));
  expect(viewportMetrics.document).toBeLessThanOrEqual(viewportMetrics.viewport);
});

test("fits the supplied 278px reference width without page overflow", async ({ page }) => {
  await page.setViewportSize({ width: 278, height: 820 });
  await page.goto("/");

  const metrics = await page.evaluate(() => ({
    viewport: window.innerWidth,
    document: document.documentElement.scrollWidth,
    overflowing: Array.from(document.querySelectorAll<HTMLElement>("body *"))
      .map((element) => {
        const rect = element.getBoundingClientRect();
        return {
          tag: element.tagName,
          className: element.className.toString().slice(0, 120),
          text: element.innerText?.trim().slice(0, 50) ?? "",
          left: Math.round(rect.left),
          right: Math.round(rect.right),
        };
      })
      .filter((element) => element.left < -1 || element.right > window.innerWidth + 1)
      .slice(0, 12),
  }));

  expect(metrics.document, JSON.stringify(metrics.overflowing, null, 2)).toBeLessThanOrEqual(
    metrics.viewport,
  );
});
