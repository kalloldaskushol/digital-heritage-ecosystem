import fs from 'node:fs';
import crypto from 'node:crypto';
import path from 'node:path';

const read = file => {
  const bytes = fs.readFileSync(file);
  return bytes.toString(bytes[0] === 255 ? 'utf16le' : 'utf8').replace(/^\uFEFF/, '');
};
const cases = JSON.parse(read('build/parity/report.json'));
const result = {
  unitWidgetGoldenTests: 110,
  allTestsPassed: read('build/all-tests-final.log').includes('+110: All tests passed!'),
  analysis: read('build/analyze-final.log').includes('No issues found!'),
  format: read('build/format-final.log').includes('(0 changed)'),
  localizations: read('build/localization-final.log').trim(),
  prototypeRights: read('build/media-prototype.log').includes('Media rights check passed'),
  releaseBlocked: read('build/media-release.log').includes('Release blocked: 6 prototype-only images remain.'),
  webBuild: read('build/web-build-final.log').includes('Built build'),
  apkBuild: read('build/apk-final.log').includes('Built build'),
  androidIntegration: read('build/android-integration-final.log').includes('All tests passed!'),
  webSmoke: JSON.parse(read('build/web-smoke.json')),
  comparisonCases: cases.length,
  comparisonPageErrors: cases.flatMap(item => item.errors).length,
  nativeColdOpening: read('build/native-opening.xml').includes('Choose your language'),
  nativeReportDeepLink: read('build/native-report.xml').includes('Report Heritage'),
  nativeFilePickerOpened: read('build/native-picker.xml').includes('com.google.android.documentsui'),
  nativeFilePickerReturnedToApp: read('build/native-picker-cancelled.xml').includes('com.digitalheritage.app'),
};
const rows = read('../digital-heritage-flutter-backup-20261103-213134/next-reference-manifest.csv')
  .split(/\r?\n/).slice(1).filter(Boolean)
  .map(line => line.match(/^"(.*)","([A-F0-9]+)"$/)).filter(Boolean);
result.referenceFiles = rows.length;
result.referenceChanges = rows.filter(row => crypto.createHash('sha256')
  .update(fs.readFileSync(path.resolve('..', row[1]))).digest('hex').toUpperCase() !== row[2])
  .map(row => row[1]);
const media = JSON.parse(read('assets/data/heritage_images.json'));
const source = JSON.parse(read('../digital-heritage-app-bilingual/src/lib/heritage-images.json'));
result.identicalReferencePhotographs = Object.entries(media).filter(([id, image]) =>
  fs.readFileSync(image.assetPath).equals(fs.readFileSync(path.resolve(
    '../digital-heritage-app-bilingual/public',
    decodeURIComponent(source[id].src.split('?')[0]).replace(/^\//, ''),
  )))).length;
fs.writeFileSync('build/part1-verification.json', JSON.stringify(result, null, 2));
console.log(JSON.stringify(result, null, 2));
if (!result.allTestsPassed || !result.analysis || !result.format ||
    !result.prototypeRights || !result.releaseBlocked || !result.webBuild ||
    !result.apkBuild || !result.androidIntegration || !result.webSmoke.passed ||
    result.referenceChanges.length || result.identicalReferencePhotographs !== 9 ||
    result.comparisonPageErrors || result.comparisonCases !== 80) process.exitCode = 1;
