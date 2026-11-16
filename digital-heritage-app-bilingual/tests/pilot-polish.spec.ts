import { expect, test, type Page } from "./fixtures";

async function enlargeText(page: Page, factor: number) {
  await page.evaluate((scale) => {
    const nodes = Array.from(document.querySelectorAll<HTMLElement>("body *")).filter((node) =>
      !node.closest("svg, nextjs-portal") && !node.classList.contains("sr-only") &&
      (["INPUT", "TEXTAREA", "SELECT"].includes(node.tagName) || Array.from(node.childNodes).some((child) => child.nodeType === Node.TEXT_NODE && child.textContent?.trim())));
    const sizes = nodes.map((node) => ({ node, font: parseFloat(getComputedStyle(node).fontSize), line: parseFloat(getComputedStyle(node).lineHeight) }));
    for (const { node, font, line } of sizes) { node.style.fontSize = `${font * scale}px`; if (Number.isFinite(line)) node.style.lineHeight = `${line * scale}px`; }
  }, factor);
}

for (const route of ["/", "/places"]) {
  test(`${route} location sheet traps focus, locks scrolling and restores each opener on all close paths`, async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 }); await page.goto(route);
    const trigger = route === "/" ? page.getByRole("button", { name: "Switch", exact: true }) : page.getByRole("button", { name: /Sylhet Division/ });
    const sheet = page.getByRole("dialog", { name: "Choose survey scope" });
    await trigger.click(); const close = sheet.getByRole("button", { name: "Close location selector" });
    await expect(close).toBeFocused();
    expect(await page.evaluate(() => document.body.style.overflow)).toBe("hidden");
    await close.press("Shift+Tab"); await expect(sheet.getByRole("button", { name: /Kulaura/ })).toBeFocused();
    await page.keyboard.press("Tab"); await expect(close).toBeFocused();
    for (let i = 0; i < 14; i++) { await page.keyboard.press("Tab"); expect(await page.evaluate(() => !!document.activeElement?.closest("dialog"))).toBe(true); }
    await page.keyboard.press("Escape"); await expect(sheet).toBeHidden(); await expect(trigger).toBeFocused();
    expect(await page.evaluate(() => document.body.style.overflow)).toBe("");
    await trigger.click(); await sheet.getByRole("button", { name: /Kulaura/ }).click(); await expect(sheet).toBeHidden(); await expect(trigger).toBeFocused();
    if (route === "/places") await expect(page.locator("main article")).toHaveCount(1);
    await trigger.click(); await close.click(); await expect(trigger).toBeFocused();
    await trigger.click(); await page.locator("[data-location-backdrop]").click({ position: { x: 1, y: 1 } }); await expect(sheet).toBeHidden(); await expect(trigger).toBeFocused();
  });
}

test("demo counts, distances and deferred map labels never imply live GPS or pins", async ({ page }) => {
  await page.goto("/"); await expect(page.getByText("Demo counts", { exact: true })).toBeVisible(); await expect(page.getByText("Demo distances", { exact: true })).toBeVisible();
  await expect(page.getByText("GPS Active", { exact: true })).toHaveCount(0); await expect(page.getByText("56 Records", { exact: true })).toHaveCount(0);
  await expect(page.getByText(/Demo grid:/)).toBeVisible();
  await page.goto("/places"); await expect(page.getByRole("button", { name: "Switch to Map View (Coming Later)" })).toBeVisible();
  await expect(page.getByText(/38 Pins/)).toHaveCount(0);
});

test("search and Super Admin menu controls reference existing targets only", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 }); await page.goto("/places");
  const search = page.getByRole("button", { name: "Search archive" }); await expect(search).not.toHaveAttribute("aria-controls");
  await search.click(); await expect(search).toHaveAttribute("aria-controls", "vault-search-panel"); await expect(page.locator("#vault-search-panel")).toBeVisible();
  await search.click(); await expect(search).not.toHaveAttribute("aria-controls");
  await page.goto("/super-admin"); const menu = page.getByRole("button", { name: "Open Super Admin menu" }); await expect(menu).not.toHaveAttribute("aria-controls");
  await menu.click(); const close = page.getByRole("button", { name: "Close Super Admin menu" }); await expect(close).toHaveAttribute("aria-controls", "super-admin-menu"); await expect(page.locator("#super-admin-menu")).toBeVisible();
  await page.keyboard.press("Escape"); await expect(menu).not.toHaveAttribute("aria-controls"); await expect(menu).toBeFocused();
});

