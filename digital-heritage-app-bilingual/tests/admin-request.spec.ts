import { expect, test, type Page } from "./fixtures";

const path = "/request-admin";
const ack = "I understand that only Super Admin can approve access and assign my scope and permissions.";
const message = "Admin applications are not connected in this prototype. No request was sent and no permissions changed.";
const draftKey = "digital-heritage-contribution-draft-v1";
const savedKey = "digital-heritage-saved-heritage-v1";

async function enterExample(page: Page, agree = true) {
  await page.getByLabel(/Full Name/).fill("Example Citizen");
  await page.getByLabel(/Email Address/).fill("example@example.com");
  await page.getByLabel(/Upazila/).selectOption("Jaintiapur");
  if (agree) await page.getByRole("checkbox", { name: ack }).check();
}

test.describe("Admin request local-only preview", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
  });

  test("opens from Profile by keyboard and preserves the supplied screen hierarchy without fabricated claims", async ({ page }) => {
    await page.goto("/profile");
    const entry = page.getByRole("link", { name: "Request to Become Admin", exact: true });
    await expect(entry).toHaveAttribute("href", path);
    await entry.focus();
    await expect(entry).toHaveCSS("outline-style", "solid");
    await entry.press("Enter");
    await expect(page).toHaveURL(path);
    await expect(page).toHaveTitle("Request to Become Admin | Digital Heritage Ecosystem");
    await expect(page.locator("main h1, main h2")).toHaveText([
      "Help preserve local heritage", "Prototype preview", "Applicant Details", "Preferred Geographic Scope", "Administrative Responsibilities",
    ]);
    await expect(page.getByRole("heading", { name: "Experience & Motivation" })).toHaveCount(0);
    await expect(page.getByLabel(/Relevant Heritage Experience|Why would you like/)).toHaveCount(0);
    await expect(page.locator("textarea")).toHaveCount(0);
    await expect(page.locator('[lang="bn"]').first()).toHaveText("স্থানীয় ঐতিহ্য সংরক্ষণে অংশ নিন");
    for (const field of await page.locator('input:not([type="radio"]):not([type="checkbox"]), textarea').all()) await expect(field).toHaveValue("");
    await expect(page.getByRole("checkbox", { name: ack })).not.toBeChecked();
    await expect(page.getByRole("radio", { name: "Sylhet", exact: true })).toBeChecked();
    const text = await page.locator("body").innerText();
    expect(text).not.toMatch(/REF #|GOV-BD|Ministry|Antiquities Act|Commission Code|authorized|Regional Admin Petition|Ayesha|Syed Moinul|Verified Citizen|Prototype Mode Switcher|Show Errors|Result Notice/);
    await expect(page.locator('input[type="file"]')).toHaveCount(0);
    expect(await page.locator('meta[name="viewport"]').getAttribute("content")).not.toMatch(/user-scalable=no|maximum-scale=1/);
    await expect(page.getByRole("img")).toHaveCount(1);
    await expect(page.getByRole("img")).toHaveAttribute("alt", "Digital Heritage Ecosystem emblem");
    expect(await page.getByRole("img").evaluate((element: HTMLImageElement) => element.complete && element.naturalWidth > 0 && new URL(element.currentSrc).origin === location.origin)).toBe(true);
  });

  test("moves directly from geographic scope to responsibilities without the removed section", async ({ page }, testInfo) => {
    await page.goto(path);
    const upazila = page.getByLabel(/Upazila/);
    await upazila.focus();
    await upazila.press("Tab");
    await expect(page.getByRole("checkbox", { name: ack })).toBeFocused();
    await page.evaluate(() => document.fonts.ready);
    await page.evaluate(() => window.scrollTo({ top: 0, behavior: "instant" }));
    await page.screenshot({ path: testInfo.outputPath("request-admin-shortened.png"), fullPage: true });
  });

  for (const width of [320, 390, 820, 1280]) {
    test(`matches Explore's Add navigation styling and link at ${width}px`, async ({ page }, testInfo) => {
      await page.setViewportSize({ width, height: 844 });
      const mobile = width < 768;
      const nav = page.getByRole("navigation", { name: mobile ? "Mobile primary" : "Primary", exact: true });
      const add = nav.getByRole("link", { name: "Add", exact: true });
      const appearance = () => add.evaluate((element, isMobile) => {
        const style = getComputedStyle(element);
        const circle = isMobile ? element.querySelector("span") : null;
        const icon = circle?.querySelector("svg");
        return {
          color: style.color,
          ...(circle && icon ? {
            circleBackground: getComputedStyle(circle).backgroundColor,
            circleRadius: getComputedStyle(circle).borderRadius,
            circleWidth: circle.getBoundingClientRect().width,
            circleHeight: circle.getBoundingClientRect().height,
            iconWidth: icon.getBoundingClientRect().width,
            iconHeight: icon.getBoundingClientRect().height,
          } : {}),
        };
      }, mobile);
      await page.goto("/");
      const reference = await appearance();
      await add.hover();
      await expect(add).toHaveCSS("background-color", mobile ? "rgba(0, 0, 0, 0)" : "rgb(255, 240, 236)");
      const hoverBackground = await add.evaluate((element) => getComputedStyle(element).backgroundColor);
      await page.goto(path);
      await expect(add).toHaveAttribute("href", "/add");
      expect(await appearance()).toEqual(reference);
      await add.hover();
      await expect(add).toHaveCSS("background-color", hoverBackground);
      await add.focus();
      await expect(add).toHaveCSS("outline-style", "solid");
      expect((await add.boundingBox())!.height).toBeGreaterThanOrEqual(44);
      await expect(add).not.toHaveAttribute("aria-current", "page");
      if (width === 390) await nav.screenshot({ path: testInfo.outputPath("request-admin-add-navigation.png") });
      await add.press("Enter");
      await expect(page).toHaveURL(/\/add$/);
    });
  }

  test("uses only dependent pilot locations and clears stale upazilas on a district change", async ({ page }) => {
    await page.goto(path);
    const upazila = page.getByLabel(/Upazila/);
    await expect(upazila.locator("option")).toHaveText(["Select a pilot upazila", "Sylhet Sadar (সিলেট সদর)", "Jaintiapur (জৈন্তাপুর)"]);
    await upazila.selectOption("Jaintiapur");
    await page.getByRole("radio", { name: "Sylhet", exact: true }).focus();
    await page.getByRole("radio", { name: "Sylhet", exact: true }).press("ArrowRight");
    await expect(page.getByRole("radio", { name: "Moulvibazar" })).toBeChecked();
    await expect(upazila).toHaveValue("");
    await expect(upazila.locator("option")).toHaveText(["Select a pilot upazila", "Kulaura (কুলাউড়া)"]);
    await upazila.selectOption("Kulaura");
    await page.getByRole("radio", { name: "Sylhet", exact: true }).locator("..").click();
    await expect(upazila).toHaveValue("");
    await expect(page.getByText("Your preferred area is a request, not an assigned permission.")).toBeVisible();
  });

  test("validates required fields and email normally, clears corrected errors and focuses the first invalid field", async ({ page }) => {
    await page.goto(path);
    const button = page.getByRole("button", { name: "Preview Request", exact: true });
    await button.click();
    await expect(page.getByRole("form").getByRole("alert")).toContainText("Check the highlighted fields");
    await expect(page.getByLabel(/Full Name/)).toBeFocused();
    await expect(page.locator('[aria-invalid="true"]')).toHaveCount(4);
    await page.getByLabel(/Full Name/).fill("Example Citizen");
    await expect(page.getByText("Please enter your full name.")).toHaveCount(0);
    await page.getByLabel(/Email Address/).fill("invalid-address");
    await button.click();
    await expect(page.getByLabel(/Email Address/)).toBeFocused();
    await expect(page.getByText("Please enter a valid email address.")).toBeVisible();
    await expect(page.getByRole("heading", { name: "Request not submitted", exact: true })).toHaveCount(0);
    await enterExample(page, false);
    await button.click();
    await expect(page.getByRole("checkbox", { name: ack })).toBeFocused();
    await expect(page.getByText("Please acknowledge the Super Admin approval and permissions requirement.")).toBeVisible();
  });

  test("previews actual entries without experience, motivation or optional background, and allows editing", async ({ page }) => {
    await page.goto(path);
    await enterExample(page);
    await page.getByRole("button", { name: "Preview Request" }).click();
    await expect(page.getByRole("heading", { name: "Request not submitted", exact: true })).toBeFocused();
    await expect(page.getByRole("status", { name: "Admin request preview result" })).toHaveText(message);
    const summary = page.getByRole("region", { name: "Summary of Entered Request" });
    await expect(summary.locator("dd")).toHaveText(["Example Citizen", "Sylhet Division · Sylhet District · Jaintiapur Upazila", "Prototype preview — Not submitted"]);
    await expect(summary).not.toContainText(/experience|motivation/i);
    expect(await page.locator("main").innerText()).not.toMatch(/Pending|Approved|Application ID|session|submitted successfully/i);
    await page.getByRole("button", { name: "Edit Request Details" }).click();
    await expect(page.getByLabel(/Full Name/)).toHaveValue("Example Citizen");
    await expect(page.getByLabel(/Full Name/)).toBeFocused();
    await expect(page.getByLabel(/Email Address/)).toHaveValue("example@example.com");
    await expect(page.getByLabel(/Background or Community/)).toHaveValue("");
    await expect(page.getByRole("checkbox", { name: ack })).toBeChecked();
    await page.getByRole("radio", { name: "Moulvibazar" }).locator("..").click();
    await page.getByLabel(/Upazila/).selectOption("Kulaura");
    await page.getByRole("button", { name: "Preview Request" }).click();
    await expect(summary).toContainText("Sylhet Division · Moulvibazar District · Kulaura Upazila");
  });

  test("never transmits or persists entries, grants no permissions, and leaves existing draft/bookmark data unchanged", async ({ page }) => {
    await page.addInitScript(({ draftKey, savedKey }) => { localStorage.setItem(draftKey, "{corrupt draft untouched"); localStorage.setItem(savedKey, '{"version":1,"ids":["prithimpasha-zamindar-bari"]}'); }, { draftKey, savedKey });
    const writes: string[] = [];
    const leaks: string[] = [];
    page.on("request", (request) => {
      if (request.method() !== "GET") writes.push(request.url());
      if (/Example Citizen|example%40|example@example|Help document/.test(`${request.url()} ${request.postData() ?? ""}`)) leaks.push(request.url());
    });
    await page.goto(path);
    const before = await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }));
    await enterExample(page);
    await page.getByRole("button", { name: "Preview Request" }).click();
    await expect(page.getByRole("status", { name: "Admin request preview result" })).toHaveText(message);
    expect(await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }))).toEqual(before);
    expect(writes).toEqual([]);
    expect(leaks).toEqual([]);
    await expect(page).toHaveURL(path);
    await page.getByRole("link", { name: "Back to User Profile", exact: true }).last().click();
    await expect(page).toHaveURL(/\/profile$/);
    await expect(page.getByRole("heading", { name: "Account not connected" })).toBeVisible();
  });

  test("discards preview and personal fields after reload and leaving the page", async ({ page }) => {
    await page.goto(path);
    await enterExample(page);
    await page.getByRole("button", { name: "Preview Request" }).click();
    await page.reload();
    await expect(page.getByLabel(/Full Name/)).toHaveValue("");
    await expect(page.getByLabel(/Upazila/)).toHaveValue("");
    await expect(page.getByRole("checkbox", { name: ack })).not.toBeChecked();
    await enterExample(page);
    await page.getByRole("link", { name: "Back to User Profile", exact: true }).last().click();
    await page.getByRole("link", { name: "Request to Become Admin", exact: true }).click();
    await expect(page.getByLabel(/Full Name/)).toHaveValue("");
    await expect(page.getByLabel(/Email Address/)).toHaveValue("");
  });

  test("works when device storage is unavailable", async ({ page }) => {
    const errors: string[] = [];
    page.on("pageerror", (error) => errors.push(error.message));
    await page.addInitScript(() => {
      Storage.prototype.getItem = function () { throw new DOMException("Blocked", "SecurityError"); };
      Storage.prototype.setItem = function () { throw new DOMException("Blocked", "SecurityError"); };
    });
    await page.goto(path);
    await enterExample(page);
    await page.getByRole("button", { name: "Preview Request" }).click();
    await expect(page.getByRole("status", { name: "Admin request preview result" })).toHaveText(message);
    expect(errors).toEqual([]);
  });

  test("shows bilingual JavaScript guidance before this page can be opened", async ({ browser, baseURL }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto(baseURL + "/request-admin");
  await expect(page.locator('[data-language-selector]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'English', exact: true })).toBeDisabled();
  await expect(page.getByText('Enable JavaScript to select a language.', { exact: false })).toBeVisible();
  await expect(page.locator('form, input, textarea, select')).toHaveCount(0);
  await context.close();
});

  for (const width of [320, 390, 540, 820, 1280]) {
    test(`fits form, errors and result at ${width}px with correct navigation and unobscured actions`, async ({ page }) => {
      await page.setViewportSize({ width, height: width === 540 ? 870 : width === 820 ? 1180 : width >= 768 ? 900 : 844 });
      await page.goto(path);
      await page.evaluate(() => document.fonts.ready);
      const header = await page.locator("header").boundingBox();
      const hero = await page.getByRole("region", { name: "Help preserve local heritage" }).boundingBox();
      expect(hero!.y).toBeGreaterThanOrEqual(header!.y + header!.height + 10);
      const mobile = page.getByRole("navigation", { name: "Mobile primary" });
      const nav = width < 768 ? mobile : page.getByRole("navigation", { name: "Primary", exact: true });
      await expect(nav.locator("a, button")).toHaveText(["Explore", "Places", "Map", "Add", "Registry"]);
      await expect(nav.locator('[aria-current="page"]')).toHaveCount(0);
      await nav.getByRole("button", { name: "Map", exact: true }).click();
      await expect(page.getByRole("status", { name: "Pilot feedback" })).toHaveText("Map will be available in a later build step.");
      await expect(page).toHaveURL(path);
      await page.getByRole("button", { name: "Preview Request" }).click();
      for (const control of await page.locator('main input:not([type="radio"]):not([type="checkbox"]), main select, main textarea, main button, main a').all()) expect((await control.boundingBox())!.height).toBeGreaterThanOrEqual(48);
      expect((await page.getByRole("checkbox", { name: ack }).locator("..").boundingBox())!.height).toBeGreaterThanOrEqual(48);
      for (const preview of [false, true]) {
        if (preview) { await enterExample(page); await page.getByRole("button", { name: "Preview Request" }).click(); }
        expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
        // The hero intentionally clips its decorative watermark. Check content
        // and other sections, not that decoration's hidden scroll dimensions.
        for (const element of await page.locator('main section:not([aria-labelledby="admin-request-title"]), main h1, main h2, main p, main label, main dd').all()) expect(await element.evaluate((node) => node.scrollWidth - node.clientWidth)).toBeLessThanOrEqual(1);
        const action = page.getByRole("button", { name: preview ? "Edit Request Details" : "Preview Request", exact: true });
        await action.evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
        const box = await action.boundingBox();
        if (width < 768) expect(box!.y + box!.height).toBeLessThanOrEqual((await mobile.boundingBox())!.y);
        else { await expect(mobile).toBeHidden(); expect((await page.locator("main").boundingBox())!.width).toBeLessThanOrEqual(600); }
        await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
        if (width < 768) expect((await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox())!.y + 48).toBeLessThanOrEqual((await mobile.boundingBox())!.y);
      }
    });
  }

  for (const factor of [1.3, 2]) {
    test(`supports ${Math.round(factor * 100)}% actual text enlargement at 320px`, async ({ page }) => {
      await page.setViewportSize({ width: 320, height: 844 });
      await page.goto(path);
      await page.getByRole("button", { name: "Preview Request" }).click();
      for (const preview of [false, true]) {
        if (preview) { await enterExample(page); await page.getByRole("button", { name: "Preview Request" }).click(); }
        await page.evaluate((scale) => {
          const nodes = Array.from(document.querySelectorAll<HTMLElement>("[data-admin-request-screen] *, body > footer *"))
            .filter((element) => !element.hasAttribute("data-scaled") && (["SELECT", "TEXTAREA", "INPUT"].includes(element.tagName) || Array.from(element.childNodes).some((node) => node.nodeType === Node.TEXT_NODE && node.textContent?.trim())));
          const sizes = nodes.map((element) => ({ element, size: parseFloat(getComputedStyle(element).fontSize), line: parseFloat(getComputedStyle(element).lineHeight) }));
          for (const { element, size, line } of sizes) {
            element.setAttribute("data-scaled", "true"); element.style.fontSize = `${size * scale}px`;
            if (Number.isFinite(line)) element.style.lineHeight = `${line * scale}px`;
          }
        }, factor);
        expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
        for (const element of await page.locator("main h1, main h2, main p, main label, main dd").all()) expect(await element.evaluate((node) => node.scrollWidth - node.clientWidth), (await element.textContent()) ?? "").toBeLessThanOrEqual(1);
        await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
        const nav = page.getByRole("navigation", { name: "Mobile primary" });
        for (const control of await nav.locator("a, button").all()) expect(await control.locator("span").last().evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
        const credits = await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox();
        expect(credits!.y + credits!.height).toBeLessThanOrEqual((await nav.boundingBox())!.y);
      }
    });
  }

  test("keeps long text literal in the result and preserves optional fields during editing", async ({ page }) => {
    await page.goto(path);
    await enterExample(page);
    const long = "<script>alert('example')</script> " + "heritage".repeat(60);
    await page.getByLabel(/Full Name/).fill(long);
    await page.getByLabel(/Background or Community/).fill("Example community connection");
    await page.getByRole("button", { name: "Preview Request" }).click();
    await expect(page.getByRole("region", { name: "Summary of Entered Request" })).toContainText(long);
    await expect(page.locator("main script")).toHaveCount(0);
    expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
    await page.getByRole("button", { name: "Edit Request Details" }).click();
    await expect(page.getByLabel(/Full Name/)).toHaveValue(long);
    await expect(page.getByLabel(/Background or Community/)).toHaveValue("Example community connection");
  });

  test("keeps fields scrollable in a short keyboard-sized viewport", async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 473 });
    await page.goto(path);
    // Font loading can change the long form's height after an otherwise valid
    // scroll position is calculated. Measure only after the layout settles.
    await page.evaluate(() => document.fonts.ready);
    const background = page.getByLabel(/Background or Community/);
    await background.fill("Example text");
    await background.evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
    // Focus can start a browser scroll before the explicit instant scroll.
    // Keep both overlap checks, but measure the final position rather than an
    // intermediate animation frame when the full suite is running under load.
    await expect.poll(async () => {
      const [box, header, nav] = await Promise.all([background.boundingBox(), page.locator("header").boundingBox(), page.getByRole("navigation", { name: "Mobile primary" }).boundingBox()]);
      return box!.y >= header!.y + header!.height && box!.y + box!.height <= nav!.y;
    }).toBe(true);
  });
});
