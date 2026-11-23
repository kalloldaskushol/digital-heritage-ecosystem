import path from 'node:path';
import fs from 'node:fs';
import assert from 'node:assert/strict';
import {createRequire} from 'node:module';
const reference = ['../digital-heritage-app-bilingual/package.json', '../digital-heritage-app/package.json'].find(fs.existsSync);
if (!reference) throw new Error('Install Playwright or provide the local Next.js reference.');
const require = createRequire(path.resolve(reference));
const {chromium, expect} = require('@playwright/test');
const browser = await chromium.launch();
const page = await browser.newPage({viewport: {width: 390, height: 844}});
const errors = [];
page.on('pageerror', error => errors.push(error.message));
try {
  await page.goto(`${process.argv[2] ?? 'http://127.0.0.1:5002'}/auth?review=flutter`);
  await page.locator('flutter-view').waitFor({timeout: 60000});
  const placeholder = page.locator('flt-semantics-placeholder');
  if (await placeholder.count()) await placeholder.evaluate(node => node.click());
  await page.getByRole('button', {name: 'English', exact: true}).click();
  // Flutter's web semantics includes the visible placeholder after the label.
  const emailField = page.getByRole('textbox', {name: /^Email Address\b/});
  await emailField.waitFor();
  assert.equal(new URL(page.url()).search, '?review=flutter');
  await emailField.click();
  await emailField.pressSequentially('draft@example.com');
  await emailField.press('Tab');
  fs.mkdirSync('build/account-review', {recursive: true});
  await page.screenshot({path: 'build/account-review/auth-390.png'});
  await page.getByRole('button', {name: 'Register', exact: true}).click();
  await page.getByRole('textbox', {name: /^Full Name\b/}).waitFor();
  // A recreated Flutter semantics input receives its editing value on focus.
  await emailField.click();
  await expect(emailField).toHaveValue('draft@example.com');
  await page.screenshot({path: 'build/account-review/register-390.png'});
  assert.deepEqual(errors, []);
  console.log('PASS: connected account startup, direct query, sign-in/registration and retained email; no real account created.');
} finally { await browser.close(); }
