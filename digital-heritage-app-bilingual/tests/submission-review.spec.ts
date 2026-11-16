import { expect, test, type Page } from "./fixtures";
import { decisionFeedbackError, findReviewSample, reviewChecklist, reviewDecisions, sampleReviewHref } from "../src/lib/submission-review-preview";

const route = "/admin/review-queue/example-place";
const queue = "/admin/review-queue?preview=samples";
const resultTitle = "Submission Review: Decision Result";
const notice = "Decision preview only. Nothing was sent to a server or published.";
const controls = (page: Page) => page.getByRole("region", { name: "Decision Actions" });
const notes = (page: Page) => page.getByRole("textbox", { name: "Review Notes", exact: true });
async function confirm(page: Page, action = "Approve Contribution") {
  await controls(page).getByRole("button", { name: action, exact: true }).click();
  await expect(page.getByRole("dialog", { name: `Confirm preview: ${action}`, exact: true })).toBeVisible();
  await page.getByRole("button", { name: "Confirm Decision Preview", exact: true }).click();
  await expect(page.getByRole("heading", { name: resultTitle, exact: true })).toBeVisible();
}

test.beforeEach(async ({ page }) => { await page.setViewportSize({ width: 390, height: 844 }); });

test("review preview rules require reasons only for changes/rejection, never assert verification", () => {
  expect(findReviewSample("example-place")?.purpose).toBe("ILLUSTRATIVE_WORKFLOW_ONLY");
  expect(findReviewSample("unknown")).toBeUndefined();
  expect(sampleReviewHref("example-place")).toBe(route);
  expect(sampleReviewHref("../a?x=1")).toBe("/admin/review-queue/..%2Fa%3Fx%3D1");
  expect(decisionFeedbackError("approve", "")).toBe("");
  expect(decisionFeedbackError("changes", " \n\t ")).toBe("Enter a reason for requesting changes.");
  expect(decisionFeedbackError("reject", " \n\t ")).toBe("Enter a reason for rejecting the contribution.");
  expect(decisionFeedbackError("changes", "Please clarify the description.")).toBe("");
  expect(decisionFeedbackError("reject", "The example has no evidence.")).toBe("");
  expect(Object.values(reviewDecisions).map((item) => item.status)).toEqual(["Approved", "Changes Requested", "Rejected"]);
  expect(reviewChecklist).toHaveLength(4);
});

