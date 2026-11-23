// Capture current Next.js and Flutter views without replacing golden references.
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
const referencePath = ['../digital-heritage-app-bilingual/package.json', '../digital-heritage-app/package.json'].find(fs.existsSync);
if (!referencePath) throw new Error('The local Next.js reference is unavailable.');
const require = createRequire(path.resolve(referencePath));
const {chromium} = require('@playwright/test');
const argument = (key, fallback) => process.argv.find(value => value.startsWith(`--${key}=`))?.split('=').slice(1).join('=') ?? fallback;
const phase = argument('phase', 'before');
const width = Number(argument('width', '390'));
const locale = argument('locale', 'en');
const routes = argument('routes', '/,/places,/food,/culture,/places/prithimpasha-zamindar-bari,/add,/profile,/auth,/registry,/admin,/super-admin').split(',');
const targets = argument('target', 'next,flutter').split(',');
const output = `build/ui-review-20261123/${phase}/${locale}-${width}`;
fs.mkdirSync(output, {recursive: true});
const browser = await chromium.launch();
const report = [];
try {
  for (const route of routes) for (const target of targets) {
    const context = await browser.newContext({viewport: {width, height: width === 820 ? 1180 : width >= 1024 ? 900 : width === 540 ? 870 : 844}});
    const page = await context.newPage();
    page.setDefaultTimeout(60000);
    const base = target === 'next' ? 'http://localhost:3001' : 'http://127.0.0.1:5001';
    const errors = [];
    page.on('pageerror', error => errors.push(error.message));
    await page.goto(base + route);
    if (target === 'flutter') {
      await page.locator('flutter-view').waitFor();
      const placeholder = page.locator('flt-semantics-placeholder');
      if (await placeholder.count()) await placeholder.evaluate(node => node.click());
    }
    await page.getByRole('button', {name: locale === 'bn' ? 'বাংলা' : 'English', exact: true}).click();
    if (target === 'next') await page.evaluate(async () => {
      await document.fonts.ready;
      await Promise.all([...document.images].filter(image => {
        const bounds = image.getBoundingClientRect();
        return bounds.top < innerHeight && bounds.bottom > 0;
      }).map(image => image.decode().catch(() => {})));
    });
    await page.waitForLoadState('networkidle');
    if (target === 'flutter') await page.waitForTimeout(1500);
    const slug = route === '/' ? 'explore' : route.replaceAll('/', '_').replace(/^_/, '');
    const capture = async part => page.screenshot({path: `${output}/${target}-${slug}-${part}.png`});
    await page.mouse.move(0, 0);
    await capture('top');
    for (const [part, distance] of [['middle', 640], ['bottom', 50000]]) {
      await page.mouse.move(width / 2, 600);
      await page.mouse.wheel(0, distance);
      await page.waitForTimeout(target === 'flutter' ? 550 : 350);
      await page.mouse.move(0, 0);
      await capture(part);
    }
    console.log(`${target} ${route} ${locale} ${width}: ${errors.length} browser errors`);
    report.push({target, route, locale, width, errors});
    if (errors.length) console.log(errors.join('\n'));
    await context.close();
  }
} finally {
  fs.writeFileSync(`${output}/report.json`, JSON.stringify(report, null, 2));
  if (report.some(item => item.errors.length)) process.exitCode = 1;
  await browser.close();
}
