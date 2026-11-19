// Independent browser context with synthetic input; no user sessions or storage.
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
const library='/admin/media-library';
async function open(route) {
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
  await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))));
  await page.keyboard.press('ControlOrMeta+A');await page.keyboard.press('Backspace');await page.keyboard.insertText(value);
  await expect(locator).toHaveValue(value);
}
async function button(name){await page.getByRole('button',{name,exact:true}).first().click();}
async function language(value){
  await page.mouse.wheel(0,50000);
  await page.getByRole('button',{name:/Language \/ ভাষা:/}).click();
  await button(value);
}
const result={passed:false,errors,sent,remoteImages,bundleSha256:createHash('sha256').update(fs.readFileSync('build/web/main.dart.js')).digest('hex')};
try {
  await open(process.argv.includes('--inspect')?library:'/admin?review=part4c');
  if(process.argv.includes('--inspect'))console.log(await page.locator('body').ariaSnapshot());
  else {
    await button('Open workspace menu');await button('Media Library');
    await page.waitForURL('**'+library);
    await page.getByText(/9 OF 9 PHOTOGRAPHS/).last().waitFor();
    let search=page.getByRole('textbox');
    await type(search,'gopal');await page.getByText(/1 OF 9 PHOTOGRAPHS/).last().waitFor();
    await button('Culture');await page.getByText('No photographs found',{exact:true}).waitFor();
    await button('Clear Filters');
    await type(search,'গোপাল');await button('Food');
    await language('বাংলা');await page.mouse.wheel(0,-50000);
    // Flutter's inactive semantic input is a proxy. Focus reconnects it to the
    // retained controller before reading its actual editable value.
    search=page.getByRole('textbox');await search.click();await expect(search).toHaveValue('গোপাল');
    await language('English');await page.mouse.wheel(0,-50000);
    await page.getByRole('button',{name:'View Media Details: Gopal Mishty Ghor',exact:true}).click();
    await page.waitForURL('**'+library+'/gopalMishtyGhor');
    await page.getByText('Media Detail Preview',{exact:true}).waitFor();
    assert.equal(await page.getByRole('textbox').count(),0);
    await page.goBack();await page.getByRole('textbox').click();await expect(page.getByRole('textbox')).toHaveValue('গোপাল');
    await button('Clear Filters');
    await page.getByRole('button',{name:'View Media Details: Prithimpasha Zamindar Bari',exact:true}).click();
    await button('Open Heritage Record');await page.waitForURL('**/places/prithimpasha-zamindar-bari');
    await page.goBack();await button('Image credits & media rights');await page.waitForURL('**/image-credits');
    await open(library+'/unknown?review=4c');
    await page.getByText('Photograph not found',{exact:true}).waitFor();
    await button('Back to Media Library');await page.waitForURL('**'+library);
    await open(library+'/jaintapurMegaliths?review=4c');
    await page.reload();
    await page.locator('flutter-view').waitFor({timeout:60000});
    const reloadPlaceholder=page.locator('flt-semantics-placeholder');
    if(await reloadPlaceholder.count())await reloadPlaceholder.evaluate(node=>node.click());
    await page.getByRole('button',{name:'বাংলা',exact:true}).click();
    assert.equal(new URL(page.url()).search,'?review=4c');
    await page.getByRole('img').first().waitFor();
    assert.deepEqual(errors,[]);assert.deepEqual(sent,[]);assert.deepEqual(remoteImages,[]);
    result.passed=true;
  }
} finally {
  fs.writeFileSync('build/part4c-web-smoke.json',JSON.stringify(result,null,2));
  await browser.close();
}
console.log(JSON.stringify(result,null,2));
