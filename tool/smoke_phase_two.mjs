// Fresh private browser, unconfigured local web build. Never signs in or writes
// to a hosted backend. UI/data/auth tests cover configured flows separately.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
const require=createRequire(path.resolve('../digital-heritage-app-bilingual/package.json'));
const {chromium,expect}=require('@playwright/test');
const origin=process.env.PHASE2_REVIEW_ORIGIN??'http://127.0.0.1:5016';
if(!/^http:\/\/127\.0\.0\.1:\d+$/.test(origin))throw Error('Loopback review only');
const browser=await chromium.launch();
try {
  const page=await browser.newPage({viewport:{width:390,height:844}});
  page.setDefaultTimeout(45000);
  const errors=[];
  page.on('pageerror',error=>errors.push(error.message));
  let release;
  const ready=new Promise(resolve=>release=resolve);
  await page.route('**/flutter_bootstrap.js',async route=>{await ready;await route.continue();});
  await page.goto(origin+'/add?mode=report&review=phase2',{waitUntil:'domcontentloaded'});
  await expect(page.locator('#app-loading')).toBeVisible();
  await expect.poll(()=>page.locator('#app-loading img').evaluate(img=>img.naturalWidth)).toBeGreaterThan(0);
  fs.mkdirSync('build/phase2-review',{recursive:true});
  await page.screenshot({path:'build/phase2-review/web-splash.png'});
  release();
  async function language() {
    await page.locator('flutter-view').waitFor({timeout:90000});
    const placeholder=page.locator('flt-semantics-placeholder');
    if(await placeholder.count())await placeholder.evaluate(element=>element.click());
    await page.getByRole('button',{name:'English',exact:true}).click();
    await page.getByRole('button',{name:'English',exact:true}).waitFor({state:'detached'});
  }
  await language();
  await expect(page.locator('#app-loading')).toHaveCount(0);
  assert.equal(new URL(page.url()).pathname,'/add');
  assert.equal(new URL(page.url()).search,'?mode=report&review=phase2');
  await page.reload({waitUntil:'domcontentloaded'});
  await language();
  assert.equal(new URL(page.url()).search,'?mode=report&review=phase2');
  await page.goto(origin+'/request-admin');await language();
  assert.equal(new URL(page.url()).pathname,'/profile');
  assert.equal(await page.getByRole('button',{name:'Request to Become Admin',exact:true}).count(),0);
  await page.goto(origin+'/image-credits');await language();
  assert.equal(new URL(page.url()).pathname,'/');
  assert.equal(await page.getByRole('button',{name:'Image credits & media rights',exact:true}).count(),0);
  await page.goto(origin+'/places/irabati-panthashala');await language();
  await page.getByRole('button',{name:'Photo attribution',exact:true}).first().click();
  await expect(page.getByText('Photo attribution',{exact:true}).last()).toBeVisible();
  await expect(page.getByRole('button',{name:'Source',exact:true})).toBeVisible();
  await expect(page.getByRole('button',{name:'License',exact:true})).toBeVisible();
  assert.deepEqual(errors,[]);
  console.log('Phase 2 browser checks passed: startup logo, first-frame removal, reload/language/deep link preservation, retired URLs, and in-photo attribution. No authenticated writes.');
} finally {await browser.close();}
