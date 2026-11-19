// Approved-reference interaction captures in fresh local Chromium contexts.
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
const require=createRequire(path.resolve('../digital-heritage-app-bilingual/package.json'));
const {chromium}=require('@playwright/test');
const browser=await chromium.launch();
fs.mkdirSync('build/parity-part4b',{recursive:true});
try {
  for(const width of [390,1280]) {
    const page=await browser.newPage({viewport:{width,height:width===390?844:900}});
    await page.goto('http://127.0.0.1:3001/admin/heritage-records/gopal-mishty-ghor-sylhet/edit');
    await page.getByRole('button',{name:'English',exact:true}).click();
    await page.getByLabel('English Title',{exact:false}).fill('Explore');
    await page.getByLabel('Describe your proposed changes',{exact:true}).fill('Literal বাংলা local note');
    await page.getByRole('button',{name:'Preview Changes',exact:true}).click();
    await page.getByRole('dialog').waitFor();
    await page.screenshot({path:`build/parity-part4b/next-confirmation-en-${width}.png`});
    await page.getByRole('button',{name:'Confirm Local Preview',exact:true}).click();
    await page.getByRole('heading',{name:'Changes Previewed',exact:true}).waitFor();
    await page.screenshot({path:`build/parity-part4b/next-result-en-${width}.png`});
    await page.close();
  }
} finally {await browser.close();}
