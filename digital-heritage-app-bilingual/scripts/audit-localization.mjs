import fs from 'node:fs';
import path from 'node:path';
import { chromium } from '@playwright/test';
const base=process.env.AUDIT_BASE_URL??'http://localhost:3001';
const manifest=JSON.parse(fs.readFileSync('.next/prerender-manifest.json','utf8'));
const routes=[...new Set(['/', '/admin/review-queue', '/admin/review-queue?preview=samples', ...Object.keys(manifest.routes).filter(route=>!route.startsWith('/_')&&!/\.(ico|png|txt|xml)$/.test(route))])];
fs.mkdirSync('playwright-report/localization-audit',{recursive:true});
const browser=await chromium.launch();
const context=await browser.newContext({viewport:{width:390,height:844}});
const page=await context.newPage();
page.setDefaultTimeout(15000);
const errors=[];
page.on('pageerror',(error)=>errors.push(error.message));
const findings=[];
for(const route of routes) {
  const response=await page.goto(base+route);
  await page.locator('[data-language-selector]').getByRole('button',{name:'বাংলা',exact:true}).click();
  await page.locator('[data-language-selector]').waitFor({state:'detached'});
  await page.evaluate(()=>document.fonts.ready);
  const details=await page.evaluate(()=>{
    const strings=[];
    const walker=document.createTreeWalker(document.body,NodeFilter.SHOW_TEXT);
    while(walker.nextNode()) {
      const node=walker.currentNode, parent=node.parentElement;
      const value=node.textContent.replace(/\s+/g,' ').trim();
      if(!parent||!value||!/[A-Za-z]{2}/.test(value)||parent.closest('script,style,noscript,input,textarea,[data-i18n-literal]')||!parent.getClientRects().length)continue;
      if(parent.closest('a[href^="https:"]'))continue;
      strings.push(value);
    }
    const attributes=[...document.querySelectorAll('main [aria-label],main [placeholder],main img[alt]')].flatMap(element=>['aria-label','placeholder','alt'].flatMap(name=>{
      const value=element.getAttribute(name);return value&&/[A-Za-z]{3}/.test(value)?[value]:[];
    }));
    return {english:[...new Set(strings)],attributes:[...new Set(attributes)],overflow:document.documentElement.scrollWidth-innerWidth,title:document.title,lang:document.documentElement.lang};
  });
  findings.push({route,status:response.status(),...details});
  if(['/', '/culture','/places','/add','/admin','/super-admin','/image-credits'].includes(route)) await page.screenshot({path:path.join('playwright-report/localization-audit',`${route.replaceAll('/','_')||'home'}.png`),fullPage:true});
  console.log(JSON.stringify(findings.at(-1)));
}
fs.writeFileSync('playwright-report/localization-audit/report.json',JSON.stringify({findings,errors},null,2));
console.log(`AUDITED ${findings.length} routes; ${errors.length} page errors.`);
await browser.close();
