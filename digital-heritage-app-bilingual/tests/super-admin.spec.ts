import { expect, test, type Page } from "./fixtures";
import { accessRequestExamples, administratorExamples, accessErrors, administratorChanges, administratorFields, administratorHref, changeDistrict, createAdministratorPreview, createRequestPreview, emptyRequestFields, filterAccessExamples, permissionChoices, requestErrors, requestHref, scopeLabel } from "../src/lib/super-admin-preview";

const requestRoute = requestHref("applicant-c");
const administratorRoute = administratorHref("administrator-a");
const dialog = (page: Page) => page.getByRole("dialog");
const button = (page: Page, name: string) => page.getByRole("button", { name, exact: true });
async function approve(page: Page, factor?: number) { await page.getByRole("radio", { name: "Approve access", exact: true }).check(); if (factor) await enlarge(page, factor); await page.getByLabel("District", { exact: true }).selectOption("Moulvibazar"); await page.getByLabel("Upazila", { exact: true }).selectOption("Kulaura"); }
async function unclip(page: Page) {
  expect(await page.evaluate(() => document.documentElement.scrollWidth - innerWidth)).toBeLessThanOrEqual(1);
  const clipped = await page.locator("[data-super-admin-screen] h1, [data-super-admin-screen] h2, [data-super-admin-screen] h3, [data-super-admin-screen] p, [data-super-admin-screen] dd, [data-super-admin-screen] dt, [data-super-admin-screen] label, [data-super-admin-screen] a, [data-super-admin-screen] button").evaluateAll((nodes) => nodes.filter((node) => !node.classList.contains("sr-only") && node.getClientRects().length && node.scrollWidth - node.clientWidth > 1).map((node) => node.textContent));
  expect(clipped).toEqual([]);
}
async function enlarge(page: Page, factor: number) { await page.evaluate((factor) => {
  const nodes = [...document.querySelectorAll<HTMLElement>("[data-super-admin-screen] *")].filter((node) => !node.dataset.qaTextScaled && (["INPUT", "TEXTAREA", "SELECT"].includes(node.tagName) || [...node.childNodes].some((child) => child.nodeType === Node.TEXT_NODE && child.textContent?.trim())));
  const values = nodes.map((node) => ({ node, font: parseFloat(getComputedStyle(node).fontSize), line: parseFloat(getComputedStyle(node).lineHeight) }));
  for (const { node, font, line } of values) { node.dataset.qaTextScaled = "true"; node.style.fontSize = `${font * factor}px`; if (Number.isFinite(line)) node.style.lineHeight = `${line * factor}px`; }
}, factor); }
test.beforeEach(async ({ page }) => { await page.setViewportSize({ width: 390, height: 844 }); });

