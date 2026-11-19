// Read-only baseline audit, apart from the generated QA report below.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';
const read=file=>{const bytes=fs.readFileSync(file);return bytes.toString(bytes[0]===255?'utf16le':'utf8').replace(/^\uFEFF/,'');};
const hash=file=>crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex').toUpperCase();
const backup='../digital-heritage-flutter-backup-remaining-20261119';
const csv=file=>read(file).split(/\r?\n/).slice(1).filter(Boolean).map(line=>line.match(/^"(.*)","([A-F0-9]+)"$/)).filter(Boolean);
const baseline=csv(path.join(backup,'backup-manifest.csv'));
const references=csv(path.join(backup,'next-reference-manifest.csv'));
const goldens=baseline.filter(row=>row[1].startsWith('test\\goldens\\'));
const unchanged=file=>hash(file)===hash(path.join(backup,file));
const log=name=>read(`build/remaining-${name}.log`);
const count=name=>Number(log(name).match(/\+(\d+): All tests passed!/)?.[1]??0);
const images=JSON.parse(read('assets/data/heritage_images.json'));
const comparisons=JSON.parse(read('build/parity-remaining/report.json'));
const bundle=hash('build/web/main.dart.js');
const result={
  tests:count('full-tests'),newWorkflowTests:count('management-tests'),
  newGoldenTests:count('goldens'),androidIntegrationTests:count('android-integration-final'),
  analysis:log('analyze').includes('No issues found!'),
  format:log('format').includes('(0 changed)'),
  localization:log('localization').trim(),
  prototypeMedia:log('media').includes('9 registered assets (3 cleared, 6 prototype-only)'),
  publicReleaseBlocked:log('media-release').includes('Release blocked: 6 prototype-only images remain.'),
  webBuild:log('web-build-final').includes('Built build'),
  debugApk:log('apk-final').includes('Built build'),
  normalApkTarget:log('apk-final').includes('-Ptarget=lib/main.dart'),
  normalAndroidLaunch:read('build/remaining-android-launch.xml').includes('Super Admin'),
  webSmoke:JSON.parse(read('build/remaining-web-smoke.json')),
  backupFiles:baseline.length,referenceFiles:references.length,
  changedReferences:references.filter(row=>hash(path.resolve('..',row[1]))!==row[2]).map(row=>row[1]),
  existingGoldens:goldens.length,
  changedExistingGoldens:goldens.filter(row=>hash(row[1])!==row[2]).map(row=>row[1]),
  newGoldens:fs.readdirSync('test/goldens').filter(name=>name.startsWith('remaining_')&&name.endsWith('.png')).length,
  photosUnchanged:Object.values(images).filter(image=>unchanged(image.assetPath)).length,
  protectedFixturesUnchanged:['heritage_content','heritage_images','admin_review_preview','admin_heritage_records','admin_media_library']
    .every(name=>unchanged(`assets/data/${name}.json`)),
  comparisonCases:comparisons.length,
  comparisonErrors:comparisons.flatMap(row=>row.errors),
  comparisonWidths:[...new Set(comparisons.map(row=>row.width))].sort((a,b)=>a-b),
  comparisonLanguages:[...new Set(comparisons.map(row=>row.locale))].sort(),
  mobileScrollConfirmed:comparisons.filter(row=>row.width===390).length===52&&comparisons.filter(row=>row.width===390).every(row=>row.mobileScrolled===true),
  capturesMatchCurrentBundle:comparisons.filter(row=>row.target==='flutter').length===104&&comparisons.filter(row=>row.target==='flutter').every(row=>row.bundleSha256?.toUpperCase()===bundle),
  scope:'Local prototype UI migration only; no authentication, backend, official publication, real audit history, maps or access grants.',
  visualBoundary:'Comparison captures and new regression candidates support review. They are not user approval or a claim of exact cross-renderer pixel equality.',
};
fs.writeFileSync('build/remaining-verification.json',JSON.stringify(result,null,2));
console.log(JSON.stringify(result,null,2));
assert.equal(result.tests,936);assert.equal(result.newWorkflowTests,134);assert.equal(result.newGoldenTests,112);assert.equal(result.androidIntegrationTests,8);
for(const key of ['analysis','format','prototypeMedia','publicReleaseBlocked','webBuild','debugApk','normalApkTarget','normalAndroidLaunch','protectedFixturesUnchanged','mobileScrollConfirmed','capturesMatchCurrentBundle'])assert.equal(result[key],true,key);
assert(result.localization.includes('1565 matched'));
assert.equal(result.webSmoke.passed,true);assert.equal(result.webSmoke.bundleSha256.toUpperCase(),bundle);
for(const key of ['errors','sent','remoteImages'])assert.deepEqual(result.webSmoke[key],[]);
assert.equal(result.backupFiles,399);assert.equal(result.referenceFiles,361);assert.deepEqual(result.changedReferences,[]);
assert.equal(result.existingGoldens,242);assert.deepEqual(result.changedExistingGoldens,[]);assert.equal(result.newGoldens,112);assert.equal(result.photosUnchanged,9);
assert.equal(result.comparisonCases,208);assert.deepEqual(result.comparisonErrors,[]);
assert.deepEqual(result.comparisonWidths,[390,540,820,1280]);assert.deepEqual(result.comparisonLanguages,['bn','en']);
