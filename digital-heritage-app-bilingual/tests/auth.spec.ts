import { expect, test, type Page } from "./fixtures";

const message = "Authentication is not connected. No login or account creation occurred.";

async function enterExample(page: Page, register = false) {
  if (register) await page.getByLabel("Full Name", { exact: true }).fill("Example Contributor");
  await page.getByLabel("Email Address", { exact: true }).fill("example@example.com");
  await page.getByLabel("Password", { exact: true }).fill("example-only");
  if (register) await page.getByLabel("Confirm Password", { exact: true }).fill("example-only");
}

test.describe("Account Access preview without demo controls", () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
  });

  test("renders the supplied hierarchy without demo controls, invented identities or affiliation", async ({ page }) => {
    await page.goto("/auth");
    await expect(page).toHaveTitle("Account Access | Digital Heritage Ecosystem");
    await expect(page.locator("main").getByRole("heading")).toHaveText(["Account Access", "Authentication not connected", "Sign In"]);
    await expect(page.getByText("অ্যাকাউন্টে প্রবেশ", { exact: true })).toHaveAttribute("lang", "bn");
    await expect(page.getByText("These forms are a prototype preview. They do not sign you in or create an account. Use example details only.")).toBeVisible();
    await expect(page.getByRole("tab")).toHaveText(["Sign In", "Register"]);
    await expect(page.getByRole("tab", { name: "Sign In", exact: true })).toHaveAttribute("aria-selected", "true");
    await expect(page.locator("input")).toHaveCount(2);
    for (const input of await page.locator("input").all()) await expect(input).toHaveValue("");
    await expect(page.getByRole("tabpanel").getByRole("alert")).toHaveCount(0);
    await expect(page.getByRole("status", { name: "Authentication preview result" })).toBeEmpty();
    expect(await page.locator("body").innerText()).not.toMatch(/Prototype Mode Switcher|Interactive Demo|Show Errors|Result Notice|Sign In Form|Register Form|GATEWAY|GOV-BD|REF:|SAMPLE PASS|authorized researcher|Submission Preview Recorded|Ministry/);
    const logo = page.getByAltText("Digital Heritage Ecosystem emblem");
    await expect.poll(() => logo.evaluate((element: HTMLImageElement) => element.complete && element.naturalWidth > 0 && new URL(element.currentSrc).origin === location.origin)).toBe(true);
    expect(await page.locator('meta[name="viewport"]').getAttribute("content")).not.toMatch(/user-scalable=no|maximum-scale=1/);
  });

  test("supports roving keyboard tabs and resets sample fields when switching modes", async ({ page }) => {
    await page.goto("/auth");
    const signin = page.getByRole("tab", { name: "Sign In", exact: true });
    const register = page.getByRole("tab", { name: "Register", exact: true });
    await enterExample(page);
    await page.getByRole("button", { name: "Show password", exact: true }).click();
    await signin.focus();
    await signin.press("ArrowRight");
    await expect(register).toBeFocused();
    await expect(register).toHaveAttribute("aria-selected", "true");
    await expect(register).toHaveAttribute("tabindex", "0");
    await expect(signin).toHaveAttribute("tabindex", "-1");
    await expect(register).toHaveCSS("outline-style", "solid");
    await expect(page.getByRole("tabpanel")).toHaveAttribute("aria-labelledby", "auth-register-tab");
    await expect(page.getByLabel("Full Name")).toHaveValue("");
    await expect(page.getByLabel("Password", { exact: true })).toHaveAttribute("type", "password");
    await register.press("Home");
    await expect(signin).toBeFocused();
    await expect(page.getByLabel("Email Address")).toHaveValue("");
    await signin.press("End");
    await expect(register).toBeFocused();
    await register.press("ArrowLeft");
    await expect(signin).toBeFocused();
  });

  test("shows required and email errors through normal Sign In submission and focuses the first error", async ({ page }) => {
    await page.goto("/auth");
    await page.getByRole("button", { name: "Sign In", exact: true }).click();
    await expect(page.getByRole("tabpanel").getByRole("alert")).toHaveText("Check the highlighted fields. No login or account creation occurred.");
    await expect(page.getByText("Please enter an email address.")).toBeVisible();
    await expect(page.getByText("Please enter a password.")).toBeVisible();
    const email = page.getByLabel("Email Address");
    await expect(email).toBeFocused();
    await expect(email).toHaveAttribute("aria-invalid", "true");
    await expect(email).toHaveAttribute("aria-describedby", "auth-signin-email-error");
    await email.fill("not-an-email");
    await page.getByLabel("Password", { exact: true }).fill("example-only");
    await page.getByRole("button", { name: "Sign In", exact: true }).click();
    await expect(page.getByText("Please enter a valid email address.")).toBeVisible();
    await expect(page.getByRole("status", { name: "Authentication preview result" })).toBeEmpty();
  });

  test("validates Register fields and password confirmation without inventing a password policy", async ({ page }) => {
    await page.goto("/auth");
    await page.getByRole("tab", { name: "Register" }).click();
    await page.getByRole("button", { name: "Create Account" }).click();
    await expect(page.getByText("Please enter your full name.")).toBeVisible();
    await expect(page.getByText("Please confirm your password.")).toBeVisible();
    await expect(page.getByLabel("Full Name")).toBeFocused();
    await enterExample(page, true);
    await page.getByLabel("Confirm Password", { exact: true }).fill("different-example");
    await page.getByRole("button", { name: "Create Account" }).click();
    await expect(page.getByText("Passwords do not match.")).toBeVisible();
    await expect(page.getByLabel("Confirm Password", { exact: true })).toBeFocused();
    await expect(page.getByLabel("Confirm Password", { exact: true })).toHaveAttribute("aria-invalid", "true");
    expect(await page.locator("body").innerText()).not.toMatch(/at least|uppercase|special character|different-example/);
    await page.getByLabel("Password", { exact: true }).fill("x");
    await page.getByLabel("Confirm Password", { exact: true }).fill("x");
    await page.getByRole("button", { name: "Create Account" }).click();
    await expect(page.getByRole("status", { name: "Authentication preview result" })).toContainText(message);
    await expect(page.getByRole("tabpanel").getByRole("alert")).toHaveCount(0);
  });

  test("shows and hides each password using labelled non-submitting controls", async ({ page }) => {
    await page.goto("/auth");
    for (const register of [false, true]) {
      if (register) await page.getByRole("tab", { name: "Register" }).click();
      for (const label of register ? ["Password", "Confirm Password"] : ["Password"]) {
        const input = page.getByLabel(label, { exact: true });
        const suffix = label === "Password" ? "password" : "confirm password";
        await input.fill("example-only");
        const show = page.getByRole("button", { name: `Show ${suffix}`, exact: true });
        await expect(show).toHaveAttribute("type", "button");
        await show.click();
        await expect(input).toHaveAttribute("type", "text");
        await expect(input).toHaveValue("example-only");
        const hide = page.getByRole("button", { name: `Hide ${suffix}`, exact: true });
        await expect(hide).toHaveAttribute("aria-pressed", "true");
        await hide.click();
        await expect(input).toHaveAttribute("type", "password");
      }
      await expect(page.getByRole("status", { name: "Authentication preview result" })).toBeEmpty();
    }
  });

  for (const register of [false, true]) {
    test(`valid ${register ? "Register" : "Sign In"} input only shows the neutral notice and clears fields`, async ({ page }) => {
      const posts: string[] = [];
      const leaks: string[] = [];
      page.on("request", (request) => {
        if (request.method() !== "GET") posts.push(request.url());
        if (`${request.url()} ${request.postData() || ""}`.includes("example-only")) leaks.push(request.url());
      });
      await page.goto("/auth");
      if (register) await page.getByRole("tab", { name: "Register" }).click();
      await enterExample(page, register);
      await page.getByLabel(register ? "Confirm Password" : "Password", { exact: true }).press("Enter");
      const result = page.getByRole("status", { name: "Authentication preview result" });
      await expect(result).toContainText(message);
      await expect(result).toContainText("Example fields have been cleared.");
      for (const input of await page.locator("input").all()) {
        await expect(input).toHaveValue("");
        expect(await input.getAttribute("name")).toBeNull();
      }
      expect(await page.evaluate(() => ({ local: localStorage.length, session: sessionStorage.length }))).toEqual({ local: 0, session: 0 });
      expect(posts).toEqual([]);
      expect(leaks).toEqual([]);
      await expect(page).toHaveURL(/\/auth$/);
      await page.getByRole("link", { name: "Back to User Profile" }).last().click();
      await expect(page.getByRole("heading", { name: "Account not connected" })).toBeVisible();
    });
  }

  test("clears sample inputs and notices after reload, mode change and leaving the screen", async ({ page }) => {
    await page.goto("/auth");
    await enterExample(page);
    await page.reload();
    await expect(page.getByLabel("Email Address")).toHaveValue("");
    await expect(page.getByLabel("Password", { exact: true })).toHaveValue("");
    await enterExample(page);
    await page.getByRole("button", { name: "Sign In", exact: true }).click();
    await expect(page.getByRole("status", { name: "Authentication preview result" })).toContainText(message);
    await page.getByRole("tab", { name: "Register" }).click();
    await expect(page.getByRole("status", { name: "Authentication preview result" })).toBeEmpty();
    await enterExample(page, true);
    await page.getByRole("link", { name: "Back to User Profile" }).last().click();
    await page.getByRole("link", { name: "Sign In / Register" }).click();
    await expect(page.getByRole("tab", { name: "Sign In", exact: true })).toHaveAttribute("aria-selected", "true");
    await expect(page.getByLabel("Password", { exact: true })).toHaveValue("");
  });

  test("shows bilingual JavaScript guidance before this page can be opened", async ({ browser, baseURL }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto(baseURL + "/auth");
  await expect(page.locator('[data-language-selector]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'English', exact: true })).toBeDisabled();
  await expect(page.getByText('Enable JavaScript to select a language.', { exact: false })).toBeVisible();
  await expect(page.locator('form, input, textarea, select')).toHaveCount(0);
  await context.close();
});

  test("leaves existing draft and bookmark storage untouched even when auth input is submitted", async ({ page }) => {
    const draftKey = "digital-heritage-contribution-draft-v1";
    const savedKey = "digital-heritage-saved-heritage-v1";
    await page.goto("/auth");
    await page.evaluate(({ draftKey, savedKey }) => {
      localStorage.setItem(draftKey, "{existing corrupt draft");
      localStorage.setItem(savedKey, JSON.stringify({ version: 1, ids: ["prithimpasha-zamindar-bari"] }));
    }, { draftKey, savedKey });
    const before = await page.evaluate(() => JSON.stringify(localStorage));
    await enterExample(page);
    await page.getByRole("button", { name: "Sign In", exact: true }).click();
    expect(await page.evaluate(() => JSON.stringify(localStorage))).toBe(before);
    expect(await page.evaluate(() => sessionStorage.length)).toBe(0);
  });

  test("remains usable when storage is blocked without claiming an account exists", async ({ page }) => {
    const errors: string[] = [];
    page.on("pageerror", (error) => errors.push(error.message));
    await page.addInitScript(() => {
      Storage.prototype.getItem = function () { throw new DOMException("Storage blocked", "SecurityError"); };
      Storage.prototype.setItem = function () { throw new DOMException("Storage blocked", "SecurityError"); };
    });
    await page.goto("/auth");
    await page.getByRole("tab", { name: "Register" }).click();
    await enterExample(page, true);
    await page.getByRole("button", { name: "Create Account" }).click();
    await expect(page.getByRole("status", { name: "Authentication preview result" })).toContainText(message);
    expect(errors).toEqual([]);
  });

  for (const width of [320, 390, 540, 820, 1280]) {
    test(`fits both forms at ${width}px without clipping or sticky-navigation overlap`, async ({ page }) => {
      await page.setViewportSize({ width, height: width === 540 ? 870 : width === 820 ? 1180 : width >= 768 ? 900 : 844 });
      await page.goto("/auth");
      await page.evaluate(() => document.fonts.ready);
      const headerBox = await page.locator("header").boundingBox();
      const heroBox = await page.getByRole("region", { name: "Account Access" }).boundingBox();
      expect(heroBox!.y).toBeGreaterThanOrEqual(headerBox!.y + headerBox!.height + 10);
      const mobile = page.getByRole("navigation", { name: "Mobile primary" });
      const nav = width < 768 ? mobile : page.getByRole("navigation", { name: "Primary", exact: true });
      await expect(nav.locator("a, button")).toHaveText(["Explore", "Places", "Map", "Add", "Registry"]);
      await expect(nav.locator('[aria-current="page"]')).toHaveCount(0);
      await nav.getByRole("button", { name: "Map", exact: true }).click();
      await expect(page.getByRole("status", { name: "Pilot feedback" })).toHaveText("Map will be available in a later build step.");
      for (const register of [false, true]) {
        if (register) await page.getByRole("tab", { name: "Register" }).click();
        await page.getByRole("button", { name: register ? "Create Account" : "Sign In", exact: true }).click();
        expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
        const panel = page.getByRole("tabpanel");
        expect(await panel.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
        for (const control of await panel.locator("input, button, a").all()) expect((await control.boundingBox())!.height).toBeGreaterThanOrEqual(48);
        const back = panel.getByRole("link", { name: "Back to User Profile", exact: true });
        await back.evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
        if (width < 768) {
          const [backBox, navBox] = await Promise.all([back.boundingBox(), mobile.boundingBox()]);
          expect(backBox!.y + backBox!.height).toBeLessThanOrEqual(navBox!.y);
        } else await expect(mobile).toBeHidden();
        await enterExample(page, register);
        await page.getByRole("button", { name: register ? "Create Account" : "Sign In", exact: true }).click();
        await expect(page.getByRole("status", { name: "Authentication preview result" })).toContainText(message);
      }
      await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
      const creditsBox = await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox();
      if (width < 768) expect(creditsBox!.y + creditsBox!.height).toBeLessThanOrEqual((await mobile.boundingBox())!.y);
      if (width >= 768) expect((await page.locator("main").boundingBox())!.width).toBeLessThanOrEqual(520);
    });
  }

  for (const factor of [1.3, 2]) {
    test(`keeps ${Math.round(factor * 100)}% enlarged text and validation readable at 320px`, async ({ page }) => {
      await page.setViewportSize({ width: 320, height: 844 });
      await page.goto("/auth");
      for (const register of [false, true]) {
        if (register) await page.getByRole("tab", { name: "Register" }).click();
        await page.getByRole("button", { name: register ? "Create Account" : "Sign In", exact: true }).click();
        await page.evaluate((scale) => {
          const nodes = Array.from(document.querySelectorAll<HTMLElement>("[data-auth-screen] *, body > footer *"))
            .filter((element) => !element.hasAttribute("data-scaled") && (element.tagName === "INPUT" || Array.from(element.childNodes).some((node) => node.nodeType === Node.TEXT_NODE && node.textContent?.trim())));
          const sizes = nodes.map((element) => ({ element, size: parseFloat(getComputedStyle(element).fontSize), line: parseFloat(getComputedStyle(element).lineHeight) }));
          for (const { element, size, line } of sizes) {
            element.setAttribute("data-scaled", "true");
            element.style.fontSize = `${size * scale}px`;
            if (Number.isFinite(line)) element.style.lineHeight = `${line * scale}px`;
          }
        }, factor);
        expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
        for (const text of await page.locator("main p, main h1, main h2, main label").all()) expect(await text.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
        const nav = page.getByRole("navigation", { name: "Mobile primary" });
        for (const control of await nav.locator("a, button").all()) {
          const label = control.locator("span").last();
          expect(await label.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
        }
        await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
        const [credits, navBox] = await Promise.all([page.getByRole("link", { name: "Image credits & media rights" }).boundingBox(), nav.boundingBox()]);
        expect(credits!.y + credits!.height).toBeLessThanOrEqual(navBox!.y);
      }
    });
  }

  test("keeps Register controls scrollable in a short keyboard-sized viewport", async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 473 });
    await page.goto("/auth");
    await page.getByRole("tab", { name: "Register" }).click();
    const confirmation = page.getByLabel("Confirm Password", { exact: true });
    await confirmation.fill("example-only");
    await confirmation.evaluate((element) => element.scrollIntoView({ block: "center", behavior: "instant" }));
    const [field, header, nav] = await Promise.all([confirmation.boundingBox(), page.locator("header").boundingBox(), page.getByRole("navigation", { name: "Mobile primary" }).boundingBox()]);
    expect(field!.y).toBeGreaterThanOrEqual(header!.y + header!.height);
    expect(field!.y + field!.height).toBeLessThanOrEqual(nav!.y);
    await page.getByRole("button", { name: "Create Account" }).click();
    await expect(page.getByLabel("Full Name")).toBeFocused();
    expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
  });
});
