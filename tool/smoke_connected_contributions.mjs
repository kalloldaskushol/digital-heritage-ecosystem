import path from 'node:path';
import fs from 'node:fs';
import assert from 'node:assert/strict';
import {createRequire} from 'node:module';
const reference=['../digital-heritage-app-bilingual/package.json','../digital-heritage-app/package.json'].find(fs.existsSync);
if(!reference)throw new Error('The local Playwright dependency is unavailable.');
const require=createRequire(path.resolve(reference));
const {chromium}=require('@playwright/test');
const browser=await chromium.launch();
const errors=[],writes=[];
const base=process.argv[2]??'http://127.0.0.1:5001';
const english=JSON.parse(fs.readFileSync('lib/l10n/app_en.arb','utf8'));
const bangla=JSON.parse(fs.readFileSync('lib/l10n/app_bn.arb','utf8'));
const signInKey=Object.keys(english).find(key=>english[key]==='Sign In / Register');
fs.mkdirSync('build/contribution-browser',{recursive:true});
try{
  for(const language of ['en','bn']){
    const page=await browser.newPage({viewport:{width:390,height:844}});
    page.on('pageerror',error=>errors.push(error.message));
    page.on('request',request=>{
      if(request.method()==='POST'&&/rpc\/(create_submission_draft|update_submission_draft|transition_submission|reserve_evidence_upload)|storage\/v1\/object/.test(request.url()))writes.push(request.url());
    });
    for(const route of ['/add?mode=report','/submission-status?id=20000000-0000-4000-8000-000000000001']){
      await page.goto(base+route);
      await page.locator('flutter-view').waitFor({timeout:60000});
      const placeholder=page.locator('flt-semantics-placeholder');
      if(await placeholder.count())await placeholder.evaluate(node=>node.click());
      await page.getByRole('button',{name:language==='bn'?'বাংলা':'English',exact:true}).click();
      assert.equal(new URL(page.url()).search,new URL(base+route).search);
      await page.waitForTimeout(600);
      await page.mouse.wheel(0,30000);
      const signIn=page.getByRole('button',{name:language==='bn'?bangla[signInKey]:'Sign In / Register',exact:true});
      await signIn.waitFor({state:'attached',timeout:30000});
      // Read the rendered semantics instead of assuming translated button spelling.
      const buttons=await page.getByRole('button').allTextContents();
      assert.ok(buttons.length>0);
      await page.mouse.wheel(0,30000);
      await page.waitForTimeout(600);
      await page.screenshot({path:`build/contribution-browser/${language}-${route.startsWith('/add')?'add':'status'}.png`});
    }
    await page.close();
  }
  assert.deepEqual(errors,[]);
  assert.deepEqual(writes,[]);
  console.log('PASS: connected signed-out Add/status routes, both opening languages and preserved queries; no automatic private writes or browser errors.');
}finally{await browser.close();}