for (const [key, title, pillar, status] of [
  ["example-place", "Example place contribution", "Places", "Submitted"],
  ["example-food", "Example food contribution", "Food", "Under Review"],
  ["example-culture", "Example cultural contribution", "Culture", "Changes Requested"],
]) {
  test(`opens ${key} from the sample queue with the right details`, async ({ page }) => {
    await page.goto(queue);
    const entry = page.getByRole("link", { name: `Review Contribution: ${title}`, exact: true });
    await expect(entry).toHaveAttribute("href", sampleReviewHref(key));
    await entry.focus();
    await entry.press("Enter");
    await expect(page).toHaveURL(sampleReviewHref(key));
    await expect(page).toHaveTitle("Submission Review | Digital Heritage Ecosystem");
    await expect(page.locator("main h1, main h2")).toHaveText(["Submission Review", title, "Submitted Details", "Supporting Evidence", "Review Checklist", "Reviewer Feedback", "Decision Actions"]);
    await expect(page.locator('main [lang="bn"]')).toHaveText("অবদান পর্যালোচনা");
    const summary = page.getByRole("region", { name: title, exact: true });
    await expect(summary.locator("dt")).toHaveText(["Pillar", "Location", "Status", "Scope"]);
    await expect(summary.locator("dd")).toHaveText([pillar, "Sylhet Pilot", `${status} — Preview`, "No scope assigned"]);
    await expect(page.getByText("Sample contribution — preview only.", { exact: true })).toBeVisible();
    await expect(page.getByText("No live submission, assigned permissions or administrative decisions are connected.")).toBeVisible();
    await expect(page.getByRole("region", { name: "Submitted Details" }).getByText("Not provided", { exact: true })).toBeVisible();
    await expect(page.getByRole("checkbox")).toHaveCount(4);
    for (const box of await page.getByRole("checkbox").all()) await expect(box).not.toBeChecked();
    await expect(page.getByRole("button", { name: /^(publish|delete|assign|bulk)(\s|$)/i })).toHaveCount(0);
    expect(await page.locator("body").innerText()).not.toMatch(/Gazette|SESSION|REC#|REV-ID|SEC-ADM|RAW-DNG|Checksum|LAW-ARCH|Pre-Scan|Custodial Role|Government|Directorate|coordinates verified|Megalith Site 03/i);
    await expect(page.locator("main img, main audio, main video, main time, form")).toHaveCount(0);
    await page.getByRole("link", { name: "Back to Review Queue", exact: true }).click();
    await expect(page).toHaveURL(queue);
  });
}

test("evidence dialogs contain only truthful placeholders, trap focus and restore it", async ({ page }) => {
  await page.goto(route);
  for (const [action, title] of [["View Evidence Details", "Photo evidence placeholder"], ["Inspect Audio Metadata", "Audio evidence placeholder"]]) {
    const button = page.getByRole("button", { name: action, exact: true });
    await button.focus();
    await button.press("Enter");
    const dialog = page.getByRole("dialog", { name: title, exact: true });
    await expect(dialog).toBeVisible();
    await expect(dialog).toHaveAttribute("aria-modal", "true");
    await expect(dialog.getByText("No real attachment exists. This dialog demonstrates evidence inspection only.")).toBeVisible();
    await expect(dialog.locator("img, audio, video, iframe")).toHaveCount(0);
    const close = dialog.getByRole("button", { name: "Close preview dialog" });
    await expect(close).toBeFocused();
    await close.press("Shift+Tab");
    await expect(dialog.getByRole("button", { name: "Close Evidence Preview" })).toBeFocused();
    await page.keyboard.press("Tab");
    await expect(close).toBeFocused();
    await page.keyboard.press("Escape");
    await expect(dialog).toHaveCount(0);
    await expect(button).toBeFocused();
    expect(await page.locator("body").evaluate((element) => element.style.overflow)).not.toBe("hidden");
  }
  await page.getByRole("button", { name: "View Evidence Details" }).click();
  await page.mouse.click(2, 2);
  await expect(page.getByRole("dialog")).toHaveCount(0);
});

for (const [action, error] of [["Request Changes", "Enter a reason for requesting changes."], ["Reject Contribution", "Enter a reason for rejecting the contribution."]]) {
  test(`${action} validates whitespace, associates the error and focuses notes`, async ({ page }) => {
    await page.goto(route);
    await notes(page).fill(" \n\t ");
    await controls(page).getByRole("button", { name: action, exact: true }).click();
    await expect(page.locator("main").getByRole("alert")).toHaveText(error);
    await expect(notes(page)).toHaveAttribute("aria-invalid", "true");
    await expect(notes(page)).toHaveAttribute("aria-describedby", "feedback-guidance feedback-error");
    await expect(notes(page)).toBeFocused();
    await expect(page.getByRole("dialog")).toHaveCount(0);
    await notes(page).fill("Please clarify the evidence.");
    await expect(page.locator("main").getByRole("alert")).toHaveCount(0);
    await expect(notes(page)).toHaveAttribute("aria-invalid", "false");
    await controls(page).getByRole("button", { name: action, exact: true }).click();
    await expect(page.getByRole("dialog", { name: `Confirm preview: ${action}` })).toBeVisible();
    await page.getByRole("button", { name: "Cancel", exact: true }).click();
    await expect(notes(page)).toHaveValue("Please clarify the evidence.");
    await expect(controls(page).getByRole("button", { name: action, exact: true })).toBeFocused();
  });
}

test("approval requires confirmation; cancelling and Escape preserve selections and input", async ({ page }) => {
  await page.goto(route);
  await page.getByRole("checkbox").first().check();
  await notes(page).fill("Local example notes.");
  const action = controls(page).getByRole("button", { name: "Approve Contribution", exact: true });
  await action.click();
  const dialog = page.getByRole("dialog", { name: "Confirm preview: Approve Contribution" });
  await expect(dialog).toBeVisible();
  await expect(dialog.getByText("Local example notes.", { exact: true })).toBeVisible();
  await expect(page.getByRole("heading", { name: resultTitle, exact: true })).toHaveCount(0);
  await expect(dialog.getByRole("button", { name: "Close preview dialog" })).toBeFocused();
  await page.keyboard.press("Shift+Tab");
  await expect(dialog.getByRole("button", { name: "Confirm Decision Preview" })).toBeFocused();
  await page.keyboard.press("Tab");
  await expect(dialog.getByRole("button", { name: "Close preview dialog" })).toBeFocused();
  await page.keyboard.press("Escape");
  await expect(dialog).toHaveCount(0);
  await expect(action).toBeFocused();
  await expect(page.getByRole("checkbox").first()).toBeChecked();
  await expect(notes(page)).toHaveValue("Local example notes.");
  await action.click();
  await page.getByRole("button", { name: "Cancel", exact: true }).click();
  await expect(action).toBeFocused();
});

for (const [action, status] of [["Approve Contribution", "Approved"], ["Request Changes", "Changes Requested"], ["Reject Contribution", "Rejected"]]) {
  test(`${action} produces an honest result from actual input without changing the queue`, async ({ page }) => {
    await page.goto(route);
    const entered = "  Clarify the local example.\nবাংলা পর্যবেক্ষণ <img src=x onerror=alert(1)>  ";
    await notes(page).fill(entered);
    await page.getByRole("checkbox").nth(0).check();
    await page.getByRole("checkbox").nth(2).check();
    await confirm(page, action);
    await expect(page.getByRole("dialog")).toHaveCount(0);
    await expect(page.getByRole("heading", { name: resultTitle, exact: true })).toBeFocused();
    await expect(page.getByRole("heading", { name: notice, exact: true })).toBeVisible();
    const summary = page.getByRole("region", { name: "Decision Summary" });
    await expect(summary.getByText(`${status} — Preview`, { exact: true })).toHaveCount(2);
    await expect(summary.getByText(entered.trim(), { exact: true })).toBeVisible();
    await expect(page.locator("main img")).toHaveCount(0);
    await expect(page.getByText("2 of 4 checks selected in this preview", { exact: true })).toBeVisible();
    const resultChecks = page.getByRole("region", { name: "Review Checklist" }).locator("li");
    await expect(resultChecks.nth(0)).toContainText("Selected:");
    await expect(resultChecks.nth(1)).toContainText("Not selected:");
    await expect(resultChecks.nth(2)).toContainText("Selected:");
    await expect(page.getByText("No queue status, citizen submission, heritage record or permission was changed.")).toBeVisible();
    await expect(page.getByRole("button", { name: /^(publish|delete|approve|reject|request)(\s|$)/i })).toHaveCount(0);
    await page.getByRole("link", { name: "Return to Review Queue", exact: true }).click();
    await expect(page).toHaveURL(queue);
    await expect(page.getByRole("article", { name: "Example place contribution", exact: true }).getByText("Submitted", { exact: true })).toBeVisible();
    await page.getByRole("link", { name: "Review Contribution: Example place contribution", exact: true }).click();
    await expect(notes(page)).toHaveValue("");
    for (const box of await page.getByRole("checkbox").all()) await expect(box).not.toBeChecked();
  });
}

test("approval with no notes/checks shows truthful defaults and permits editing the same preview", async ({ page }) => {
  await page.goto(route);
  await confirm(page);
  await expect(page.getByText("No reviewer feedback entered.", { exact: true })).toBeVisible();
  await expect(page.getByText("0 of 4 checks selected in this preview", { exact: true })).toBeVisible();
  await page.getByRole("button", { name: "Edit decision preview", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Submission Review", exact: true })).toBeFocused();
  await expect(notes(page)).toHaveValue("");
  await notes(page).fill("Changed local notes.");
  await page.getByRole("checkbox").last().check();
  await confirm(page, "Request Changes");
  await expect(page.getByText("Changed local notes.", { exact: true })).toBeVisible();
  await expect(page.getByText("1 of 4 checks selected in this preview", { exact: true })).toBeVisible();
  await page.getByRole("button", { name: "Edit decision preview", exact: true }).click();
  await expect(notes(page)).toHaveValue("Changed local notes.");
  await expect(page.getByRole("checkbox").last()).toBeChecked();
  await confirm(page);
  await page.reload();
  await expect(page.getByRole("heading", { name: "Submission Review", exact: true })).toBeVisible();
  await expect(notes(page)).toHaveValue("");
  for (const box of await page.getByRole("checkbox").all()) await expect(box).not.toBeChecked();
});

test("all review interactions avoid writes/permissions/storage and work with blocked storage", async ({ page }) => {
  await page.addInitScript(() => {
    localStorage.setItem("digital-heritage-contribution-draft-v1", '{"private":"PRIVATE DRAFT NOT FOR REVIEW"}');
    localStorage.setItem("digital-heritage-saved-heritage-v1", '{"ids":["prithimpasha-zamindar-bari"]}');
    sessionStorage.setItem("permission-sentinel", "no-access");
  });
  const writes: string[] = [], errors: string[] = [];
  page.on("request", (request) => { if (request.method() !== "GET") writes.push(request.url()); });
  page.on("pageerror", (error) => errors.push(error.message));
  await page.goto(route);
  const before = await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }));
  await notes(page).fill("PRIVATE REVIEW FEEDBACK");
  await confirm(page, "Reject Contribution");
  expect(await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }))).toEqual(before);
  expect(await page.locator("body").innerText()).not.toContain("PRIVATE DRAFT NOT FOR REVIEW");
  await expect(page).toHaveURL(route);
  await page.getByRole("link", { name: "Return to Review Queue", exact: true }).click();
  expect(await page.evaluate(() => ({ local: { ...localStorage }, session: { ...sessionStorage } }))).toEqual(before);
  expect(writes).toEqual([]);
  await page.addInitScript(() => {
    Storage.prototype.getItem = function () { throw new DOMException("Blocked", "SecurityError"); };
    Storage.prototype.setItem = function () { throw new DOMException("Blocked", "SecurityError"); };
  });
  await page.goto(route);
  await notes(page).fill("Private feedback stays in memory.");
  await confirm(page, "Request Changes");
  expect(errors).toEqual([]);
  expect(writes).toEqual([]);
});