for (const route of ["/", "/places", "/food", "/culture", "/registry"]) {
  for (const factor of [1.3, 2]) {
    test(`${route} mobile labels stay inside their slots with ${factor * 100}% text`, async ({ page }) => {
      await page.setViewportSize({ width: 320, height: 844 }); await page.goto(route); await enlargeText(page, factor);
      const nav = page.getByRole("navigation", { name: "Mobile primary" });
      const escaped = await nav.evaluate((node) => Array.from(node.children).flatMap((slot) => {
        const bounds = slot.getBoundingClientRect(); const walker = document.createTreeWalker(slot, NodeFilter.SHOW_TEXT); const errors: string[] = [];
        while (walker.nextNode()) { const text = walker.currentNode; if (!text.textContent?.trim()) continue; const range = document.createRange(); range.selectNodeContents(text); if (Array.from(range.getClientRects()).some((rect) => rect.left < bounds.left - 1 || rect.right > bounds.right + 1)) errors.push(text.textContent.trim()); }
        return errors;
      }));
      expect(escaped).toEqual([]);
      const lastLink = page.locator("body > footer").getByRole("link", { name: "Image credits & media rights" }); await lastLink.scrollIntoViewIfNeeded();
      await page.evaluate(() => window.scrollTo({ top: document.documentElement.scrollHeight, behavior: "instant" }));
      const [footerBox, navBox] = await Promise.all([lastLink.boundingBox(), nav.boundingBox()]); expect(footerBox!.y + footerBox!.height).toBeLessThanOrEqual(navBox!.y);
      expect(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth)).toBe(true);
    });
  }
}

for (const record of ["prithimpasha-zamindar-bari", "shah-jalal-dargah-complex", "ali-amjad-clock-keane-bridge", "irabati-panthashala"]) {
  for (const width of [320, 390, 820, 1280]) {
    test(`${record} sections and sticky actions remain within ${width}px at 200% text`, async ({ page }) => {
      await page.setViewportSize({ width, height: 844 }); await page.goto(`/places/${record}`); await enlargeText(page, 2);
      const outOfBounds = await page.locator("main section, main h2, main a, main button, main p").evaluateAll((nodes) => nodes.filter((node) => {
        const box = node.getBoundingClientRect(); return box.width && (box.left < -1 || box.right > innerWidth + 1 || node.scrollWidth > node.clientWidth + 2);
      }).map((node) => node.textContent?.trim().slice(0, 80)));
      expect(outOfBounds).toEqual([]);
      const directions = page.getByRole("button", { name: "Get Directions", exact: true }); await directions.click(); await expect(page.getByText("Directions will be available in a later build step.")).toBeVisible();
      await page.getByRole("link", { name: "Report Update", exact: true }).click(); await expect(page).toHaveURL(/\/add\?mode=report$/);
    });
  }
}

test("320px enlarged location sheet scrolls in a short viewport and remains keyboard accessible", async ({ page }) => {
  await page.setViewportSize({ width: 320, height: 473 }); await page.goto("/"); await page.getByRole("button", { name: "Switch", exact: true }).click(); await enlargeText(page, 2);
  const sheet = page.getByRole("dialog", { name: "Choose survey scope" }); const last = sheet.getByRole("button", { name: /Kulaura/ }); await last.focus();
  const box = await last.boundingBox(); expect(box!.y).toBeGreaterThanOrEqual(0); expect(box!.y + box!.height).toBeLessThanOrEqual(473);
  await page.keyboard.press("Escape"); await expect(page.getByRole("button", { name: "Switch", exact: true })).toBeFocused();
});
