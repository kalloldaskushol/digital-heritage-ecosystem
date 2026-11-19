// Assemble local QA captures without changing either application's images.
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
const require=createRequire(path.resolve('../digital-heritage-app-bilingual/package.json'));
const {chromium}=require('@playwright/test');
const report=JSON.parse(fs.readFileSync('build/parity-remaining/report.json','utf8'));
const routes=[...new Set(report.map(r=>r.route))];
const browser=await chromium.launch();
for(const locale of ['en','bn'])for(const position of ['top','bottom'])for(let start=0;start<routes.length;start+=6) {
  const page=await browser.newPage({viewport:{width:1560,height:1300},deviceScaleFactor:1});
  const tiles=routes.slice(start,start+6).map(route=>{
    const name=route.replaceAll('/','_');
    return `<section><h2>${route} · ${locale} · ${position}</h2><div>${['next','flutter'].map(target=>{
      const bytes=fs.readFileSync(`build/parity-remaining/${target}-${name}-${locale}-390-${position}.png`);
      return `<figure><figcaption>${target}</figcaption><img src="data:image/png;base64,${bytes.toString('base64')}"/></figure>`;
    }).join('')}</div></section>`;
  }).join('');
  await page.setContent(`<style>*{box-sizing:border-box}body{margin:0;background:#ddd;font:12px Arial;display:grid;grid-template-columns:repeat(3,520px)}section{padding:4px}h2{font-size:12px;margin:4px;overflow-wrap:anywhere}section>div{display:flex}figure{margin:0;width:256px}figcaption{text-align:center}img{display:block;width:256px;height:auto}</style>${tiles}`);
  await page.screenshot({path:`build/parity-remaining/review-${locale}-${position}-${start}.png`,fullPage:true});
  await page.close();
}
await browser.close();
