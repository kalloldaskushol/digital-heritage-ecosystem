// Read-only audit of completed checks and protected reference/baseline files.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';

const read = file => {
  const buffer = fs.readFileSync(file);
  return buffer.toString(buffer[0] === 255 ? 'utf16le' : 'utf8').replace(/^\uFEFF/, '');
};
const hash = file => crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex').toUpperCase();
const backup = '../digital-heritage-flutter-backup-part4a-20261116-145938';
const csv = file => read(file).split(/\r?\n/).slice(1).filter(Boolean)
  .map(line => line.match(/^"(.*)","([A-F0-9]+)"$/)).filter(Boolean);
const references = csv(path.join(backup, 'next-reference-manifest.csv'));
const baseline = csv(path.join(backup, 'backup-manifest.csv'));
const goldens = baseline.filter(row => row[1].startsWith('test\\goldens\\'));
const comparisons = JSON.parse(read('build/parity-part4a/report.json'));
const photos = JSON.parse(read('assets/data/heritage_images.json'));
const admin = JSON.parse(read('assets/data/admin_review_preview.json'));
const log = name => read(`build/part4a-${name}.log`);
const unchanged = relative => hash(relative) === hash(path.join(backup, relative));
const result = {
  tests: Number(log('full-tests').match(/\+(\d+): All tests passed!/)?.[1] ?? 0),
  analysis: log('analyze').includes('No issues found!'),
  format: log('format').includes('(0 changed)'),
  localization: log('localization').trim(),
  prototypeMedia: log('media').includes('9 registered assets (3 cleared, 6 prototype-only)'),
  publicReleaseBlocked: log('media-release').includes('Release blocked: 6 prototype-only images remain.'),
  webBuild: log('web-build').includes('Built build'),
  debugApk: log('apk-final').includes('Built build'),
  androidIntegrationTests: Number(log('android-integration').match(/\+(\d+): All tests passed!/)?.[1] ?? 0),
  webSmoke: JSON.parse(read('build/part4a-web-smoke.json')),
  backupFiles: baseline.length,
  referenceFiles: references.length,
  changedReferences: references.filter(row => hash(path.resolve('..', row[1])) !== row[2]).map(row => row[1]),
  existingGoldens: goldens.length,
  changedExistingGoldens: goldens.filter(row => hash(row[1]) !== row[2]).map(row => row[1]),
  newGoldens: fs.readdirSync('test/goldens').filter(name => name.startsWith('part4a_') && name.endsWith('.png')).length,
  comparisonCases: comparisons.length,
  comparisonErrors: comparisons.flatMap(row => row.errors),
  comparisonWidths: [...new Set(comparisons.map(row => row.width))].sort((a, b) => a - b),
  comparisonLanguages: [...new Set(comparisons.map(row => row.locale))].sort(),
  photosUnchanged: Object.values(photos).filter(photo => unchanged(photo.assetPath)).length,
  citizenContentUnchanged: unchanged('assets/data/heritage_content.json'),
  mediaMetadataUnchanged: unchanged('assets/data/heritage_images.json'),
  illustrativeSamples: admin.samples.length,
  checklistItems: admin.checklist.length,
  exampleClassificationIntact: admin.samples.every(sample =>
    sample.purpose === 'ILLUSTRATIVE_WORKFLOW_ONLY' &&
    sample.dataStatus === 'NON_AUTHORITATIVE_PROTOTYPE' &&
    sample.location === 'Sylhet Pilot'),
};
fs.writeFileSync('build/part4a-verification.json', JSON.stringify(result, null, 2));
console.log(JSON.stringify(result, null, 2));

assert.equal(result.tests, 506);
assert.equal(result.androidIntegrationTests, 4);
for (const flag of ['analysis', 'format', 'prototypeMedia', 'publicReleaseBlocked', 'webBuild',
  'debugApk', 'citizenContentUnchanged', 'mediaMetadataUnchanged', 'exampleClassificationIntact']) {
  assert.equal(result[flag], true, flag);
}
assert.equal(result.localization.includes('1544 matched'), true);
assert.equal(result.webSmoke.passed, true);
assert.equal(result.webSmoke.bundleSha256.toUpperCase(), hash('build/web/main.dart.js'));
assert.deepEqual(result.webSmoke.errors, []);
assert.deepEqual(result.webSmoke.sent, []);
assert.deepEqual(result.webSmoke.remoteImages, []);
assert.equal(result.backupFiles, 255);
assert.equal(result.referenceFiles, 363);
assert.deepEqual(result.changedReferences, []);
assert.equal(result.existingGoldens, 124);
assert.deepEqual(result.changedExistingGoldens, []);
assert.equal(result.newGoldens, 42);
assert.equal(result.comparisonCases, 96);
assert.deepEqual(result.comparisonErrors, []);
assert.deepEqual(result.comparisonWidths, [390, 540, 820, 1280]);
assert.deepEqual(result.comparisonLanguages, ['bn', 'en']);
assert.equal(result.photosUnchanged, 9);
assert.equal(result.illustrativeSamples, 3);
assert.equal(result.checklistItems, 4);
