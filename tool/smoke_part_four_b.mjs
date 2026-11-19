// Isolated local browser, UI-only synthetic inputs. Never reads user storage.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
import {createHash} from 'node:crypto';
const require=createRequire(path.resolve('../digital-heritage-app-bilingual/package.json'));
const {chromium,expect}=require('@playwright/test');
const browser=await chromium.launch();
const page=await browser.newPage({viewport:{width:390,height:844}});
page.setDefaultTimeout(30000);
const errors=[],sent=[],remoteImages=[];
page.on('pageerror',error=>errors.push(error.message));
page.on('console',message=>{if(message.type()==='error')errors.push(message.text());});
page.on('request',request=>{
  if(!['GET','HEAD'].includes(request.method()))sent.push(request.url());
  if(request.resourceType()==='image'&&/^https?:/.test(request.url())&&!request.url().startsWith('http://127.0.0.1:5001/'))remoteImages.push(request.url());
});
const root='/admin/heritage-records',food='gopal-mishty-ghor-sylhet';
async function open(route){
  await page.goto('http://127.0.0.1:5001'+route);
  await page.locator('flutter-view').waitFor({timeout:60000});
  const placeholder=page.locator('flt-semantics-placeholder');
  if(await placeholder.count())await placeholder.evaluate(node=>node.click());
  await page.getByRole('button',{name:'English',exact:true}).click();
  await page.getByRole('button',{name:'English',exact:true}).waitFor({state:'detached'});
  await page.waitForLoadState('networkidle');
}
async function type(locator,value){
  await locator.click();
  // Flutter installs the focused text-input client on the next paint. Waiting
  // for that UI transition prevents typing into a soon-replaced semantic proxy.
  await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))));
  await page.keyboard.press('ControlOrMeta+A');await page.keyboard.press('Backspace');await page.keyboard.insertText(value);
  await expect(locator).toHaveValue(value);
}
async function language(value){
  await page.mouse.wheel(0,50000);
  await page.getByRole('button',{name:/Language \/ ভাষা:/}).click();
  await page.getByRole('button',{name:value,exact:true}).click();
}
async function button(name){await page.getByRole('button',{name,exact:true}).click();}
try {
  await open(process.argv.includes('--inspect')?(process.argv.find(arg=>arg.startsWith('--route='))?.slice(8)??root):'/admin?review=part4b');
  if(process.argv.includes('--inspect')) { console.log(await page.locator('body').ariaSnapshot()); }
  else {
    await button('Open workspace menu');await button('Heritage Records');
    await page.waitForURL('**'+root);
    await page.getByText('7 of 7 prototype records').last().waitFor();
    const search=page.getByRole('textbox',{name:/Search title or location/});
    await type(search,'gopal');await page.getByText('1 of 7 prototype records').last().waitFor();
    await type(search,'no-record-123');await page.getByText('No matching records').last().waitFor();
    await page.getByRole('button',{name:'Clear Filters',exact:true}).first().click();await type(search,'গোপাল');
    await page.getByText('1 of 7 prototype records').last().waitFor();
    await language('বাংলা');await page.mouse.wheel(0,-50000);
    const translatedSearch=page.getByRole('textbox').first();
    await translatedSearch.click();await expect(translatedSearch).toHaveValue('গোপাল');
    await language('English');
    await page.getByRole('group',{name:'Edit Preview: Gopal Mishty Ghor',exact:true}).getByRole('button',{name:'Edit Preview',exact:true}).click();
    await page.waitForURL('**'+root+'/'+food+'/edit');
    await page.mouse.wheel(0,600);
    const title=page.getByRole('textbox',{name:/English Title/});
    await type(title,'');await button('Preview Changes');
    await page.getByText('Enter an English title.').last().waitFor();
    await type(title,'Explore');
    await page.getByText('Enter an English title.',{exact:true}).waitFor({state:'detached'});
    await page.mouse.wheel(0,50000);
    await type(page.getByRole('textbox',{name:/Describe your proposed changes/}),'Literal বাংলা local note');
    await language('বাংলা');await language('English');
    await page.mouse.wheel(0,-50000);await page.mouse.wheel(0,600);
    await title.click();await expect(title).toHaveValue('Explore');
    await button('Preview Changes');await page.getByText('Preview Proposed Changes').last().waitFor();
    await page.screenshot({path:'build/parity-part4b/flutter-confirmation-en-390.png'});
    await page.keyboard.press('Escape');
    await page.getByRole('button',{name:'Close changes preview',exact:true}).waitFor({state:'detached'});
    await button('Preview Changes');await button('Confirm Local Preview');
    await page.getByText('Changes Previewed').last().waitFor();
    await page.getByText('Literal বাংলা local note').last().waitFor();
    await page.getByText('No published record, media credit, saved draft, queue status or permission was changed.').last().waitFor();
    await page.mouse.wheel(0,-50000);
    await page.screenshot({path:'build/parity-part4b/flutter-result-en-390.png'});
    await button('Back to Editing');await title.click();await expect(title).toHaveValue('Explore');
    await button('Cancel');await page.waitForURL('**'+root);
    await open(root+'/'+food+'/edit?review=part4b');
    assert.equal(new URL(page.url()).search,'?review=part4b');
    await page.mouse.wheel(0,600);
    await title.click();await expect(title).toHaveValue('Gopal Mishty Ghor');
    await open(root);await page.getByRole('group',{name:'View Record: Khasi Seng Kut Snem',exact:true}).getByRole('button',{name:'View Record',exact:true}).click();
    await page.getByText(/detail will be available in a later build step/).last().waitFor();
    assert.equal(new URL(page.url()).pathname,root);
    await open(root+'/unknown/edit');await page.getByText('Heritage record not available').last().waitFor();
    assert.deepEqual(errors,[]);assert.deepEqual(sent,[]);assert.deepEqual(remoteImages,[]);
    const result={passed:true,bundleSha256:createHash('sha256').update(fs.readFileSync('build/web/main.dart.js')).digest('hex'),
      recordsNavigation:true,bilingualSearch:true,emptyAndClear:true,literalInputsSurviveLanguage:true,requiredTitle:true,
      confirmationEscape:true,localResultOnly:true,editingRestoresInputs:true,reloadClearsProposal:true,directQueryRetained:true,
      unavailableDossierSafe:true,unknownRecordSafe:true,errors,sent,remoteImages};
    fs.writeFileSync('build/part4b-web-smoke.json',JSON.stringify(result,null,2));console.log(result);
  }
} catch(error) {
  console.log(await page.locator('body').ariaSnapshot());
  await page.screenshot({path:'build/part4b-smoke-diagnostic.png'});throw error;
} finally {await browser.close();}
