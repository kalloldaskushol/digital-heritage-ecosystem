// Phase 4 connected browser smoke. All identities/data are disposable and all
// browser traffic is restricted to loopback plus an intercepted .invalid alias.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import {createRequire} from 'node:module';
import {startPhase4BrowserFixture,fixturePassword,fixtureAreas} from '../../digital-heritage-app-bilingual/supabase/tests/phase4-browser-fixture.mjs';
const require = createRequire(path.resolve('../digital-heritage-app-bilingual/package.json'));
const {chromium,expect} = require('@playwright/test');
const base = process.argv.find(v=>v.startsWith('--base='))?.slice(7) ?? 'http://127.0.0.1:5024';
assert.ok(['127.0.0.1','localhost'].includes(new URL(base).hostname),'Only a loopback app is allowed');
const output = 'build/phase4-browser'; fs.mkdirSync(output,{recursive:true});
const fixture = await startPhase4BrowserFixture();
const browser = await chromium.launch();
const blocked = [], errors = [], result = {passed:false,transport:'loopback SQL + synthetic Auth, not hosted Supabase',checks:[]};
let page;
try {
  const context = await browser.newContext({viewport:{width:390,height:844},serviceWorkers:'block'});
  await context.route('**/*',async route=>{
    const url = new URL(route.request().url());
    if (url.origin === 'https://phase4-local.invalid') {
      return route.fulfill({response:await route.fetch({url:fixture.url+url.pathname+url.search})});
    }
    if (url.origin === new URL(base).origin || ['data:','blob:','about:'].includes(url.protocol)) return route.continue();
    blocked.push(url.origin); return route.abort('blockedbyclient');
  });
  page = await context.newPage(); page.setDefaultTimeout(30000);
  page.on('pageerror',e=>errors.push(e.message));
  page.on('console',m=>{if(m.type()==='error') errors.push(m.text());});
  async function open(route,language='English') {
    await page.goto(base+route);
    await page.locator('flutter-view').waitFor({timeout:60000});
    const placeholder = page.locator('flt-semantics-placeholder');
    if(await placeholder.count()) await placeholder.evaluate(n=>n.click());
    await page.getByRole('button',{name:language,exact:true}).click();
    await page.getByRole('button',{name:language,exact:true}).waitFor({state:'detached'});
  }
  const button = name=>page.getByRole('button',{name,exact:true});
  async function click(locator) {
    await locator.waitFor();
    for(let n=0;n<5;n++) {
      const box=await locator.boundingBox();
      if(!box || (box.y+box.height/2>=0 && box.y+box.height/2<740)) break;
      await page.mouse.move(190,450); await page.mouse.wheel(0,box.y+box.height/2-450);
      await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))));
    }
    await locator.click();
  }
  async function choose(label,value) {
    await click(button(label));
    await page.getByRole('menuitem',{name:value,exact:true}).click();
  }
  async function type(locator,value) {
    await click(locator);
    await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))));
    await locator.press('ControlOrMeta+A');
    await locator.press('Backspace');
    await page.keyboard.insertText(value);
    await expect(locator).toHaveValue(value);
  }
  async function login(kind) {
    await open('/super-admin');
    await button('Sign In').click();
    await type(page.getByRole('textbox',{name:/^Email Address\b/}),fixture.users.get(kind).email);
    await type(page.getByRole('textbox',{name:/^Password\b/}),fixturePassword);
    await page.keyboard.press('Tab');
    await page.mouse.move(190,650); await page.mouse.wheel(0,450);
    await button('Sign In').last().click();
    await button('Continue').click();
    await page.waitForURL(url=>url.pathname==='/super-admin');
  }
  await login('super');
  await button('Division').waitFor();
  await choose('Division','Sylhet Division');
  await choose('District','Sylhet');
  await expect.poll(async()=>await page.locator('body').ariaSnapshot()).toContain('Jaintiapur, Registered heritage records');
  const aria=()=>page.locator('body').ariaSnapshot();
  async function chart(registered,pending,rows) {
    await expect.poll(aria).toContain(`Registered heritage records ${registered} Pending submissions ${pending}`);
    const tree=await aria();
    assert.equal((tree.match(/, Registered heritage records, /g) ?? []).length,rows);
  }
  const raw=await fixture.counts();
  const districtRows=raw.filter(r=>[fixtureAreas.upazila,fixtureAreas.secondUpazila,fixtureAreas.thirdUpazila].includes(r.id));
  const registered=districtRows.reduce((n,r)=>n+r.registered,0),pending=districtRows.reduce((n,r)=>n+r.pending,0);
  await chart(registered,pending,3);
  result.charts={district:{registered,pending},upazila:raw.find(r=>r.id===fixtureAreas.upazila)};
  result.checks.push('District totals and every Upazila bar agree with independent SQL, including unpublished records, own pending and successful zeros');
  for(const row of districtRows) {
    const tree=await aria();
    assert.ok(tree.includes(`${row.name_en}, Registered heritage records, ${row.registered}`));
    assert.ok(tree.includes(`${row.name_en}, Pending submissions, ${row.pending}`));
  }
  await page.mouse.move(190,600); await page.mouse.wheel(0,600);
  await page.screenshot({path:`${output}/overview-district.png`});
  await choose('Upazila All Upazilas','Jaintiapur');
  const ownArea=raw.find(r=>r.id===fixtureAreas.upazila);
  await chart(ownArea.registered,ownArea.pending,1);
  await page.mouse.move(190,600); await page.mouse.wheel(0,600);
  await page.screenshot({path:`${output}/overview-upazila.png`});
  await choose('Upazila Jaintiapur','All Upazilas');
  await chart(registered,pending,3);
  result.checks.push('District > Upazila > district switching refreshes exact counts without a page limit');
  await click(button('People & Admin Access'));
  await page.getByRole('textbox').waitFor();
  if(process.argv.includes('--inspect')) {
    console.log(await page.locator('body').ariaSnapshot());
    await page.screenshot({path:`${output}/inspect.png`});
  } else {
    await expect(button('Select person')).toHaveCount(10);
    await click(button('Next')); await expect(button('Select person')).toHaveCount(6);
    await click(button('Previous')); await expect(button('Select person')).toHaveCount(10);
    const search=page.getByRole('textbox',{name:'Search by name or email',exact:true});
    async function findPeople(value) {
      await type(search,value); await page.keyboard.press('Tab'); await click(button('Search people'));
    }
    await findPeople('Local Assignment Target');
    await expect(button('Select person')).toHaveCount(1);
    await expect.poll(aria).toContain('candidate@phase4.example.test');
    await findPeople('candidate@phase4.example.test');
    await expect(button('Select person')).toHaveCount(1);
    await findPeople(''); await expect(button('Select person')).toHaveCount(10);
    result.checks.push('People server pagination shows 10 then 6; name and email search each find the intended account');
    await choose('Home-area filter All home areas','Area not set');
    await expect(button('Select person')).toHaveCount(10);
    await expect.poll(aria).toContain('admin@phase4.example.test');
    assert.ok(!(await aria()).includes('candidate@phase4.example.test'));
    await choose('Home-area filter Area not set','Choose home Upazila');
    await choose('Division','Sylhet Division');
    await choose('District','Sylhet');
    await choose('Upazila','Gowainghat');
    await expect(button('Select person')).toHaveCount(1);
    await expect.poll(aria).toContain('candidate@phase4.example.test');
    assert.ok(!(await aria()).includes('admin@phase4.example.test'));
    await page.screenshot({path:`${output}/people-home-filter.png`});
    result.checks.push('Area not set includes an assigned Admin with no home; Gowainghat home filter returns the citizen without inferring an Admin assignment');
    await click(button('Select person'));
    await button('Division').waitFor();
    assert.equal(new URL(page.url()).searchParams.get('person'),fixture.users.get('candidate').id);
    const before=await fixture.access(); assert.equal(before.person.grants.length,0);
    await choose('Division','Sylhet Division'); await choose('District','Sylhet');
    await choose('Upazila All Upazilas','Jaintiapur');
    await click(page.getByRole('checkbox',{name:'Review submissions',exact:true}));
    const reason=page.getByRole('textbox',{name:/^Reason\b/});
    async function confirmChange(text) {
      await type(reason,text); await page.keyboard.press('Tab');
      await click(button('Review access change'));
      await button('Confirm access change').waitFor();
      assert.ok((await aria()).includes(text));
      const noWriteYet=await fixture.access();
      await page.screenshot({path:`${output}/confirmation-${noWriteYet.audit.length+1}.png`});
      await click(button('Confirm access change'));
      await expect.poll(async()=>(await fixture.access()).audit.length).toBe(noWriteYet.audit.length+1);
      await expect.poll(aria).toContain('Admin access change saved and audited.');
      await button('Edit this assignment').waitFor();
      return fixture.access();
    }
    const granted=await confirmChange('Local browser grant - explicit Jaintiapur review');
    assert.equal(granted.person.role,'ADMIN');
    assert.equal(granted.person.homeUpazila.id,fixtureAreas.secondUpazila);
    assert.equal(granted.person.grants[0].locationId,fixtureAreas.upazila);
    assert.deepEqual(granted.person.grants[0].permissions,['contributions.review']);
    await click(button('Edit this assignment'));
    await click(page.getByRole('checkbox',{name:'Maintain heritage records',exact:true}));
    const updated=await confirmChange('Local browser update - add maintenance');
    assert.deepEqual(updated.person.grants[0].permissions,['contributions.review','records.maintain']);
    await click(button('Edit this assignment'));
    await choose('Assignment status Active','Suspended');
    const suspended=await confirmChange('Local browser suspend - end fixture appointment');
    assert.equal(suspended.person.grants[0].status,'SUSPENDED');
    assert.equal(suspended.person.status,'ACTIVE');
    assert.equal(suspended.person.homeUpazila.id,fixtureAreas.secondUpazila);
    assert.equal(suspended.audit.length,3);
    result.access={role:suspended.person.role,accountStatus:suspended.person.status,
      home:suspended.person.homeUpazila.id,assignment:suspended.person.grants[0],audit:suspended.audit};
    result.checks.push('Browser grant, update and suspend use migration 007 and create exactly three audit entries; home and citizen account remain unchanged');
    await page.evaluate(()=>localStorage.clear()); // This context contains test data only.
    await login('admin');
    await expect.poll(aria).toContain('Verified, active Super Admin access is required.');
    assert.ok(!(await aria()).includes('Registered heritage records 2'));
    await page.screenshot({path:`${output}/admin-denied-overview.png`});
    await open('/super-admin/people');
    await expect.poll(aria).toContain('Verified, active Super Admin access is required.');
    await expect(button('Select person')).toHaveCount(0);
    await page.screenshot({path:`${output}/admin-denied-people.png`});
    await assert.rejects(fixture.deniedOverview,e=>e.code==='PT403');
    await assert.rejects(fixture.deniedPeople,e=>e.code==='PT403');
    result.checks.push('Regular Admin denied on both screens and by both backend RPCs');
    assert.equal(fixture.calls.filter(v=>v.name.startsWith('read_super_admin') && v.actor===fixture.users.get('admin').id).length,0);
    assert.ok(fixture.calls.filter(v=>v.name==='read_session').length<40,'Identity requests must stay bounded after login');
    assert.deepEqual(blocked,[]); assert.deepEqual(errors,[]);
    result.passed=true;
    console.log(JSON.stringify(result,null,2));
  }
} catch(error) {
  result.error = error.message;
  if(page) {
    await page.screenshot({path:`${output}/failure.png`}).catch(()=>{});
    fs.writeFileSync(`${output}/failure-aria.txt`,await page.locator('body').ariaSnapshot().catch(()=>''));
  }
  throw error;
} finally {
  result.blockedOrigins = blocked; result.browserErrors = errors;
  result.rpcCounts = Object.fromEntries([...new Set(fixture.calls.map(v=>v.name))].map(name=>[name,fixture.calls.filter(v=>v.name===name).length]));
  fs.writeFileSync(`${output}/result.json`,JSON.stringify(result,null,2));
  await browser.close(); await fixture.close();
}
