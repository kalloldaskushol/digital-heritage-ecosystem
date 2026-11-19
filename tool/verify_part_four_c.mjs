// Local evidence audit. Reads source/reference snapshots; writes only its QA report.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';
const read=file=>{const bytes=fs.readFileSync(file);return bytes.toString(bytes[0]===255?'utf16le':'utf8').replace(/^\uFEFF/,'');};
const hash=file=>crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex').toUpperCase();
const backup='../digital-heritage-flutter-backup-part4c-20261119';
const csv=file=>read(file).split(/\r?\n/).slice(1).filter(Boolean).map(line=>line.match(/^"(.*)","([A-F0-9]+)"$/)).filter(Boolean);
const baseline=csv(path.join(backup,'backup-manifest.csv'));
const references=csv(path.join(backup,'next-reference-manifest.csv'));
const goldens=baseline.filter(row=>row[1].startsWith('test\\goldens\\'));
const images=JSON.parse(read('assets/data/heritage_images.json'));
const media=JSON.parse(read('assets/data/admin_media_library.json')).records;
const comparisons=JSON.parse(read('build/parity-part4c/report.json'));
const unchanged=file=>hash(file)===hash(path.join(backup,file));
const log=name=>read(`build/part4c-${name}.log`);
const count=name=>Number(log(name).match(/\+(\d+): All tests passed!/)?.[1]??0);
const bundle=hash('build/web/main.dart.js');
const result={
  baselineTests:count('baseline-tests'),
  tests:count('full-tests'),
  mediaTests:count('media-tests'),
  androidIntegrationTests:count('android-integration-final'),
  analysis:log('analyze').includes('No issues found!'),
  format:log('format').includes('(0 changed)'),
  localization:log('localization').trim(),
  prototypeMedia:log('media').includes('9 registered assets (3 cleared, 6 prototype-only)'),
  publicReleaseBlocked:log('media-release').includes('Release blocked: 6 prototype-only images remain.'),
  webBuild:log('web-build').includes('Built build'),
  debugApk:log('apk-final').includes('Built build'),
  normalApkTarget:log('apk-final').includes('-Ptarget=lib/main.dart'),
  normalAndroidLaunch:read('build/part4c-android-library.xml').includes('Media Library'),
  webSmoke:JSON.parse(read('build/part4c-web-smoke.json')),
  backupFiles:baseline.length,
  referenceFiles:references.length,
  changedReferences:references.filter(row=>hash(path.resolve('..',row[1]))!==row[2]).map(row=>row[1]),
  changedBaselineFiles:baseline.filter(row=>hash(row[1])!==row[2]).map(row=>row[1]),
  existingGoldens:goldens.length,
  changedExistingGoldens:goldens.filter(row=>hash(row[1])!==row[2]).map(row=>row[1]),
  newGoldens:fs.readdirSync('test/goldens').filter(name=>name.startsWith('part4c_')&&name.endsWith('.png')).length,
  comparisonCases:comparisons.length,
  mobileScrollCapturesConfirmed:comparisons.filter(row=>row.width===390).length===16&&comparisons.filter(row=>row.width===390).every(row=>row.mobileScrolled===true),
  comparisonErrors:comparisons.flatMap(row=>row.errors),
  comparisonWidths:[...new Set(comparisons.map(row=>row.width))].sort((a,b)=>a-b),
  comparisonLanguages:[...new Set(comparisons.map(row=>row.locale))].sort(),
  capturesMatchCurrentBundle:comparisons.filter(row=>row.target==='flutter').length===32&&comparisons.filter(row=>row.target==='flutter').every(row=>row.bundleSha256?.toUpperCase()===bundle),
  photosUnchanged:Object.values(images).filter(photo=>unchanged(photo.assetPath)).length,
  citizenContentUnchanged:unchanged('assets/data/heritage_content.json'),
  mediaMetadataUnchanged:unchanged('assets/data/heritage_images.json'),
  reviewExamplesUnchanged:unchanged('assets/data/admin_review_preview.json'),
  adminRecordsUnchanged:unchanged('assets/data/admin_heritage_records.json'),
  mediaRecords:media.length,
  mediaIDsUnique:new Set(media.map(r=>r.key)).size===media.length,
  exactRegisteredImages:media.every(r=>r.key===r.imageId&&Object.hasOwn(images,r.imageId))&&media.length===Object.keys(images).length,
  onlyLocalUsages:media.every(r=>r.usages.length>0&&r.usages.every(u=>u.href.startsWith('/')&&!u.href.startsWith('//')&&!u.href.includes('://'))),
};
fs.writeFileSync('build/part4c-verification.json',JSON.stringify(result,null,2));
console.log(JSON.stringify(result,null,2));
assert.equal(result.baselineTests,592);assert.equal(result.tests,690);assert.equal(result.mediaTests,62);
assert.equal(result.androidIntegrationTests,6);
for(const key of ['analysis','format','prototypeMedia','publicReleaseBlocked','webBuild','debugApk','normalApkTarget','normalAndroidLaunch','capturesMatchCurrentBundle','mobileScrollCapturesConfirmed','citizenContentUnchanged','mediaMetadataUnchanged','reviewExamplesUnchanged','adminRecordsUnchanged','mediaIDsUnique','exactRegisteredImages','onlyLocalUsages'])assert.equal(result[key],true,key);
assert(result.localization.includes('1551 matched'));
assert.equal(result.webSmoke.passed,true);assert.equal(result.webSmoke.bundleSha256.toUpperCase(),bundle);
for(const key of ['errors','sent','remoteImages'])assert.deepEqual(result.webSmoke[key],[]);
assert.equal(result.backupFiles,354);assert.equal(result.referenceFiles,361);assert.deepEqual(result.changedReferences,[]);
assert.equal(result.existingGoldens,206);assert.deepEqual(result.changedExistingGoldens,[]);assert.equal(result.newGoldens,36);
assert.equal(result.comparisonCases,64);assert.deepEqual(result.comparisonErrors,[]);
assert.deepEqual(result.comparisonWidths,[390,540,820,1280]);assert.deepEqual(result.comparisonLanguages,['bn','en']);
assert.equal(result.photosUnchanged,9);assert.equal(result.mediaRecords,9);
