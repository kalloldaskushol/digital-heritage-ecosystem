// Public browser routes only; no passwords, account creation or remote writes.
import path from 'node:path';
import fs from 'node:fs';
import assert from 'node:assert/strict';
import {createRequire} from 'node:module';
const reference = ['../digital-heritage-app-bilingual/package.json', '../digital-heritage-app/package.json'].find(fs.existsSync);
if (!reference) throw new Error('The local Playwright dependency is unavailable.');
const {chromium} = createRequire(path.resolve(reference))('@playwright/test');
const browser = await chromium.launch();
const errors = [], writes = [];
const base = process.argv[2] ?? 'http://127.0.0.1:5001';
const english = JSON.parse(fs.readFileSync('lib/l10n/app_en.arb', 'utf8'));
const bangla = JSON.parse(fs.readFileSync('lib/l10n/app_bn.arb', 'utf8'));
const translated = text => bangla[Object.keys(english).find(key => english[key] === text)];
fs.mkdirSync('build/review-browser', {recursive: true});
try {
  for (const language of ['en', 'bn']) {
    const page = await browser.newPage({viewport: {width: 390, height: 844}});
    page.on('pageerror', error => errors.push(error.message));
    page.on('request', request => {
      if (request.method() === 'POST' && /rpc\/(transition_submission|update_heritage_record|create_submission_draft|update_submission_draft|reserve_evidence_upload)|storage\/v1\/object/.test(request.url())) writes.push(request.url());
    });
    for (const route of ['/admin/review-queue?review=live', '/admin/review-queue/20000000-0000-4000-8000-000000000001?review=live',
      '/admin/heritage-records?source=account', '/admin/heritage-records/40000000-0000-4000-8000-000000000001?version=1',
      '/admin/heritage-records/40000000-0000-4000-8000-000000000001/edit']) {
      await page.goto(base + route);
      await page.locator('flutter-view').waitFor({timeout: 60000});
      const placeholder = page.locator('flt-semantics-placeholder');
      if (await placeholder.count()) await placeholder.evaluate(node => node.click());
      await page.getByRole('button', {name: language === 'bn' ? 'বাংলা' : 'English', exact: true}).click();
      await page.waitForTimeout(700);
      assert.equal(new URL(page.url()).pathname + new URL(page.url()).search, route);
      const button = page.getByRole('button', {name: language === 'bn' ? translated('Sign In') : 'Sign In', exact: true});
      await button.waitFor({state: 'attached', timeout: 30000});
      await button.click();
      await page.waitForURL(url => url.pathname === '/auth');
      assert.equal(new URL(page.url()).searchParams.get('next'), route);
      const capture = route.includes('heritage-records') ? `record-${route.endsWith('/edit') ? 'edit' : route.includes('0000-') ? 'detail' : 'directory'}` : route.includes('0000-') ? 'detail' : 'queue';
      await page.screenshot({path: `build/review-browser/${language}-${capture}-signin.png`});
    }
    await page.close();
  }
  assert.deepEqual(errors, []);
  assert.deepEqual(writes, []);
  console.log('PASS: signed-out Admin queue/detail and account record directory/revision/editor in both languages; preserved next/query routes, no automatic private writes or browser errors.');
} finally {
  await browser.close();
}
