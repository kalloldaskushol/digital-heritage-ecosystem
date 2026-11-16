import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';

const read=file=>{
  const bytes=fs.readFileSync(file);
  return bytes.toString(bytes[0]===255?'utf16le':'utf8').replace(/^\uFEFF/,'');
};
const tests=read('build/part2-all-tests.log');
const comparisons=JSON.parse(read('build/parity-part2/report.json'));
const content=JSON.parse(read('assets/data/heritage_content.json'));
const media=JSON.parse(read('assets/data/heritage_images.json'));
const source=JSON.parse(read('../digital-heritage-app-bilingual/src/lib/heritage-images.json'));
const hash=file=>crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex').toUpperCase();
const backup='../digital-heritage-flutter-backup-part2-20261112-210348';
const rows=read(path.join(backup,'next-reference-manifest.csv')).split(/\r?\n/).slice(1)
  .filter(Boolean).map(line=>line.match(/^"(.*)","([A-F0-9]+)"$/)).filter(Boolean);
const changedReferences=rows.filter(row=>hash(path.resolve('..',row[1]))!==row[2]).map(row=>row[1]);
const goldenRows=read(path.join(backup,'backup-manifest.csv')).split(/\r?\n/).slice(1)
  .filter(Boolean).map(line=>line.match(/^"(.*)","([A-F0-9]+)"$/)).filter(Boolean)
  .filter(row=>row[1].startsWith('test\\goldens\\'));
const changedExistingGoldens=goldenRows.filter(row=>hash(row[1])!==row[2]).map(row=>row[1]);
const result={
  unitWidgetGoldenTests:Number(tests.match(/\+(\d+): All tests passed!/)?.[1]??0),
  analysis:read('build/part2-analyze.log').includes('No issues found!'),
  format:read('build/part2-format.log').includes('(0 changed)'),
  localization:read('build/part2-localization.log').trim(),
  prototypeMedia:read('build/part2-media.log').includes('Media rights check passed'),
  publicReleaseBlocked:read('build/part2-media-release.log').includes('Release blocked: 6 prototype-only images remain.'),
  webBuild:read('build/part2-web-final.log').includes('Built build'),
  normalDebugApk:read('build/part2-apk-final.log').includes('Built build'),
  androidIntegrationTests:read('build/part2-android-integration.log').includes('+2: All tests passed!')?2:0,
  webSmoke:JSON.parse(read('build/part2-web-smoke.json')),
  referenceFiles:rows.length,changedReferences,
  existingGoldenCount:goldenRows.length,changedExistingGoldens,
  newGoldenCount:fs.readdirSync('test/goldens').filter(name=>name.startsWith('part2_')).length,
  comparisonCases:comparisons.length,comparisonErrors:comparisons.flatMap(item=>item.errors),
  dossiers:Object.keys(content.dossiers).length,
  imagesUnchanged:Object.entries(media).filter(([id,image])=>hash(image.assetPath)===hash(path.resolve(
    '../digital-heritage-app-bilingual/public',decodeURIComponent(source[id].src.split('?')[0]).replace(/^\//,'')))).length,
};
fs.writeFileSync('build/part2-verification.json',JSON.stringify(result,null,2));
console.log(JSON.stringify(result,null,2));
assert.equal(result.unitWidgetGoldenTests,233);
assert.equal(result.analysis&&result.format&&result.prototypeMedia&&result.publicReleaseBlocked&&result.webBuild&&result.normalDebugApk,true);
assert.equal(result.localization.includes('1534 matched'),true);
assert.equal(result.androidIntegrationTests,2);assert.equal(result.webSmoke.passed,true);
assert.equal(result.changedReferences.length,0);assert.equal(result.referenceFiles,361);
assert.equal(result.changedExistingGoldens.length,0);assert.equal(result.existingGoldenCount,38);
assert.equal(result.newGoldenCount,36);assert.equal(result.comparisonCases,112);assert.deepEqual(result.comparisonErrors,[]);
assert.equal(result.dossiers,6);assert.equal(result.imagesUnchanged,9);
