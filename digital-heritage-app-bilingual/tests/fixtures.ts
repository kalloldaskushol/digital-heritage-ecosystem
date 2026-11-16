import { test as base, expect, type Page } from '@playwright/test';
export { expect };
export type { Page, Locator, Browser, BrowserContext, TestInfo } from '@playwright/test';

/** Existing English regression suites still exercise the genuine startup selector. */
export async function chooseEnglish(page: Page) {
  const selector = page.locator('[data-language-selector]');
  if (await selector.count()) {
    const english = selector.getByRole('button', { name: 'English', exact: true });
    await expect(english).toBeEnabled();
    await english.focus();
    await english.press('Enter');
    await selector.waitFor({ state: 'detached' });
  }
}

export const test = base.extend({
  page: async ({ page }, run) => {
    const goto = page.goto.bind(page);
    const reload = page.reload.bind(page);
    page.goto = async (...args) => { const response = await goto(...args); await chooseEnglish(page); return response; };
    page.reload = async (...args) => { const response = await reload(...args); await chooseEnglish(page); return response; };
    await run(page);
  },
});
