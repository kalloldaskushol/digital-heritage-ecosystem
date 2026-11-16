import { expect, test, type Locator } from "./fixtures";

async function heroAppearance(hero: Locator) {
  return hero.evaluate((element) => {
    const read = (node: Element, properties: string[], pseudo?: string) => {
      const style = getComputedStyle(node, pseudo);
      return Object.fromEntries(properties.map((property) => [property, style.getPropertyValue(property)]));
    };
    const paragraphs = element.querySelectorAll("p");
    const input = element.querySelector("input")!;
    const textProperties = ["font-family", "font-size", "font-weight", "line-height", "letter-spacing", "color", "margin-top", "margin-bottom"];
    return {
      card: read(element, ["background-color", "background-image", "border-top-width", "border-radius", "box-shadow", "padding-top", "padding-bottom", "padding-left", "padding-right"]),
      eyebrow: read(paragraphs[0], textProperties),
      title: read(element.querySelector("h1")!, textProperties),
      description: read(paragraphs[1], textProperties),
      search: read(input, ["height", "background-color", "border-color", "border-radius", "color", "padding-left", "padding-right", "font-family", "font-size"]),
      placeholder: read(input, ["color"], "::placeholder"),
      icon: read(element.querySelector("form svg")!, ["color", "width", "height"]),
    };
  });
}

