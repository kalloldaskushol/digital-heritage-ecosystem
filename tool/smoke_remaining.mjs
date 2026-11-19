// Synthetic isolated browser state only; never connects to the user's browser.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createHash} from 'node:crypto';
import {createRequire} from 'node:module';
const require=createRequire(path.resolve('../digital-heritage-app-bilingual/package.json'));
const {chromium,expect}=require('@playwright/test');
const browser=await chromium.launch();
const page=await browser.newPage({viewport:{width:390,height:844}});
page.setDefaultTimeout(30000);
const errors=[],sent=[],remoteImages=[];
page.on('pageerror',e=>errors.push(e.message));
page.on('console',m=>{if(m.type()==='error')errors.push(m.text());});
page.on('request',r=>{
  if(!['GET','HEAD'].includes(r.method()))sent.push(r.url());
  if(r.resourceType()==='image'&&/^https?:/.test(r.url())&&!r.url().startsWith('http://127.0.0.1:5001/'))remoteImages.push(r.url());
});
async function choose(code='English') {
  await page.locator('flutter-view').waitFor({timeout:60000});
  const placeholder=page.locator('flt-semantics-placeholder');
  if(await placeholder.count())await placeholder.evaluate(n=>n.click());
  await page.getByRole('button',{name:code,exact:true}).click();
  await page.getByRole('button',{name:code,exact:true}).waitFor({state:'detached'});
  await page.waitForLoadState('networkidle');
}
async function open(route) {await page.goto('http://127.0.0.1:5001'+route);await choose();}
async function button(name) {await page.getByRole('button',{name,exact:true}).first().click();}
async function text(value) {
  const name=new RegExp('^'+value.replace(/[.*+?^${}()|[\]\\]/g,'\\$&')+'(?: |$)');
  await page.getByRole('radio',{name}).or(page.getByRole('checkbox',{name})).first().click();
}
async function type(locator,value) {
  await locator.click();
  await page.evaluate(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r))));
  await page.keyboard.press('ControlOrMeta+A');await page.keyboard.press('Backspace');
  await page.keyboard.insertText(value);await expect(locator).toHaveValue(value);
}
const result={passed:false,errors,sent,remoteImages,
  bundleSha256:createHash('sha256').update(fs.readFileSync('build/web/main.dart.js')).digest('hex')};
try {
  const inspect=process.argv.find(v=>v.startsWith('--inspect='));
  if(inspect) {await open(inspect.slice('--inspect='.length));console.log(await page.locator('body').ariaSnapshot());}
  else {
    await open('/admin/verification?review=remaining');
    await type(page.getByRole('textbox'),'পৃথিমপাশা');
    await button('Open Verification Preview: Prithimpasha Zamindar Bari');
    await button('Preview Review Outcome');
    await page.getByText('Choose a proposed review outcome for this preview.',{exact:true}).last().waitFor();
    await text('Recommend verification');
    await type(page.getByRole('textbox'),'  Browser literal বাংলা  ');
    await button('Preview Review Outcome');
    await page.getByText('Browser literal বাংলা',{exact:true}).last().waitFor();
    await button('Confirm Local Preview');
    await page.goBack();
    await page.getByRole('textbox').click();
    await expect(page.getByRole('textbox')).toHaveValue('পৃথিমপাশা');
    assert.equal(new URL(page.url()).search,'?review=remaining');
    await open('/admin/status/prithimpasha-zamindar-bari/publication');
    await text('Restricted');await button('Preview Visibility Change');await button('Confirm Local Preview');
    await open('/admin/tags/historic-estates');
    await button('Preview Tag Changes');
    await page.getByText('No changes to preview.',{exact:true}).last().waitFor();
    await type(page.getByRole('textbox',{name:'Proposed Tag Name',exact:true}),'Historic Estates browser');
    await button('Preview Tag Changes');await button('Confirm Local Preview');
    await button('Edit Preview');
    await page.getByRole('textbox',{name:'Proposed Tag Name',exact:true}).click();
    await expect(page.getByRole('textbox',{name:'Proposed Tag Name',exact:true})).toHaveValue('Historic Estates browser');
    await open('/super-admin/requests/applicant-a?review=remaining');
    await button('Preview Decision');
    await page.getByText('Choose a proposed decision.',{exact:true}).last().waitFor();
    await text('Reject request');await button('Preview Decision');
    await page.getByText('Decision Preview Summary',{exact:true}).waitFor();
    await page.keyboard.press('Escape');
    await button('Preview Decision');await button('Confirm Local Preview');
    await page.getByText('No request was processed and no administrator access was granted or removed.',{exact:true}).last().waitFor();
    await button('Close Preview');
    await open('/super-admin/administrators/administrator-a');
    await button('Preview Changes');
    await page.getByText('No changes to preview.',{exact:true}).last().waitFor();
    await text('Manage tags');await text('Suspended');
    await type(page.getByRole('textbox'),'Browser literal access বাংলা');
    await button('Preview Changes');await button('Confirm Local Preview');
    await page.getByText('No administrator scope, permissions or access status was changed.',{exact:true}).last().waitFor();
    await open('/admin/activity-audit/record-edit');
    assert.equal(await page.getByRole('textbox').count(),0);
    await button('Open Record Edit Preview');
    await page.waitForURL('**/admin/heritage-records/prithimpasha-zamindar-bari/edit');
    await open('/super-admin/requests/applicant-a?review=reload');
    await page.reload();await choose('বাংলা');
    assert.equal(new URL(page.url()).search,'?review=reload');
    await page.getByText('উদাহরণ আবেদনকারী A',{exact:true}).first().waitFor();
    assert.deepEqual(errors,[]);assert.deepEqual(sent,[]);assert.deepEqual(remoteImages,[]);
    result.passed=true;
  }
} finally {
  if(!process.argv.some(v=>v.startsWith('--inspect=')))fs.writeFileSync('build/remaining-web-smoke.json',JSON.stringify(result,null,2));
  await browser.close();
}
console.log(JSON.stringify(result,null,2));