test("unknown sample URLs give a branded safe fallback and real return link", async ({ page }) => {
  await page.goto("/admin/review-queue/not-a-real-submission");
  await expect(page.getByRole("heading", { name: "Sample contribution not available", exact: true })).toBeVisible();
  await expect(page.getByRole("textbox")).toHaveCount(0);
  await expect(page.getByRole("button", { name: /Approve Contribution|Reject Contribution/ })).toHaveCount(0);
  await page.getByRole("link", { name: "Back to Review Queue", exact: true }).click();
  await expect(page).toHaveURL(queue);
});

test("review queue remains active and menu Escape preserves the local review preview", async ({ page }) => {
  await page.goto(route);
  const toggle = page.getByRole("button", { name: "Open workspace menu" });
  await toggle.focus();
  await toggle.press("Enter");
  const menu = page.getByRole("navigation", { name: "Mobile workspace" });
  await expect(menu.getByRole("link", { name: "Review Queue", exact: true })).toHaveAttribute("aria-current", "page");
  await menu.getByRole("link", { name: "Activity & Audit", exact: true }).focus();
  await page.keyboard.press("Escape");
  await expect(toggle).toBeFocused();
  await toggle.press("Enter");
  await menu.getByRole("link", { name: "Review Queue", exact: true }).focus();
  await page.keyboard.press("Escape");
  await expect(toggle).toBeFocused();
  await expect(page).toHaveURL(route);
  await confirm(page);
  await page.getByRole("link", { name: "Back to Admin Dashboard", exact: true }).click();
  await expect(page).toHaveURL("/admin");
});