test.describe("Culture Vault", () => {
  test.beforeEach(async ({ page }) => {
    await page.goto("/culture");
  });

  for (const width of [320, 390, 540, 820, 1280]) {
    test(`matches Explore's hero styling at ${width}px without changing culture content`, async ({ page }, testInfo) => {
      await page.setViewportSize({ width, height: 900 });
      await page.goto("/");
      await page.evaluate(() => document.fonts.ready);
      const reference = await heroAppearance(page.getByRole("region", { name: "Living Tapestry of Sylhet", exact: true }));
      const referenceSearch = page.getByRole("searchbox", { name: "Search pilot heritage records" });
      await referenceSearch.focus();
      const focusedBackground = await referenceSearch.evaluate(async (element) => {
        await Promise.all(element.getAnimations().map((animation) => animation.finished));
        return getComputedStyle(element).backgroundColor;
      });
      await page.goto("/culture");
      await page.evaluate(() => document.fonts.ready);
      const hero = page.getByRole("region", { name: "Culture Vault", exact: true });
      expect(await heroAppearance(hero)).toEqual(reference);
      await expect(hero).toContainText("Sylhet pilot · Living heritage");
      await expect(hero).toContainText("Document living traditions, community practices, music, festivals, and cultural knowledge with dignity, evidence, and custodial consent.");
      const search = page.getByRole("searchbox", { name: "Search Culture Vault" });
      await expect(search).toHaveAttribute("placeholder", "Search traditions, festivals, and communities...");
      expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
      if (width === 390 || width === 1280) await hero.screenshot({ path: testInfo.outputPath(`culture-hero-${width}.png`) });
      await search.focus();
      await expect(search).toHaveCSS("background-color", focusedBackground);
      await search.fill("dhamail");
      await expect(page.getByRole("heading", { name: "Sylheti Dhamail Folk Dance" })).toBeVisible();
      const clear = page.getByRole("button", { name: "Clear culture search" });
      await expect(clear).toHaveCSS("color", "rgb(255, 255, 255)");
      await clear.click();
      await expect(search).toHaveValue("");
      await expect(page.getByRole("heading", { name: "Khasi Seng Kut Snem" })).toBeVisible();
    });
  }

  for (const factor of [1.3, 2]) {
    test(`keeps the hero readable at 320px with ${factor * 100}% text`, async ({ page }) => {
      await page.setViewportSize({ width: 320, height: 844 });
      const hero = page.getByRole("region", { name: "Culture Vault", exact: true });
      await hero.evaluate((element, scale) => {
        const nodes = Array.from(element.querySelectorAll<HTMLElement>("p, h1, input"));
        const sizes = nodes.map((node) => ({ node, size: parseFloat(getComputedStyle(node).fontSize), line: parseFloat(getComputedStyle(node).lineHeight) }));
        for (const { node, size, line } of sizes) {
          node.style.fontSize = `${size * scale}px`;
          if (Number.isFinite(line)) node.style.lineHeight = `${line * scale}px`;
        }
      }, factor);
      expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
      for (const node of await hero.locator("h1, p, form").all()) expect(await node.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
      await page.getByRole("searchbox", { name: "Search Culture Vault" }).fill("no matching tradition");
      await expect(page.getByRole("heading", { name: "No culture records found" })).toBeVisible();
      await page.getByRole("button", { name: "Clear culture search" }).click();
      await expect(page.getByRole("heading", { name: "Sylheti Dhamail Folk Dance" })).toBeVisible();
    });
  }

  test("renders the two cautious culture records with local documentary media", async ({ page }) => {
    await expect(page.getByRole("heading", { name: "Culture Vault" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Sylheti Dhamail Folk Dance" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Khasi Seng Kut Snem" })).toBeVisible();
    await expect(page.getByText("Source Review Pending", { exact: true }).first()).toBeVisible();
    await expect(page.getByText("Under Review", { exact: true }).first()).toBeVisible();

    for (const image of await page.locator("main img").all()) {
      await expect(image).toBeVisible();
      await expect.poll(() => image.evaluate((element: HTMLImageElement) => new URL(element.currentSrc || element.src).origin === window.location.origin)).toBe(true);
    }
  });

  test("searches and filters culture fixtures with a recoverable empty state", async ({ page }) => {
    const search = page.getByRole("searchbox", { name: "Search Culture Vault" });
    await search.fill("dhamail");
    await expect(page.getByRole("heading", { name: "Sylheti Dhamail Folk Dance" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Khasi Seng Kut Snem" })).toHaveCount(0);

    await search.fill("");
    await page.getByRole("button", { name: "Community Traditions" }).click();
    await expect(page.getByRole("heading", { name: "Khasi Seng Kut Snem" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Sylheti Dhamail Folk Dance" })).toHaveCount(0);

    await page.getByRole("button", { name: "Sylhet Region" }).click();
    await expect(page.getByRole("heading", { name: "No culture records found" })).toBeVisible();
    await page.getByRole("button", { name: "Show all culture" }).click();
    await expect(page.getByRole("heading", { name: "Sylheti Dhamail Folk Dance" })).toBeVisible();
  });

  test("supports prototype bookmarks and safe deferred candidate feedback", async ({ page }) => {
    const save = page.getByRole("button", { name: "Save Khasi Seng Kut Snem" });
    await save.click();
    await expect(page.getByText("Khasi Seng Kut Snem saved to your prototype registry.")).toBeVisible();
    await page.getByRole("button", { name: /Review Candidate/ }).click();
    await expect(page.getByText("Khasi Seng Kut Snem dossier will be available in a later build step.")).toBeVisible();
  });

  test("opens the Dhamail dossier with responsible-publication sections and source", async ({ page }) => {
    await page.getByRole("link", { name: /Explore Culture Record/ }).click();
    await expect(page).toHaveURL(/\/culture\/sylheti-dhamail$/);
    await expect(page.getByRole("heading", { name: "Overview" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Historical Context" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Responsible Documentation" })).toBeVisible();
    await expect(page.getByRole("heading", { name: "Evidence Still Needed" })).toBeVisible();
    await expect(page.getByRole("link", { name: /The Daily Star/ })).toHaveAttribute("href", /thedailystar\.net/);
    await expect(page.getByText(/Surma Basin Ensemble/i)).toHaveCount(0);
    await expect(page.getByRole("button", { name: /Directions|Map/ })).toHaveCount(0);
  });

  test("is reachable from Explore and fits narrow mobile widths", async ({ page }) => {
    await page.setViewportSize({ width: 320, height: 844 });
    await page.goto("/");
    await page.getByRole("link", { name: /Culture 14 Living/ }).click();
    await expect(page).toHaveURL(/\/culture$/);
    const overflow = await page.evaluate(
      () => document.documentElement.scrollWidth - document.documentElement.clientWidth,
    );
    expect(overflow).toBeLessThanOrEqual(1);
  });
});
