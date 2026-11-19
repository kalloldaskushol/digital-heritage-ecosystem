// Isolated browser QA for the local Flutter build; no user browser/profile access.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
const require=createRequire(path.resolve('../digital-heritage-app-bilingual/package.json'));
const {chromium,expect}=require('@playwright/test');
const browser=await chromium.launch();
const context=await browser.newContext({viewport:{width:390,height:844}});
const page=await context.newPage();page.setDefaultTimeout(30000);
const errors=[];const remoteImages=[];
page.on('pageerror',error=>errors.push(error.message));
page.on('console',message=>{if(message.type()==='error')errors.push(message.text());});
page.on('request',request=>{
  if(request.resourceType()==='image'&&/^https?:/.test(request.url())&&!request.url().startsWith('http://127.0.0.1:5001/'))remoteImages.push(request.url());
});
async function choose(language='English') {
  await page.locator('flutter-view').waitFor({timeout:60000});
  const placeholder=page.locator('flt-semantics-placeholder');
  if(await placeholder.count())await placeholder.evaluate(node=>node.click());
  await page.getByRole('button',{name:language,exact:true}).click();
  await page.getByRole('button',{name:language,exact:true}).waitFor({state:'detached'});
  await page.waitForLoadState('networkidle');
}
try {
  await page.goto('http://127.0.0.1:5001/food?review=part2');await choose();
  if(process.argv.includes('--inspect') || process.argv.includes('--inspect-save') || process.argv.includes('--inspect-search')) {
    if(process.argv.includes('--inspect-save')) {
      await page.getByRole('button',{name:'Save Gopal Mishty Ghor',exact:true}).click();
      await page.waitForTimeout(500);
    }
    if(process.argv.includes('--inspect-search')) {
      await page.getByRole('textbox').first().click();
      await page.keyboard.insertText('গোপাল');
      await page.waitForTimeout(300);
      console.log(await page.locator('input').evaluateAll(nodes=>nodes.map(node=>({value:node.value,label:node.getAttribute('aria-label'),class:node.className,focused:node===document.activeElement}))));
      await page.screenshot({path:'build/part2-query-before.png'});
      console.log('Before language:',await page.locator('body').ariaSnapshot());
      await page.mouse.wheel(0,50000);
      await page.getByRole('button',{name:/Language \/ ভাষা:/}).click();
      await page.getByRole('button',{name:'বাংলা',exact:true}).click();
      await page.mouse.wheel(0,-50000);await page.waitForTimeout(300);
      await page.screenshot({path:'build/part2-query-after.png'});
      console.log(await page.locator('input').evaluateAll(nodes=>nodes.map(node=>({value:node.value,label:node.getAttribute('aria-label'),class:node.className,focused:node===document.activeElement}))));
    }
    console.log(await page.locator('body').ariaSnapshot());
  } else {
    const save=page.getByRole('button',{name:'Save Gopal Mishty Ghor',exact:true});
    await save.click();
    await page.getByRole('button',{name:/^Remove Gopal Mishty Ghor/}).waitFor();
    await page.reload();await choose();
    await page.getByRole('button',{name:/^Remove Gopal Mishty Ghor/}).waitFor();
    assert.equal(new URL(page.url()).search,'?review=part2');
    // Focus Flutter's editor before typing; filling its semantics proxy alone
    // changes the DOM proxy rather than sending a real text-editing event.
    await page.getByRole('textbox').first().click();
    await page.keyboard.insertText('গোপাল');
    await page.mouse.wheel(0,50000);
    await page.getByRole('button',{name:/Language \/ ভাষা:/}).click();
    await page.getByRole('button',{name:'বাংলা',exact:true}).click();
    // Flutter clears the unfocused HTML editing proxy while retaining the
    // visible canvas/controller value. Refocus to verify the actual editor.
    await page.mouse.wheel(0,-50000);
    await page.getByRole('textbox').first().click();
    await expect(page.getByRole('textbox').first()).toHaveValue('গোপাল');
    assert.equal(new URL(page.url()).search,'?review=part2');
    await page.mouse.wheel(0,50000);
    await page.getByRole('button',{name:/Language \/ ভাষা:/}).click();
    await page.getByRole('button',{name:'English',exact:true}).click();
    await page.mouse.wheel(0,-300);
    await page.getByRole('button',{name:'Review Candidate',exact:true}).click();
    await page.waitForURL('**/food/gopal-mishty-ghor-sylhet');
    await page.getByRole('button',{name:'Directions',exact:true}).click();
    // The visible SnackBar and its polite accessibility announcement share text.
    await page.getByText('Directions remain deferred until the map phase.',{exact:true}).last().waitFor();
    await page.goBack();await page.waitForURL('**/food?review=part2');
    await page.goto('http://127.0.0.1:5001/culture');await choose();
    await page.getByRole('textbox').first().click();
    await page.keyboard.insertText('ধামাইল');
    await page.mouse.wheel(0,450);
    await page.getByRole('button',{name:'Explore Culture Record',exact:true}).click();
    await page.waitForURL('**/culture/sylheti-dhamail');
    await page.getByRole('button',{name:'Culture Vault',exact:true}).waitFor();
    await page.goto('http://127.0.0.1:5001/places/irabati-panthashala');await choose('বাংলা');
    assert.equal(await page.getByRole('button',{name:'অনুলিপি করুন',exact:true}).count(),0);
    assert.deepEqual(errors,[]);assert.deepEqual(remoteImages,[]);
    const result={passed:true,bookmarkReload:true,bilingualSearch:true,languagePreservesInputAndQuery:true,
      pushedUrlAndBack:true,foodAndCultureDossiers:true,deferredDirections:true,irabatiNoInventedCoordinates:true,errors,remoteImages};
    fs.writeFileSync('build/part2-web-smoke.json',JSON.stringify(result,null,2));console.log(result);
  }
} finally {await browser.close();}
