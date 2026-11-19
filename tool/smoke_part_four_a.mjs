// UI-only QA in an isolated browser. No user browser/profile/storage inspection.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
import {createHash} from 'node:crypto';
const require=createRequire(path.resolve('../digital-heritage-app-bilingual/package.json'));
const {chromium,expect}=require('@playwright/test');
const browser=await chromium.launch();const page=await browser.newPage({viewport:{width:390,height:844}});page.setDefaultTimeout(30000);
const errors=[],sent=[],remoteImages=[];
page.on('pageerror',e=>errors.push(e.message));page.on('console',m=>{if(m.type()==='error')errors.push(m.text());});
page.on('request',r=>{if(!['GET','HEAD'].includes(r.method()))sent.push(r.url());if(r.resourceType()==='image'&&/^https?:/.test(r.url())&&!r.url().startsWith('http://127.0.0.1:5001/'))remoteImages.push(r.url());});
async function open(route,language='English'){
  await page.goto('http://127.0.0.1:5001'+route);await page.locator('flutter-view').waitFor({timeout:60000});
  const placeholder=page.locator('flt-semantics-placeholder');if(await placeholder.count())await placeholder.evaluate(n=>n.click());
  await page.getByRole('button',{name:language,exact:true}).click();await page.getByRole('button',{name:language,exact:true}).waitFor({state:'detached'});
  await page.waitForLoadState('networkidle');
}
async function type(locator,value){await locator.click();await page.keyboard.press('ControlOrMeta+A');await page.keyboard.insertText(value);}
async function language(value){await page.mouse.wheel(0,50000);await page.getByRole('button',{name:/Language \/ ভাষা:/}).click();await page.getByRole('button',{name:value,exact:true}).click();}
try{
  const inspect=process.argv.includes('--inspect');
  await open(inspect?(process.argv.find(a=>a.startsWith('--route='))?.slice(8)??'/admin/review-queue?preview=samples'):'/admin?review=4a');
  if(inspect){console.log(await page.locator('body').ariaSnapshot());}
  else{
    assert.equal(new URL(page.url()).search,'?review=4a');
    await page.getByRole('button',{name:'Open workspace menu',exact:true}).click();
    await page.getByRole('button',{name:'Media Library',exact:true}).click();
    await page.getByText('Media Library will be available in a later build step. No administrative changes were made.').last().waitFor();
    assert.equal(new URL(page.url()).pathname,'/admin');
    await page.getByRole('button',{name:'Open Review Queue',exact:true}).click();await page.waitForURL('**/admin/review-queue');
    await page.getByText('Queue disconnected · Count unavailable').last().waitFor();
    assert.equal(await page.getByRole('button',{name:'Review Contribution',exact:true}).count(),0);
    await page.getByRole('button',{name:'View illustrative samples',exact:true}).click();await page.waitForURL('**/admin/review-queue?preview=samples');
    await type(page.getByRole('textbox',{name:/Search contributions/}),'Example food');
    await language('বাংলা');await page.mouse.wheel(0,-50000);
    const search=page.getByRole('textbox').first();await search.click();await expect(search).toHaveValue('Example food');
    assert.equal(new URL(page.url()).search,'?preview=samples');await language('English');
    await page.getByRole('group',{name:'Review Contribution: Example food contribution',exact:true}).getByRole('button',{name:'Review Contribution',exact:true}).click();await page.waitForURL('**/admin/review-queue/example-food');
    await page.getByRole('button',{name:'View Evidence Details',exact:true}).click();
    await page.getByText('No real attachment exists. This dialog demonstrates evidence inspection only.').last().waitFor();
    await page.getByRole('button',{name:'Close Evidence Preview',exact:true}).click();
    await page.getByRole('button',{name:'Request Changes',exact:true}).click();await page.getByText('Enter a reason for requesting changes.').last().waitFor();
    await type(page.getByRole('textbox',{name:/Review Notes/}),'Literal reviewer বাংলা notes');
    await language('বাংলা');await language('English');
    await page.getByRole('button',{name:'Approve Contribution',exact:true}).click();
    await page.getByText('This is a decision preview only. Nothing will be sent to a server or published. No live status or permission will change.').last().waitFor();
    await page.getByRole('button',{name:'Cancel',exact:true}).click();
    await page.getByRole('button',{name:'Approve Contribution',exact:true}).click();
    await page.getByRole('button',{name:'Confirm Decision Preview',exact:true}).click();
    await page.getByText('Submission Review: Decision Result').last().waitFor();
    await page.getByText('Literal reviewer বাংলা notes').last().waitFor();
    await page.getByText('No queue status, citizen submission, heritage record or permission was changed.').last().waitFor();
    await page.getByRole('button',{name:'Return to Review Queue',exact:true}).click();
    await page.getByText('Under Review').last().waitFor();
    await open('/admin/review-queue/example-food');
    await page.getByRole('textbox',{name:/Review Notes/}).click();await expect(page.getByRole('textbox',{name:/Review Notes/})).toHaveValue('');
    await open('/admin/review-queue/unknown');await page.getByText('Sample contribution not available').last().waitFor();
    assert.deepEqual(errors,[]);assert.deepEqual(sent,[]);assert.deepEqual(remoteImages,[]);
    const result={passed:true,bundleSha256:createHash('sha256').update(fs.readFileSync('build/web/main.dart.js')).digest('hex'),directQueryAndLanguage:true,deferredToolsStaySafe:true,explicitSamplesOnly:true,bilingualSearchPreserved:true,
      evidenceClearlyFictional:true,requiredReasons:true,confirmationCancellation:true,decisionIsPreviewOnly:true,queueUnchanged:true,reloadClearsFeedback:true,unknownSampleSafe:true,errors,sent,remoteImages};
    fs.writeFileSync('build/part4a-web-smoke.json',JSON.stringify(result,null,2));console.log(result);
  }
}catch(error){console.log(await page.locator('body').ariaSnapshot());await page.screenshot({path:'build/part4a-smoke-diagnostic.png'});throw error;}
finally{await browser.close();}
