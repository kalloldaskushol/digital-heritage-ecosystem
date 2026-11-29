// Compatibility entry point: standalone Admin media screens are retired.
// Test local redirects only, in a fresh browser context; never submit data.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
const require = createRequire(path.resolve('../digital-heritage-app-bilingual/package.json'));
const {chromium} = require('@playwright/test');
const browser = await chromium.launch();
const page = await browser.newPage({viewport: {width: 390, height: 844}});
const errors = [], writes = [];
page.on('pageerror', error => errors.push(error.message));
page.on('request', request => {
  if (!['GET', 'HEAD', 'OPTIONS'].includes(request.method())) writes.push(request.url());
});
const result = {passed: false, errors, writes, retiredRoutes: []};
try {
  for (const route of ['/admin/media-library', '/admin/media-library/gopalMishtyGhor',
    '/admin/media-library/unknown']) {
    await page.goto('http://127.0.0.1:5001' + route);
    await page.locator('flutter-view').waitFor({timeout: 60000});
    const placeholder = page.locator('flt-semantics-placeholder');
    if (await placeholder.count()) await placeholder.evaluate(node => node.click());
    await page.getByRole('button', {name: 'English', exact: true}).click();
    await page.waitForURL(url => url.pathname === '/admin');
    assert.equal(await page.getByRole('button', {name: 'Media Library', exact: true}).count(), 0);
    result.retiredRoutes.push(route);
  }
  assert.deepEqual(errors, []);
  assert.deepEqual(writes, []);
  result.passed = true;
} finally {
  fs.writeFileSync('build/part4c-web-smoke.json', JSON.stringify(result, null, 2));
  await browser.close();
}
console.log(JSON.stringify(result, null, 2));
