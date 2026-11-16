import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';
const read=file=>{const b=fs.readFileSync(file);return b.toString(b[0]===255?'utf16le':'utf8').replace(/^\uFEFF/,'');};
const hash=file=>crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex').toUpperCase();
const backup='../digital-heritage-flutter-backup-part3-20261112-222830';
const csv=file=>read(file).split(/\r?\n/).slice(1).filter(Boolean).map(line=>line.match(/^"(.*)","([A-F0-9]+)"$/)).filter(Boolean);
const references=csv(path.join(backup,'next-reference-manifest.csv'));
const goldens=csv(path.join(backup,'backup-manifest.csv')).filter(r=>r[1].startsWith('test\\goldens\\'));
const comparisons=JSON.parse(read('build/parity-part3/report.json'));
const photos=JSON.parse(read('assets/data/heritage_images.json'));
const result={
  tests:Number(read('build/part3-all-tests.log').match(/\+(\d+): All tests passed!/)?.[1]??0),
  analysis:read('build/part3-analyze.log').includes('No issues found!'),
  format:read('build/part3-format.log').includes('(0 changed)'),
  localization:read('build/part3-localization.log').trim(),
  prototypeMedia:read('build/part3-media.log').includes('9 registered assets (3 cleared, 6 prototype-only)'),
  publicReleaseBlocked:read('build/part3-media-release.log').includes('Release blocked: 6 prototype-only images remain.'),
  webBuild:read('build/part3-web-build.log').includes('Built build'),
  debugApk:read('build/part3-apk-final.log').includes('Built build'),
  androidIntegrationTests:read('build/part3-android-integration.log').includes('+3: All tests passed!')?3:0,
  webSmoke:JSON.parse(read('build/part3-web-smoke.json')),
  referenceFiles:references.length,
  changedReferences:references.filter(r=>hash(path.resolve('..',r[1]))!==r[2]).map(r=>r[1]),
  existingGoldens:goldens.length,
  changedExistingGoldens:goldens.filter(r=>hash(r[1])!==r[2]).map(r=>r[1]),
  newGoldens:fs.readdirSync('test/goldens').filter(n=>n.startsWith('part3_')).length,
  comparisonCases:comparisons.length,comparisonErrors:comparisons.flatMap(r=>r.errors),
  photosUnchanged:Object.values(photos).filter(photo=>hash(photo.assetPath)===hash(path.join(backup,photo.assetPath))).length,
  contentUnchanged:hash('assets/data/heritage_content.json')===hash(path.join(backup,'assets/data/heritage_content.json')),
};
fs.writeFileSync('build/part3-verification.json',JSON.stringify(result,null,2));console.log(JSON.stringify(result,null,2));
assert.equal(result.tests,370);assert.equal(result.androidIntegrationTests,3);
for(const flag of ['analysis','format','prototypeMedia','publicReleaseBlocked','webBuild','debugApk','contentUnchanged'])assert.equal(result[flag],true,flag);
assert.equal(result.localization.includes('1539 matched'),true);assert.equal(result.webSmoke.passed,true);
assert.equal(result.referenceFiles,363);assert.deepEqual(result.changedReferences,[]);
assert.equal(result.existingGoldens,74);assert.deepEqual(result.changedExistingGoldens,[]);assert.equal(result.newGoldens,50);
assert.equal(result.comparisonCases,96);assert.deepEqual(result.comparisonErrors,[]);assert.equal(result.photosUnchanged,9);
