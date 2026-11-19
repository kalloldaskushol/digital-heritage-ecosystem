// Isolated local browser QA; never attaches to the user's browser session.
import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';
import {createRequire} from 'node:module';
const require = createRequire(path.resolve('../digital-heritage-app-bilingual/package.json'));
const {chromium} = require('@playwright/test');
const browser = await chromium.launch();
const page = await browser.newPage({viewport: {width: 390, height: 844}});
const errors = [];
const remoteImages = [];
page.on('pageerror', error => errors.push(error.message));
page.on('request', request => {
  if (request.resourceType() === 'image' && /^https?:/.test(request.url()) &&
      !request.url().startsWith('http://127.0.0.1:5001/')) remoteImages.push(request.url());
});
async function semantics() {
  await page.locator('flutter-view').waitFor({timeout: 60000});
  const placeholder = page.locator('flt-semantics-placeholder');
  if (await placeholder.count()) await placeholder.evaluate(node => node.click());
  await page.getByRole('button', {name: 'English', exact: true}).waitFor();
}
try {
  await page.goto('http://127.0.0.1:5001/add?mode=report&review=1');
  await semantics();
  assert.equal(new URL(page.url()).search, '?mode=report&review=1');
  await page.screenshot({path: 'build/parity/flutter-opening-390.png'});
  await page.getByRole('button', {name: 'English', exact: true}).click();
  await page.getByRole('button', {name: 'English', exact: true}).waitFor({state: 'detached'});
  await page.waitForLoadState('networkidle');
  assert.equal(new URL(page.url()).search, '?mode=report&review=1');
  await page.reload();
  await semantics();
  await page.getByRole('button', {name: 'বাংলা', exact: true}).click();
  await page.getByRole('button', {name: 'বাংলা', exact: true}).waitFor({state: 'detached'});
  await page.waitForFunction(() => document.title === 'ডিজিটাল হেরিটেজ ইকোসিস্টেম');
  assert.equal(new URL(page.url()).pathname, '/add');
  assert.equal(new URL(page.url()).search, '?mode=report&review=1');
  for (const spelling of ['jaintapur', 'jaintiapur']) {
    await page.goto(`http://127.0.0.1:5001/places/${spelling}-megalithic-tombs`);
    await semantics();
    await page.getByRole('button', {name: 'English', exact: true}).click();
    await page.waitForURL('**/places/prithimpasha-zamindar-bari');
  }
  assert.deepEqual(errors, []);
  assert.deepEqual(remoteImages, []);
  fs.writeFileSync('build/web-smoke.json', JSON.stringify({
    passed: true, coldSelection: true, reloadSelection: true,
    directLinkAndQuery: true, legacyRedirects: 2, errors, remoteImages,
  }, null, 2));
  console.log('Web smoke passed: opening/reload, direct query, Bangla title and both legacy redirects.');
} finally { await browser.close(); }
