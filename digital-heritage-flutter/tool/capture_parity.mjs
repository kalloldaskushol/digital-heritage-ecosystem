import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
const require=createRequire(path.resolve('../digital-heritage-app-bilingual/package.json'));
const {chromium}=require('@playwright/test');
const partTwo=process.argv.includes('--part2');
const partThree=process.argv.includes('--part3');
const partFour=process.argv.includes('--part4a');
const output=partFour?'build/parity-part4a':partThree?'build/parity-part3':partTwo?'build/parity-part2':'build/parity';fs.mkdirSync(output,{recursive:true});
const browser=await chromium.launch();
const routes=partFour?['/admin','/admin/review-queue','/admin/review-queue?preview=samples','/admin/review-queue/example-place','/admin/review-queue/example-food','/admin/review-queue/example-culture']:partThree?['/registry','/my-submissions','/submission-status','/profile','/auth','/request-admin']:partTwo?['/food','/culture','/food/gopal-mishty-ghor-sylhet','/culture/sylheti-dhamail',
  '/places/shah-jalal-dargah-complex','/places/ali-amjad-clock-keane-bridge','/places/irabati-panthashala']:
  ['/','/places','/places/prithimpasha-zamindar-bari','/add','/image-credits'];
const widthArgument=process.argv.find(arg=>arg.startsWith('--width='));
const widths=widthArgument?[Number(widthArgument.split('=')[1])]:process.argv.includes('--full')?[390,540,820,1280]:[390];
const targetArgument=process.argv.find(arg=>arg.startsWith('--target='));
const targets=targetArgument?[targetArgument.split('=')[1]]:['next','flutter'];
const locales=process.argv.includes('--full')?['en','bn']:['en'];
const reports=[];
for(const width of widths)for(const locale of locales)for(const route of routes)for(const target of targets) {
 const context=await browser.newContext({viewport:{width,height:width===390?844:width===540?870:width===820?1180:900}});
 const page=await context.newPage();page.setDefaultTimeout(30000);const errors=[];page.on('pageerror',e=>errors.push(e.message));
 page.on('console',message=>{if(message.type()==='error')errors.push(message.text());});
 page.on('response',response=>{if(response.status()>=400&&response.request().resourceType()==='image')errors.push(`Image ${response.status()}: ${response.url()}`);});
 const base=target==='next'?'http://localhost:3001':'http://127.0.0.1:5001';
 await page.goto(base+route);
 if(target==='flutter') {
   await page.locator('flutter-view').waitFor({timeout:60000});
   const placeholder=page.locator('flt-semantics-placeholder');
   if(await placeholder.count())await placeholder.evaluate(node=>node.click());
 }
 await page.getByRole('button',{name:locale==='en'?'English':'বাংলা',exact:true}).click();
 await page.getByRole('button',{name:locale==='en'?'English':'বাংলা',exact:true}).waitFor({state:'detached'});
 if(target==='next')await page.evaluate(()=>document.fonts.ready);
 await page.waitForLoadState('networkidle');
 // CanvasKit paints asynchronously after image decoding; this is capture-only settling.
 if(target==='flutter') await page.waitForTimeout(2500);
 const captureName=route.replaceAll('/','_').replaceAll('?','_').replaceAll('=','_');
 await page.screenshot({path:path.join(output,`${target}-${captureName||'home'}-${locale}-${width}-top.png`)});
 if(width===390) {
   await page.mouse.wheel(0,850);await page.waitForTimeout(250);
   await page.screenshot({path:path.join(output,`${target}-${captureName||'home'}-${locale}-${width}-middle.png`)});
   await page.mouse.wheel(0,50000);await page.waitForTimeout(250);
   await page.screenshot({path:path.join(output,`${target}-${captureName||'home'}-${locale}-${width}-bottom.png`)});
 }
 reports.push({target,route,locale,width,errors,title:await page.title()});
 console.log(`${target} ${route} ${locale} ${width}: ${errors.length} errors`);
 await context.close();
}
const reportPath=path.join(output,'report.json');
const previous=process.argv.includes('--merge')&&fs.existsSync(reportPath)?JSON.parse(fs.readFileSync(reportPath,'utf8')):[];
const merged=[...previous.filter(old=>!reports.some(item=>item.target===old.target&&item.route===old.route&&item.locale===old.locale&&item.width===old.width)),...reports];
fs.writeFileSync(reportPath,JSON.stringify(merged,null,2));await browser.close();
