// Read-only evidence audit; writes only its own generated QA report.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';
const read=file=>{const bytes=fs.readFileSync(file);return bytes.toString(bytes[0]===255?'utf16le':'utf8').replace(/^\uFEFF/,'');};
const hash=file=>crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex').toUpperCase();
const backup='../digital-heritage-flutter-backup-part4b-20261119';
const csv=file=>read(file).split(/\r?\n/).slice(1).filter(Boolean).map(line=>line.match(/^"(.*)","([A-F0-9]+)"$/)).filter(Boolean);
const baseline=csv(path.join(backup,'backup-manifest.csv'));
const references=csv(path.join(backup,'next-reference-manifest.csv'));
const goldens=baseline.filter(row=>row[1].startsWith('test\\goldens\\'));
const photos=JSON.parse(read('assets/data/heritage_images.json'));
const records=JSON.parse(read('assets/data/admin_heritage_records.json')).records;
const comparisons=JSON.parse(read('build/parity-part4b/report.json'));
const unchanged=file=>hash(file)===hash(path.join(backup,file));
const log=name=>read(`build/part4b-${name}.log`);
const bundle=hash('build/web/main.dart.js');
const result={
  tests:Number(log('full-tests-final').match(/\+(\d+): All tests passed!/)?.[1]??0),
  recordTests:Number(log('records-tests').match(/\+(\d+): All tests passed!/)?.[1]??0),
  analysis:log('analyze').includes('No issues found!'),
  format:log('format').includes('(0 changed)'),
  localization:log('localization').trim(),
  prototypeMedia:log('media').includes('9 registered assets (3 cleared, 6 prototype-only)'),
  publicReleaseBlocked:log('media-release').includes('Release blocked: 6 prototype-only images remain.'),
  webBuild:log('web-build').includes('Built build'),
  debugApk:log('apk-final').includes('Built build'),
  normalApkTarget:log('apk-final').includes('-Ptarget=lib/main.dart'),
  normalAndroidLaunch:read('build/part4b-android-records.xml').includes('Heritage Records'),
  androidIntegrationTests:Number(log('android-integration-final').match(/\+(\d+): All tests passed!/)?.[1]??0),
  webSmoke:JSON.parse(read('build/part4b-web-smoke.json')),
  backupFiles:baseline.length,
  referenceFiles:references.length,
  changedReferences:references.filter(row=>hash(path.resolve('..',row[1]))!==row[2]).map(row=>row[1]),
  existingGoldens:goldens.length,
  changedExistingGoldens:goldens.filter(row=>hash(row[1])!==row[2]).map(row=>row[1]),
  newGoldens:fs.readdirSync('test/goldens').filter(name=>name.startsWith('part4b_')&&name.endsWith('.png')).length,
  comparisonCases:comparisons.length,
  comparisonErrors:comparisons.flatMap(row=>row.errors),
  comparisonWidths:[...new Set(comparisons.map(row=>row.width))].sort((a,b)=>a-b),
  comparisonLanguages:[...new Set(comparisons.map(row=>row.locale))].sort(),
  capturesMatchCurrentBundle:comparisons.filter(row=>row.target==='flutter').length===32&&comparisons.filter(row=>row.target==='flutter').every(row=>row.bundleSha256?.toUpperCase()===bundle),
  photosUnchanged:Object.values(photos).filter(photo=>unchanged(photo.assetPath)).length,
  citizenContentUnchanged:unchanged('assets/data/heritage_content.json'),
  mediaMetadataUnchanged:unchanged('assets/data/heritage_images.json'),
  reviewExamplesUnchanged:unchanged('assets/data/admin_review_preview.json'),
  prototypeRecords:records.length,
  recordIDsUnique:new Set(records.map(record=>record.id)).size===records.length,
  recordClassificationIntact:records.every(record=>record.dataStatus==='NON_AUTHORITATIVE_PROTOTYPE'&&['Source Reviewed','Source Review Pending','Under Review'].includes(record.status)),
  recordImagesRegistered:records.every(record=>Object.hasOwn(photos,record.imageId)),
};
fs.writeFileSync('build/part4b-verification.json',JSON.stringify(result,null,2));
console.log(JSON.stringify(result,null,2));
assert.equal(result.tests,592);
assert.equal(result.recordTests,46);
assert.equal(result.androidIntegrationTests,5);
for(const key of ['analysis','format','prototypeMedia','publicReleaseBlocked','webBuild','debugApk','normalApkTarget','normalAndroidLaunch','capturesMatchCurrentBundle','citizenContentUnchanged','mediaMetadataUnchanged','reviewExamplesUnchanged','recordIDsUnique','recordClassificationIntact','recordImagesRegistered'])assert.equal(result[key],true,key);
assert(result.localization.includes('1547 matched'));
assert.equal(result.webSmoke.passed,true);
assert.equal(result.webSmoke.bundleSha256.toUpperCase(),bundle);
for(const key of ['errors','sent','remoteImages'])assert.deepEqual(result.webSmoke[key],[]);
assert.equal(result.backupFiles,304);assert.equal(result.referenceFiles,361);
assert.deepEqual(result.changedReferences,[]);assert.equal(result.existingGoldens,166);
assert.deepEqual(result.changedExistingGoldens,[]);assert.equal(result.newGoldens,40);
assert.equal(result.comparisonCases,64);assert.deepEqual(result.comparisonErrors,[]);
assert.deepEqual(result.comparisonWidths,[390,540,820,1280]);assert.deepEqual(result.comparisonLanguages,['bn','en']);
assert.equal(result.photosUnchanged,9);assert.equal(result.prototypeRecords,7);