test("models remain labelled examples with pilot scopes and consistent directory/detail identities", () => {
  expect(accessRequestExamples).toHaveLength(3); expect(administratorExamples).toHaveLength(3);
  for (const entry of accessRequestExamples) { expect(entry.purpose).toBe("ILLUSTRATIVE_ACCESS_REQUEST_ONLY"); expect(scopeLabel(entry.scope)).toContain("Sylhet Division"); expect(entry).not.toHaveProperty("email"); expect(entry).not.toHaveProperty("submittedAt"); }
  for (const entry of administratorExamples) { expect(entry.purpose).toBe("ILLUSTRATIVE_ADMINISTRATOR_ONLY"); expect(entry.permissions).toEqual(permissionChoices.slice(0, 2)); }
  expect(administratorExamples[2].access).toBe("Suspended");
  expect(filterAccessExamples(accessRequestExamples, { search: " researcher ", district: "Moulvibazar" })).toEqual([accessRequestExamples[2]]);
  expect(filterAccessExamples(administratorExamples, { search: "Suspended", district: "Sylhet" })).toHaveLength(0);
  expect(requestHref("../x?secret=1")).toBe("/super-admin/requests/..%2Fx%3Fsecret%3D1");
});
test("validation requires explicit decisions and compatible pilot geography but no invented notes or permission minimum", () => {
  const fields = emptyRequestFields(); expect(fields.decision).toBe(""); expect(fields.permissions).toEqual([]); expect(requestErrors(fields)).toEqual({ decision: "Choose a proposed decision." }); expect(() => createRequestPreview(accessRequestExamples[0], fields)).toThrow();
  fields.decision = "approve"; expect(requestErrors(fields).district).toBeTruthy(); fields.district = "Moulvibazar"; fields.upazila = "Sylhet Sadar"; expect(requestErrors(fields).upazila).toBeTruthy(); fields.upazila = "Kulaura"; expect(requestErrors(fields)).toEqual({});
  const snapshot = createRequestPreview(accessRequestExamples[0], fields); fields.permissions.push("Review media"); fields.upazila = "other";
  if (snapshot.kind !== "request") throw Error("Wrong preview"); expect(snapshot.permissions).toEqual([]); expect(snapshot.scope?.upazila).toBe("Kulaura"); expect(snapshot.purpose).toBe("LOCAL_ACCESS_PREVIEW_ONLY");
  fields.decision = "reject"; expect(requestErrors(fields)).toEqual({}); const rejection = createRequestPreview(accessRequestExamples[0], fields); expect(rejection).not.toHaveProperty("scope"); expect(rejection).not.toHaveProperty("permissions");
  expect(changeDistrict({ ...emptyRequestFields(), district: "Sylhet", upazila: "Jaintiapur" }, "Moulvibazar").upazila).toBe("");
});
test("diffs compare actual scope, unordered permissions and access without mutating example baselines", () => {
  const entry = administratorExamples[0]; const source = JSON.stringify(entry); const fields = administratorFields(entry);
  fields.notes = "Note only"; fields.permissions.reverse(); expect(administratorChanges(entry, fields)).toEqual([]); expect(() => createAdministratorPreview(entry, fields)).toThrow("No changes");
  fields.permissions = ["Review media"]; fields.access = "Suspended";
  const snapshot = createAdministratorPreview(entry, fields); fields.permissions.push("Manage tags"); fields.notes = "other";
  if (snapshot.kind !== "administrator") throw Error("Wrong preview"); expect(snapshot.changes.map((change) => change.field)).toEqual(["permissions", "access"]); expect(snapshot.added).toEqual(["Review media"]); expect(snapshot.removed).toEqual(permissionChoices.slice(0, 2)); expect(snapshot.notes).toBe("Note only"); expect(JSON.stringify(entry)).toBe(source);
  expect(accessErrors({ ...fields, district: "Moulvibazar", upazila: "Jaintiapur" }).upazila).toBeTruthy();
});
test("Profile opens the dashboard as a preview without granting access, and navigation has real destinations", async ({ page }) => {
  await page.goto("/profile"); const entry = page.getByRole("link", { name: "Super Admin Workspace Preview", exact: true }); await expect(entry).toHaveAttribute("aria-describedby", "profile-super-admin-preview-note"); await entry.focus(); await entry.press("Enter"); await expect(page).toHaveURL("/super-admin");
  await expect(page.locator("main h1, main h2")).toHaveText(["Super Admin Dashboard", "Access Overview", "Workspace Tools", "Access Principles"]);
  await expect(page.getByLabel("Count unavailable")).toHaveCount(4); await expect(page.getByText("Not connected", { exact: true })).toHaveCount(4);
  await expect(page.locator("main [lang=bn]")).toHaveText("সুপার অ্যাডমিন ড্যাশবোর্ড");
  expect(await page.locator("main").innerText()).not.toMatch(/SYL-REQ-SIM|four-eyes|vetting|Ministry|Pilot custodian|REC-SYL|Deployment/i);
  await page.getByRole("link", { name: "Open Requests", exact: true }).click(); await expect(page).toHaveURL("/super-admin/requests");
  await expect(page.getByRole("navigation").locator('[aria-current="page"]')).toHaveText("Admin Access Requests");
  await button(page, "Open Super Admin menu").click(); const menu = page.getByRole("navigation", { name: "Super Admin menu", exact: true }); await expect(menu.getByRole("link")).toHaveCount(3); await menu.getByRole("link", { name: "Administrators", exact: true }).press("Escape"); await expect(button(page, "Open Super Admin menu")).toBeFocused();
  await expect(page.getByRole("navigation", { name: "Mobile primary" })).toHaveCount(0);
});
for (const administrator of [false, true]) test(`${administrator ? "administrator" : "request"} directory combines search and district filters, resets and recovers empty results`, async ({ page }) => {
  const noun = administrator ? "administrators" : "requests"; await page.goto(administrator ? "/super-admin/administrators" : "/super-admin/requests");
  await expect(page.locator("[data-access-example]")).toHaveCount(3); await button(page, "Moulvibazar").click(); await expect(page.locator("[data-access-example]")).toHaveCount(1);
  const search = page.getByRole("searchbox", { name: `Search example ${noun}` }); await search.fill("no such example"); await expect(page.getByRole("heading", { name: `No matching example ${noun}.` })).toBeVisible(); await expect(page.getByRole("status", { name: "Example directory results" })).toHaveText(`0 illustrative ${noun}`);
  await button(page, "Clear Filters").first().click(); await expect(search).toBeFocused(); await expect(search).toHaveValue(""); await expect(page.locator("[data-access-example]")).toHaveCount(3); await button(page, "Sylhet").click(); await expect(page.locator("[data-access-example]")).toHaveCount(2); await page.reload(); await expect(page.locator("[data-access-example]")).toHaveCount(3);
});
for (const entry of accessRequestExamples) test(`${entry.id} opens its own information with no preselected approval, scope or permissions`, async ({ page }) => {
  await page.goto("/super-admin/requests"); await page.getByRole("link", { name: `Open Request Preview: ${entry.name}`, exact: true }).click(); await expect(page).toHaveURL(requestHref(entry.id));
  await expect(page.getByRole("heading", { name: entry.name, exact: true })).toBeVisible(); await expect(page.getByText(entry.motivation, { exact: true })).toBeVisible(); await expect(page.getByRole("region", { name: "Requested Geographic Scope" })).toContainText(scopeLabel(entry.scope));
  await expect(page.locator("input:checked")).toHaveCount(0); await expect(page.getByLabel("District", { exact: true })).toHaveCount(0); await expect(dialog(page)).toHaveCount(0);
  await page.getByRole("radio", { name: "Approve access", exact: true }).check(); await expect(page.getByLabel("District", { exact: true })).toHaveValue(""); await expect(page.getByLabel("Upazila", { exact: true })).toBeDisabled(); await expect(page.getByRole("checkbox")).toHaveCount(6); await expect(page.locator('input[type="checkbox"]:checked')).toHaveCount(0);
});
test("request validation focuses the decision then district and upazila; changing districts never assigns a location", async ({ page }) => {
  await page.goto(requestRoute); await button(page, "Preview Decision").click(); await expect(page.getByRole("radio", { name: "Approve access", exact: true })).toBeFocused(); await expect(page.getByRole("radiogroup", { name: "Proposed Decision" })).toHaveAttribute("aria-invalid", "true");
  await page.getByRole("radio", { name: "Approve access", exact: true }).check(); await button(page, "Preview Decision").click(); await expect(page.getByLabel("District", { exact: true })).toBeFocused(); await expect(page.getByLabel("District", { exact: true })).toHaveAttribute("aria-describedby", "district-error");
  await page.getByLabel("District", { exact: true }).selectOption("Sylhet"); await button(page, "Preview Decision").click(); await expect(page.getByLabel("Upazila", { exact: true })).toBeFocused(); await page.getByLabel("Upazila", { exact: true }).selectOption("Jaintiapur"); await page.getByLabel("District", { exact: true }).selectOption("Moulvibazar"); await expect(page.getByLabel("Upazila", { exact: true })).toHaveValue(""); await expect(page.getByLabel("Upazila", { exact: true }).locator("option")).toHaveText(["Choose an upazila", "Kulaura"]);
});
for (const decision of ["approve", "reject"] as const) test(`${decision} previews actual values; confirm stays local and editing/cancel retain or reset appropriately`, async ({ page }) => {
  await page.goto(requestRoute); if (decision === "approve") { await approve(page); await page.getByRole("checkbox", { name: "Review media", exact: true }).check(); } else await page.getByRole("radio", { name: "Reject request", exact: true }).check();
  const notes = "  আমার মন্তব্য <img src=x onerror=alert(1)>  "; await page.getByLabel("Review Notes (optional)").fill(notes); await button(page, "Preview Decision").click(); await expect(dialog(page)).toHaveAccessibleName("Decision Preview Summary"); await expect(dialog(page)).toContainText(notes.trim()); await expect(dialog(page).locator("img")).toHaveCount(0); await expect(dialog(page)).toContainText(decision === "approve" ? "Approve access" : "Reject request");
  if (decision === "approve") { await expect(dialog(page)).toContainText("Review media"); await expect(dialog(page)).toContainText("Kulaura"); } else { await expect(dialog(page)).not.toContainText("Proposed scope"); await expect(dialog(page)).not.toContainText("Proposed permissions"); }
  await dialog(page).getByRole("button", { name: "Confirm Local Preview", exact: true }).click(); await expect(dialog(page)).toHaveAccessibleName("Local preview completed."); await expect(dialog(page).getByRole("status")).toHaveText("No request was processed and no administrator access was granted or removed.");
  await dialog(page).getByRole("button", { name: "Edit Preview", exact: true }).click(); await expect(dialog(page)).toHaveCount(0); await expect(page.getByLabel("Review Notes (optional)")).toHaveValue(notes); await expect(page.getByRole("radio", { name: decision === "approve" ? "Approve access" : "Reject request", exact: true })).toBeChecked();
  await button(page, "Cancel Preview").click(); await expect(page.locator("input:checked")).toHaveCount(0); await expect(page.getByLabel("Review Notes (optional)")).toHaveValue(""); await expect(page.getByLabel("District", { exact: true })).toHaveCount(0);
});
test("approval accepts no selected permissions and rejection omits any hidden approval settings", async ({ page }) => {
  await page.goto(requestRoute); await approve(page); await button(page, "Preview Decision").click(); await expect(dialog(page)).toContainText("None selected"); await dialog(page).press("Escape"); await page.getByRole("checkbox", { name: "Manage tags", exact: true }).check(); await page.getByRole("radio", { name: "Reject request", exact: true }).check(); await button(page, "Preview Decision").click(); await expect(dialog(page)).not.toContainText("Manage tags"); await expect(dialog(page)).not.toContainText("Kulaura");
});
for (const entry of administratorExamples) test(`${entry.id} opens its own access baseline, role and immutable example name`, async ({ page }) => {
  await page.goto("/super-admin/administrators"); await page.getByRole("link", { name: `Open Administrator Preview: ${entry.name}`, exact: true }).click(); await expect(page).toHaveURL(administratorHref(entry.id));
  const baseline = page.getByRole("region", { name: "Example Access Baseline", exact: true }); await expect(baseline).toContainText(entry.name); await expect(baseline).toContainText("Role: Administrator"); await expect(baseline).toContainText(scopeLabel(entry.scope));
  await expect(page.getByLabel("District", { exact: true })).toHaveValue(entry.scope.district); await expect(page.getByLabel("Upazila", { exact: true })).toHaveValue(entry.scope.upazila); await expect(page.getByRole("radio", { name: entry.access, exact: true })).toBeChecked(); await expect(page.locator('input[type="checkbox"]:checked')).toHaveCount(2); await expect(page.getByRole("textbox", { name: /Name/ })).toHaveCount(0);
});
test("unchanged administrator input and notes alone do not invent changes", async ({ page }) => {
  await page.goto(administratorRoute); await button(page, "Preview Changes").click(); await expect(page.getByRole("status")).toHaveText("No changes to preview."); await expect(dialog(page)).toHaveCount(0); await page.getByLabel("Change Notes (optional)").fill("just a note"); await button(page, "Preview Changes").click(); await expect(dialog(page)).toHaveCount(0); await expect(page.getByRole("status")).toHaveText("No changes to preview.");
});
for (const field of ["scope", "permissions", "access"] as const) test(`administrator comparison includes only changed ${field}`, async ({ page }) => {
  await page.goto(administratorRoute);
  if (field === "scope") { await page.getByLabel("District", { exact: true }).selectOption("Moulvibazar"); await page.getByLabel("Upazila", { exact: true }).selectOption("Kulaura"); }
  if (field === "permissions") { await page.getByRole("checkbox", { name: "Review contributions", exact: true }).uncheck(); await page.getByRole("checkbox", { name: "Review media", exact: true }).check(); }
  if (field === "access") await page.getByRole("radio", { name: "Suspended", exact: true }).check();
  await button(page, "Preview Changes").click(); await expect(dialog(page).locator("article")).toHaveCount(1); await expect(dialog(page).getByRole("article")).toHaveAccessibleName(field === "scope" ? "Geographic scope" : field === "permissions" ? "Permissions" : "Access status");
  if (field === "permissions") { await expect(dialog(page)).toContainText("Added: Review media"); await expect(dialog(page)).toContainText("Removed: Review contributions"); }
  await dialog(page).getByRole("button", { name: "Confirm Local Preview", exact: true }).click(); await expect(dialog(page).getByRole("status")).toHaveText("No administrator scope, permissions or access status was changed."); await dialog(page).getByRole("button", { name: "Edit Preview", exact: true }).click(); await button(page, "Cancel Changes").click(); await expect(page.getByLabel("District", { exact: true })).toHaveValue("Sylhet"); await expect(page.getByLabel("Upazila", { exact: true })).toHaveValue("Sylhet Sadar"); await expect(page.locator('input[type="checkbox"]:checked')).toHaveCount(2); await expect(page.getByRole("radio", { name: "Active", exact: true })).toBeChecked();
});
test("summary focus is trapped; Escape, close and backdrop restore the opener and scrolling", async ({ page }) => {
  await page.goto(requestRoute); await approve(page); const opener = button(page, "Preview Decision"); await opener.click(); await expect(dialog(page).getByRole("heading", { name: "Decision Preview Summary", exact: true })).toBeFocused(); await page.keyboard.press("Shift+Tab"); await expect(dialog(page).getByRole("button", { name: "Confirm Local Preview", exact: true })).toBeFocused(); await page.keyboard.press("Tab"); await expect(dialog(page).getByRole("button", { name: "Close access preview", exact: true })).toBeFocused(); await page.keyboard.press("Escape"); await expect(opener).toBeFocused(); expect(await page.evaluate(() => document.body.style.overflow)).not.toBe("hidden");
  await opener.click(); await dialog(page).getByRole("button", { name: "Close access preview", exact: true }).click(); await expect(opener).toBeFocused(); await opener.click(); await page.mouse.click(1, 1); await expect(dialog(page)).toHaveCount(0); await expect(opener).toBeFocused();
});
test("proposals do not access private storage, send mutations, grant roles or create audit events", async ({ page }) => {
  await page.addInitScript(() => { const log: string[] = []; Object.assign(window, { storageCalls: log }); for (const method of ["getItem", "setItem", "removeItem", "clear"] as const) { const original = Storage.prototype[method]; Object.defineProperty(Storage.prototype, method, { value: function (...args: string[]) { log.push(method); return Reflect.apply(original, this, args); } }); } });
  const writes: string[] = []; page.on("request", (request) => { if (!["GET", "HEAD"].includes(request.method())) writes.push(`${request.method()} ${request.url()}`); });
  await page.goto(requestRoute); await approve(page); await button(page, "Preview Decision").click(); await dialog(page).getByRole("button", { name: "Confirm Local Preview", exact: true }).click(); await dialog(page).getByRole("button", { name: "Close Preview", exact: true }).click(); await page.getByRole("link", { name: "Back to Requests", exact: true }).click(); await expect(page.locator("[data-access-example]")).toHaveCount(3);
  await page.goto(administratorRoute); await page.getByRole("radio", { name: "Suspended", exact: true }).check(); await button(page, "Preview Changes").click(); await dialog(page).getByRole("button", { name: "Confirm Local Preview", exact: true }).click(); expect(writes).toEqual([]); expect(await page.evaluate(() => (window as unknown as { storageCalls: string[] }).storageCalls)).toEqual([]);
  await page.reload(); await expect(page.getByRole("radio", { name: "Active", exact: true })).toBeChecked(); await expect(dialog(page)).toHaveCount(0);
});
test("blocked storage, reload and client navigation leave no saved request or edit state", async ({ page }) => {
  await page.addInitScript(() => { for (const name of ["localStorage", "sessionStorage"]) Object.defineProperty(window, name, { configurable: true, get() { throw new DOMException("Blocked", "SecurityError"); } }); });
  await page.goto(requestRoute); await approve(page); await page.getByLabel("Review Notes (optional)").fill("private note"); await page.reload(); await expect(page.locator("input:checked")).toHaveCount(0); await expect(page.getByLabel("Review Notes (optional)")).toHaveValue("");
  await page.goto(administratorRoute); await page.getByRole("radio", { name: "Suspended", exact: true }).check(); await page.getByRole("link", { name: "Back to Administrators", exact: true }).click(); await page.getByRole("link", { name: "Open Administrator Preview: Example Administrator B", exact: true }).click(); await expect(page.getByLabel("Upazila", { exact: true })).toHaveValue("Jaintiapur"); await expect(page.getByRole("radio", { name: "Active", exact: true })).toBeChecked();
});
test("unknown examples have safe native return links and no editable proposal", async ({ page }) => {
  for (const administrator of [false, true]) { await page.goto(`/super-admin/${administrator ? "administrators" : "requests"}/unknown`); await expect(page.getByRole("heading", { name: administrator ? "Example administrator not found" : "Example request not found", exact: true })).toBeVisible(); await expect(page.locator("main input, main select, main textarea")).toHaveCount(0); await page.getByRole("link", { name: administrator ? "Back to Administrators" : "Back to Requests", exact: true }).click(); await expect(page.locator("[data-access-example]")).toHaveCount(3); }
});
test("shows bilingual JavaScript guidance before this page can be opened", async ({ browser, baseURL }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto(baseURL + "/super-admin");
  await expect(page.locator('[data-language-selector]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'English', exact: true })).toBeDisabled();
  await expect(page.getByText('Enable JavaScript to select a language.', { exact: false })).toBeVisible();
  await expect(page.locator('form, input, textarea, select')).toHaveCount(0);
  await context.close();
});
for (const width of [320, 390, 540, 820, 1280]) test(`${width}px all five mobile-derived screens and sheets fit with readable controls`, async ({ page }) => {
  await page.setViewportSize({ width, height: 900 });
  for (const route of ["/super-admin", "/super-admin/requests", "/super-admin/administrators", requestRoute, administratorRoute]) { await page.goto(route); await unclip(page); await page.locator("main > p").last().scrollIntoViewIfNeeded(); await expect(page.locator("main > p").last()).toBeVisible(); }
  await approveAfterNavigation(page); await unclip(page); await button(page, "Preview Decision").click(); await unclip(page); await dialog(page).getByRole("button", { name: "Confirm Local Preview", exact: true }).click(); await unclip(page); await dialog(page).press("Escape");
  await page.goto(administratorRoute); await page.getByRole("radio", { name: "Suspended", exact: true }).check(); await button(page, "Preview Changes").click(); await unclip(page); await dialog(page).getByRole("button", { name: "Confirm Local Preview", exact: true }).click(); await unclip(page);
  const small = await page.locator("main a, main button, main label:has(input), header a, header button, dialog button").evaluateAll((nodes) => nodes.filter((node) => node.getClientRects().length && node.getBoundingClientRect().height < 47).map((node) => node.textContent)); expect(small).toEqual([]);
});
async function approveAfterNavigation(page: Page) { await page.goto(requestRoute); await approve(page); }
for (const width of [320, 1280]) for (const factor of [1.3, 2]) test(`${width}px with ${factor * 100}% text keeps names, filters, scope, actions and summaries unclipped`, async ({ page }) => {
  await page.setViewportSize({ width, height: 900 }); for (const route of ["/super-admin", "/super-admin/requests", "/super-admin/administrators"]) { await page.goto(route); await enlarge(page, factor); await unclip(page); await button(page, "Open Super Admin menu").click(); await enlarge(page, factor); await unclip(page); await page.keyboard.press("Escape"); }
  await page.goto(requestRoute); await enlarge(page, factor); await approve(page, factor); await enlarge(page, factor); await page.getByRole("checkbox", { name: "Review media", exact: true }).check(); await page.getByLabel("Review Notes (optional)").fill("Enlarged-text form input"); await unclip(page); await button(page, "Preview Decision").click(); await enlarge(page, factor); await unclip(page); await dialog(page).getByRole("button", { name: "Confirm Local Preview", exact: true }).click(); await enlarge(page, factor); await unclip(page); await dialog(page).press("Escape");
  await page.goto(administratorRoute); await enlarge(page, factor); await page.getByRole("radio", { name: "Suspended", exact: true }).check(); await page.getByRole("checkbox", { name: "Manage tags", exact: true }).check(); await unclip(page); await button(page, "Preview Changes").click(); await enlarge(page, factor); await unclip(page);
});
test("short keyboard viewport, skip link and long sheet notes keep controls reachable", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 473 }); await page.goto(requestRoute); await page.keyboard.press("Tab"); await expect(page.getByRole("link", { name: "Skip to Super Admin content", exact: true })).toBeFocused(); await page.keyboard.press("Enter"); await expect(page.locator("#super-main")).toBeFocused();
  await approve(page); const notes = page.getByLabel("Review Notes (optional)"); await notes.fill("Long optional note ".repeat(200)); await notes.focus(); await page.evaluate(() => { const input = document.querySelector<HTMLTextAreaElement>("#access-notes")!; input.scrollIntoView({ block: "center", behavior: "instant" }); });
  const inputRect = await notes.boundingBox(); const headerRect = await page.locator("header").boundingBox(); expect(inputRect!.y).toBeGreaterThanOrEqual(headerRect!.y + headerRect!.height); await button(page, "Preview Decision").click(); await dialog(page).getByRole("button", { name: "Confirm Local Preview", exact: true }).click(); await expect(dialog(page)).toHaveAccessibleName("Local preview completed."); await dialog(page).getByRole("button", { name: "Close Preview", exact: true }).click(); await expect(button(page, "Preview Decision")).toBeFocused();
});