for (const width of [320, 390, 540, 820, 1024, 1280, 1600]) {
  test(`review, confirmation and result fit ${width}px without clipping`, async ({ page }) => {
    const height = width === 540 ? 870 : width === 820 ? 1180 : width >= 1024 ? 900 : 844;
    await page.setViewportSize({ width, height });
    await page.goto(route);
    await page.evaluate(() => document.fonts.ready);
    const details = (await page.getByRole("region", { name: "Submitted Details" }).boundingBox())!;
    const evidence = (await page.getByRole("region", { name: "Supporting Evidence" }).boundingBox())!;
    const checks = (await page.getByRole("region", { name: "Review Checklist" }).boundingBox())!;
    if (width >= 1024) { expect(Math.abs(details.y - checks.y)).toBeLessThanOrEqual(1); expect(checks.x).toBeGreaterThan(details.x + details.width); }
    else expect(checks.y).toBeGreaterThan(evidence.y + evidence.height);
    for (const control of await page.locator("main button, main a, main textarea, main label:has(input)").all()) {
      if (!(await control.isVisible())) continue;
      expect((await control.boundingBox())!.height).toBeGreaterThanOrEqual(48);
      expect(await control.evaluate((node) => node.scrollWidth - node.clientWidth)).toBeLessThanOrEqual(1);
    }
    await controls(page).getByRole("button", { name: "Approve Contribution", exact: true }).click();
    const dialog = page.getByRole("dialog");
    const box = (await dialog.boundingBox())!;
    expect(box.x).toBeGreaterThanOrEqual(0);
    expect(box.x + box.width).toBeLessThanOrEqual(width);
    expect(box.y).toBeGreaterThanOrEqual(0);
    expect(box.y + box.height).toBeLessThanOrEqual(height);
    await page.getByRole("button", { name: "Confirm Decision Preview", exact: true }).click();
    await expect(page.getByRole("heading", { name: resultTitle, exact: true })).toBeVisible();
    expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
    for (const node of await page.locator("main h1, main h2, main h3, main p, main dd, main li, main a").all()) expect(await node.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
    await page.evaluate(() => window.scrollTo({ top: document.body.scrollHeight, behavior: "instant" }));
    const credits = (await page.getByRole("link", { name: "Image credits & media rights" }).boundingBox())!;
    expect(credits.y + credits.height).toBeLessThanOrEqual(height);
  });
}

for (const width of [320, 1280]) for (const scale of [1.3, 2]) {
  test(`${width}px with ${scale * 100}% text keeps review/dialog/result usable`, async ({ page }) => {
    await page.setViewportSize({ width, height: 900 });
    await page.goto(route);
    await page.evaluate(() => document.fonts.ready);
    const enlarge = async () => page.evaluate((factor) => {
      const nodes = Array.from(document.querySelectorAll<HTMLElement>("[data-submission-review-screen] *, body > footer *")).filter((element) => element.tagName === "TEXTAREA" || Array.from(element.childNodes).some((node) => node.nodeType === Node.TEXT_NODE && node.textContent?.trim()));
      const sizes = nodes.filter((element) => !element.dataset.textEnlarged).map((element) => ({ element, size: parseFloat(getComputedStyle(element).fontSize), line: parseFloat(getComputedStyle(element).lineHeight) }));
      for (const { element, size, line } of sizes) { element.dataset.textEnlarged = "true"; element.style.fontSize = `${size * factor}px`; if (Number.isFinite(line)) element.style.lineHeight = `${line * factor}px`; }
    }, scale);
    await enlarge();
    await notes(page).fill("বাংলা পর্যবেক্ষণ — local preview notes.");
    await controls(page).getByRole("button", { name: "Request Changes", exact: true }).click();
    await enlarge();
    for (const node of await page.locator("dialog h2, dialog p, dialog button").all()) expect(await node.evaluate((element) => element.scrollWidth - element.clientWidth)).toBeLessThanOrEqual(1);
    await page.getByRole("button", { name: "Confirm Decision Preview", exact: true }).click();
    await enlarge();
    expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
    for (const node of await page.locator("main h1, main h2, main h3, main p, main dd, main li, main a, main button").all()) expect(await node.evaluate((element) => element.scrollWidth - element.clientWidth), await node.textContent() ?? "").toBeLessThanOrEqual(1);
    await page.getByRole("button", { name: "Edit decision preview", exact: true }).click();
    await expect(notes(page)).toHaveValue("বাংলা পর্যবেক্ষণ — local preview notes.");
  });
}

test("validation and textarea remain reachable in a keyboard-sized viewport", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 450 });
  await page.goto(route);
  await page.evaluate(() => document.fonts.ready);
  await controls(page).getByRole("button", { name: "Reject Contribution", exact: true }).click();
  await expect(notes(page)).toBeFocused();
  await expect.poll(async () => (await notes(page).boundingBox())!.y).toBeGreaterThanOrEqual((await page.locator("header").boundingBox())!.height);
  await notes(page).fill("Clarification is needed.");
  await confirm(page, "Request Changes");
  await expect(page.getByRole("heading", { name: notice, exact: true })).toBeVisible();
});

test("shows bilingual JavaScript guidance before this page can be opened", async ({ browser, baseURL }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto(baseURL + "/admin/review-queue/example-place");
  await expect(page.locator('[data-language-selector]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'English', exact: true })).toBeDisabled();
  await expect(page.getByText('Enable JavaScript to select a language.', { exact: false })).toBeVisible();
  await expect(page.locator('form, input, textarea, select')).toHaveCount(0);
  await context.close();
});
