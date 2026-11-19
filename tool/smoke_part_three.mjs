// Fresh isolated browser and UI-only setup. Never uses the user's browser/storage.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
const require=createRequire(path.resolve('../digital-heritage-app-bilingual/package.json'));
const {chromium,expect}=require('@playwright/test');
const browser=await chromium.launch();
const page=await browser.newPage({viewport:{width:390,height:844}});page.setDefaultTimeout(30000);
const errors=[],remoteImages=[],sent=[];
page.on('pageerror',e=>errors.push(e.message));
page.on('console',m=>{if(m.type()==='error')errors.push(m.text());});
page.on('request',r=>{
  if(r.resourceType()==='image'&&/^https?:/.test(r.url())&&!r.url().startsWith('http://127.0.0.1:5001/'))remoteImages.push(r.url());
  if(r.method()!=='GET'&&r.method()!=='HEAD')sent.push({method:r.method(),url:r.url()});
});
async function open(route,language='English'){
  await page.goto('http://127.0.0.1:5001'+route);
  await page.locator('flutter-view').waitFor({timeout:60000});
  const placeholder=page.locator('flt-semantics-placeholder');if(await placeholder.count())await placeholder.evaluate(n=>n.click());
  await page.getByRole('button',{name:language,exact:true}).click();
  await page.getByRole('button',{name:language,exact:true}).waitFor({state:'detached'});
  await page.waitForLoadState('networkidle');
}
async function type(locator,text){await locator.click();await page.keyboard.press('ControlOrMeta+A');await page.keyboard.insertText(text);}
async function language(label){
  await page.mouse.wheel(0,50000);await page.getByRole('button',{name:/Language \/ ভাষা:/}).click();
  await page.getByRole('button',{name:label,exact:true}).click();
}
try{
  await open('/auth?review=part3');
  if(process.argv.includes('--inspect')){console.log(await page.locator('body').ariaSnapshot());}
  else{
    await type(page.getByRole('textbox',{name:/Email Address/}),'demo@example.com');
    await type(page.getByRole('textbox',{name:/Password/}),'example-only');
    await language('বাংলা');
    await page.mouse.wheel(0,-50000);
    const email=page.getByRole('textbox',{name:/ইমেইল/});await email.click();await expect(email).toHaveValue('demo@example.com');
    assert.equal(new URL(page.url()).search,'?review=part3');
    await language('English');await page.mouse.wheel(0,-50000);
    await page.getByRole('button',{name:'Sign In',exact:true}).last().click();
    await page.getByText('Authentication is not connected. No login or account creation occurred.').last().waitFor();
    await page.getByRole('textbox',{name:/Email Address/}).click();await expect(page.getByRole('textbox',{name:/Email Address/})).toHaveValue('');
    await open('/request-admin');
    await type(page.getByRole('textbox',{name:/Full Name/}),'Example citizen');
    await type(page.getByRole('textbox',{name:/Email Address/}),'demo@example.com');
    await page.mouse.wheel(0,800);
    await page.getByRole('button',{name:'Select a pilot upazila',exact:true}).click();
    await page.getByRole('menuitem',{name:'Jaintiapur',exact:true}).click();
    await page.getByRole('checkbox',{name:/I understand/}).check();
    await page.getByRole('button',{name:'Preview Request',exact:true}).click();
    await page.getByText('Request not submitted').last().waitFor();
    await page.getByText('Example citizen').last().waitFor();
    assert.equal(await page.getByText('Experience & Motivation',{exact:true}).count(),0);
    await open('/food');await page.getByRole('button',{name:'Save Gopal Mishty Ghor',exact:true}).click();
    await open('/registry');await page.getByText('Gopal Mishty Ghor').last().waitFor();
    await type(page.getByRole('textbox').first(),'গোপাল');
    await page.getByRole('button',{name:/Remove Gopal Mishty Ghor from saved heritage/}).click();
    await page.getByText('Your saved heritage starts here').last().waitFor();
    await open('/registry');await page.getByText('Your saved heritage starts here').last().waitFor();
    await open('/add');
    await type(page.getByRole('textbox').first(),'Browser literal বাংলা draft');
    await page.getByRole('button',{name:'My Submissions',exact:true}).click();
    await page.waitForURL('**/my-submissions');await page.getByText('Browser literal বাংলা draft').last().waitFor();
    await page.getByRole('button',{name:'View Draft',exact:true}).click();
    await page.getByText('Draft Summary').last().waitFor();
    await page.getByRole('button',{name:'Close draft summary',exact:true}).click();
    await open('/submission-status');await page.getByRole('button',{name:'Workflow Preview',exact:true}).click();
    await page.getByText('Workflow Preview — Example Only').last().waitFor();
    assert.deepEqual(errors,[]);assert.deepEqual(remoteImages,[]);assert.deepEqual(sent,[]);
    const result={passed:true,accountLanguageAndQueryPreserved:true,noAuthentication:true,adminPreviewOnly:true,
      savedCollectionRemovalPersists:true,literalDraftSummary:true,workflowExplicitlyIllustrative:true,errors,remoteImages,sent};
    fs.writeFileSync('build/part3-web-smoke.json',JSON.stringify(result,null,2));console.log(result);
  }
}catch(error){console.log(await page.locator('body').ariaSnapshot());await page.screenshot({path:'build/part3-smoke-diagnostic.png'});throw error;}
finally{await browser.close();}
