import { expect, test, type Page } from '@playwright/test';
import { bn } from '../src/lib/i18n/messages';
import { bilingualIncludes, translateText } from '../src/lib/i18n/translate';
import { getLocalizedHeritageContent } from '../src/lib/i18n/content';

async function select(page: Page, language: 'bn' | 'en') {
  await page.locator('[data-language-selector]').getByRole('button', { name: language === 'bn' ? 'বাংলা' : 'English', exact: true }).click();
  await expect(page.locator('[data-language-selector]')).toHaveCount(0);
  await expect(page.locator('html')).toHaveAttribute('lang', language);
}
async function switchTo(page: Page, language: 'bn' | 'en') {
  await page.getByRole('button', { name: /Language \/ ভাষা:/ }).click();
  await page.getByRole('dialog').getByRole('button', { name: language === 'bn' ? 'বাংলা' : 'English', exact: true }).click();
  await expect(page.getByRole('dialog')).toHaveCount(0);
  await expect(page.locator('html')).toHaveAttribute('lang', language);
}

test('opens immediately with language choices, keeps direct URL/query, persists only during navigation, and resets on reload', async ({ page }) => {
  await page.setViewportSize({width:390,height:844});
  await page.goto('/add?mode=report');
  await expect(page.locator('[data-language-selector]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'বাংলা', exact: true })).toBeVisible();
  await expect(page.locator('[data-add-screen]')).toHaveCount(0);
  await select(page,'bn');
  await expect(page).toHaveURL(/\/add\?mode=report$/);
  await expect(page.locator('#asset-title')).toBeVisible();
  await switchTo(page,'en');
  await page.getByRole('link', {name:'Go back to Explore',exact:true}).click();
  await expect(page.getByRole('heading',{name:'Living Tapestry of Sylhet'})).toBeVisible();
  await expect(page.locator('[data-language-selector]')).toHaveCount(0);
  await page.reload();
  await expect(page.locator('[data-language-selector]')).toBeVisible();
});

test('uses typed local dictionaries and stable-ID projections without changing canonical identifiers', () => {
  expect(Object.keys(bn).length).toBeGreaterThan(1400);
  expect(translateText('Under Review','bn')).toBe('পর্যালোচনাধীন');
  expect(bilingualIncludes('Gopal Mishty Ghor','গোপাল')).toBe(true);
  const record=getLocalizedHeritageContent('prithimpasha-zamindar-bari','bn');
  expect(record?.id).toBe('prithimpasha-zamindar-bari');
  expect(record && 'title' in record && record.title).toBe('পৃথিমপাশা জমিদার বাড়ি');
});

test('seeds only a new example in Bangla and never retranslates its later edits', async({page})=>{
  await page.goto('/add');await select(page,'bn');
  await expect(page.locator('#asset-title')).toHaveValue('ভবানীপুরের প্রাচীন খাড়া পাথর');
  await page.locator('#asset-title').fill('Under Review');
  await switchTo(page,'en');
  await expect(page.locator('#asset-title')).toHaveValue('Under Review');
  await switchTo(page,'bn');
  await expect(page.locator('#asset-title')).toHaveValue('Under Review');
});

for(const [route, title] of [
  ['/','Living Tapestry of Sylhet'], ['/places','Places Vault'], ['/food','Food Heritage Vault'], ['/culture','Culture Vault'],
  ['/places/prithimpasha-zamindar-bari','Prithimpasha Zamindar Bari'], ['/culture/sylheti-dhamail','Sylheti Dhamail'],
  ['/profile','User Profile'], ['/auth','Account Access'], ['/request-admin','Help preserve local heritage'], ['/registry','Saved Heritage'],
  ['/my-submissions','My Submissions'], ['/submission-status','Submission Status'], ['/image-credits','Image Credits & Rights'],
  ['/admin','Admin Dashboard'], ['/admin/review-queue','Review Queue'], ['/admin/heritage-records','Heritage Records'],
  ['/admin/media-library','Media Library'], ['/admin/activity-audit','Activity & Audit'], ['/admin/verification','Verification Manager'],
  ['/admin/status','Status Manager'], ['/admin/tags','Tags Manager'], ['/super-admin','Super Admin Dashboard'],
  ['/super-admin/requests','Admin Access Requests'], ['/super-admin/administrators','Administrators'],
] as const) test(`renders Bangla page headings and metadata at ${route}`,async({page})=>{
  await page.setViewportSize({width:390,height:844});
  await page.goto(route); await select(page,'bn');
  await expect((route === '/places' ? page.getByText(translateText('বাংলাদেশের ঐতিহ্য · Places Vault','bn'), {exact:true}) : page.getByRole('heading',{name:translateText(title,'bn'),exact:true})).first()).toBeVisible();
  await expect.poll(()=>page.title()).toContain('ডিজিটাল হেরিটেজ ইকোসিস্টেম');
  expect(await page.evaluate(()=>document.documentElement.scrollWidth-innerWidth)).toBeLessThanOrEqual(1);
});

test('searches Bangla in an English interface and English in Bangla, retaining selected filters',async({page})=>{
  await page.goto('/culture'); await select(page,'en');
  const search=page.locator('#culture-search');
  await page.getByRole('button',{name:'Living Folklore',exact:true}).click();
  await search.fill('ধামাইল');
  await expect(page.getByRole('heading',{name:'Sylheti Dhamail Folk Dance'})).toBeVisible();
  await expect(page.getByRole('heading',{name:'Khasi Seng Kut Snem'})).toHaveCount(0);
  await switchTo(page,'bn');
  await expect(page.getByRole('button',{name:translateText('Living Folklore','bn'),exact:true})).toHaveAttribute('aria-pressed','true');
  await expect(search).toHaveValue('ধামাইল');
  await search.fill('dhamail');
  await expect(page.getByRole('heading',{name:'সিলেটি ধামাইল লোকনৃত্য'})).toBeVisible();
});

test('preserves literal draft text, attachments and storage when changing language',async({page})=>{
  await page.goto('/add');await select(page,'en');
  // An exact dictionary key must still remain literal when entered by a person.
  await page.locator('#asset-title').fill('Under Review');
  await page.locator('#asset-description').fill('Keep my exact wording <script>বাংলা</script>');
  await page.locator('#asset-title').press('Tab');
  await expect.poll(()=>page.evaluate(()=>localStorage.getItem('digital-heritage-contribution-draft-v1'))).toContain('Under Review');
  await page.locator('input[type="file"]').setInputFiles({name:'Under Review.png', mimeType:'image/png', buffer:Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jfWQAAAAASUVORK5CYII=','base64')});
  await expect(page.getByText('Under Review.png',{exact:true})).toBeVisible();
  const filesBefore=await page.locator('main img').count();
  await switchTo(page,'bn');
  await expect(page.locator('#asset-title')).toHaveValue('Under Review');
  await expect(page.locator('#asset-description')).toHaveValue('Keep my exact wording <script>বাংলা</script>');
  expect(await page.locator('main img').count()).toBe(filesBefore);
  await expect(page.getByText('Under Review.png',{exact:true})).toBeVisible();
  await page.getByRole('link',{name:translateText('Go back to Explore','bn'),exact:true}).click();
  await page.getByRole('link',{name:/প্রোফাইল/}).first().click();
  await page.getByRole('link',{name:/আমার জমা ও খসড়া/}).click();
  await expect(page.locator('main')).toContainText('Under Review');
});

test('retains unsaved Admin and Super Admin inputs across language changes',async({page})=>{
  await page.goto('/admin/heritage-records/prithimpasha-zamindar-bari/edit');await select(page,'en');
  await page.locator('#record-field-title').fill('Historic Estates');
  await switchTo(page,'bn');
  await expect(page.locator('#record-field-title')).toHaveValue('Historic Estates');
  await page.goto('/super-admin/administrators/administrator-a');await select(page,'en');
  await page.locator('#access-notes').fill('Under Review');
  await switchTo(page,'bn');
  await expect(page.locator('#access-notes')).toHaveValue('Under Review');
});

test('language dialog traps keyboard focus, closes with Escape and restores the opener',async({page})=>{
  await page.goto('/');await select(page,'en');
  const button=page.getByRole('button',{name:/Language \/ ভাষা:/});
  await button.click();
  await expect(page.getByRole('dialog').getByRole('button',{name:'বাংলা',exact:true})).toBeFocused();
  await page.keyboard.press('Shift+Tab');
  await expect(page.getByRole('dialog').getByRole('button',{name:/Close/})).toBeFocused();
  await page.keyboard.press('Escape');
  await expect(page.getByRole('dialog')).toHaveCount(0);
  await expect(button).toBeFocused();
});

const responsiveRoutes = ['/', '/places', '/places/prithimpasha-zamindar-bari', '/add', '/request-admin', '/image-credits', '/admin/verification/prithimpasha-zamindar-bari', '/super-admin/administrators/administrator-a'];
for (const route of responsiveRoutes) for (const [width, scale] of [[320,1], [320,1.3], [320,2], [820,1], [1280,1]] as const) {
  test(`Bangla reflows at ${width}px and ${scale*100}% text on ${route}`, async ({page}, testInfo) => {
    await page.setViewportSize({width,height:width===820?1180:900});
    await page.goto(route); await select(page,'bn');
    await page.evaluate(()=>document.fonts.ready);
    if (scale !== 1) await page.evaluate((factor)=>{
      const nodes=[...document.querySelectorAll<HTMLElement>('body *')].filter(element=>!element.closest('script,style,svg') && (['INPUT','TEXTAREA','SELECT'].includes(element.tagName)||[...element.childNodes].some(node=>node.nodeType===Node.TEXT_NODE&&node.textContent?.trim())));
      const sizes=nodes.map(element=>({element,size:parseFloat(getComputedStyle(element).fontSize),line:parseFloat(getComputedStyle(element).lineHeight)}));
      for(const {element,size,line} of sizes) {element.style.fontSize=`${size*factor}px`;if(Number.isFinite(line))element.style.lineHeight=`${line*factor}px`;}
    },scale);
    expect(await page.evaluate(()=>document.documentElement.scrollWidth-innerWidth)).toBeLessThanOrEqual(1);
    const clipped=await page.locator('main h1,main h2,main h3,main p,main label,main dd,main input,main textarea,main select,main button,[data-draft-status] > span,[data-audio-controls] > span').evaluateAll(nodes=>nodes.filter(node=>{
      if(!node.getClientRects().length || node.closest('.hide-scrollbar,.sr-only') || node.classList.contains('truncate'))return false;
      const box=node.getBoundingClientRect();
      return box.left < -1 || box.right > innerWidth+1 || (!['INPUT','SELECT','TEXTAREA'].includes(node.tagName) && node.scrollWidth>node.clientWidth+1);
    }).map(node=>node.textContent?.trim() || node.getAttribute('aria-label') || node.id));
    expect(clipped).toEqual([]);
    const switcher=page.getByRole('button',{name:/Language \/ ভাষা:/});
    await switcher.scrollIntoViewIfNeeded();
    await expect(switcher).toBeInViewport();
    if(width===320 && scale===2 || width===1280) {
      await page.evaluate(()=>window.scrollTo({top:0,behavior:'instant'}));
      await page.screenshot({path:testInfo.outputPath('bangla-reflow.png'),fullPage:true});
    }
  });
}

test('keeps the canonical redirect and bilingual unknown-route fallback',async({page})=>{
  await page.goto('/places/jaintapur-megalithic-tombs');await select(page,'bn');
  await expect(page).toHaveURL(/\/places\/prithimpasha-zamindar-bari$/);
  await expect(page.getByRole('heading',{name:'পৃথিমপাশা জমিদার বাড়ি',exact:true})).toBeVisible();
  await page.goto('/not-a-real-screen');await select(page,'bn');
  await expect(page.getByRole('heading',{name:'পাতাটি পাওয়া যায়নি',exact:true})).toBeVisible();
  await expect(page.locator('html')).toHaveAttribute('lang','bn');
});

test('Bangla Add validation and simulated submission never send a contribution',async({page})=>{
  const writes:string[]=[];
  page.on('request',request=>{if(request.method()!=='GET')writes.push(request.url());});
  await page.goto('/add');await select(page,'bn');
  await page.locator('#asset-title').fill('');
  const submit=page.getByRole('button',{name:translateText('Review & Submit Asset','bn'),exact:false});
  await submit.click();
  await expect(page.getByText(translateText('Add an asset title before continuing.','bn'),{exact:true})).toBeVisible();
  await page.locator('#asset-title').fill('আমার স্থানীয় ঐতিহ্য');await submit.click();
  await expect(page.getByText(translateText('Submitted for prototype curation. No data was sent to a server.','bn'),{exact:true})).toBeVisible();
  expect(writes).toEqual([]);
});

test('Bangla Admin preview retains the proposed outcome and literal notes when switching',async({page})=>{
  await page.goto('/admin/verification/prithimpasha-zamindar-bari');await select(page,'bn');
  const preview=page.locator('[data-verification-actions] button');
  await preview.click();
  await expect(page.locator('main [role="alert"]')).toHaveText(translateText('Choose a proposed review outcome for this preview.','bn'));
  await page.getByRole('radio',{name:translateText('Recommend verification','bn'),exact:true}).check();
  await page.locator('#verification-notes').fill('Under Review');
  await preview.click();
  await expect(page.locator('main')).toContainText('Under Review');
  await switchTo(page,'en');
  await expect(page.locator('main')).toContainText('Recommend verification');
  await expect(page.locator('main')).toContainText('Under Review');
  await page.getByRole('button',{name:'Confirm Local Preview',exact:true}).click();
  await switchTo(page,'bn');
  await expect(page.getByText(translateText('Nothing was saved, published or sent to a server. The record’s status is unchanged.','bn'),{exact:true})).toBeVisible();
});
