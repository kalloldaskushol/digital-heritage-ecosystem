// Bring only the account/presentation wording into the existing typed catalog.
// Heritage fixtures, media and local draft formats are deliberately not regenerated.
import fs from 'node:fs';
import crypto from 'node:crypto';
const referencePath = ['../digital-heritage-app-bilingual/src/lib/i18n/bn.json', '../digital-heritage-app/src/lib/i18n/bn.json'].find(fs.existsSync);
if (!referencePath) throw new Error('The bilingual Next.js reference is unavailable.');
const reference = JSON.parse(fs.readFileSync(referencePath, 'utf8'));
const own = {
  'Contributions & evidence': 'অবদান ও প্রমাণ',
  'Offline drafts and selected files stay on this device. Example text and attachments are illustrative. Replace them with your own contribution before review.': 'অফলাইন খসড়া ও নির্বাচিত ফাইল এই ডিভাইসেই থাকে। নমুনা লেখা ও সংযুক্তি উদাহরণ হিসেবে দেওয়া। পর্যালোচনার আগে আপনার নিজের অবদানের তথ্য দিন।',
  'Check your email': 'আপনার ইমেইল দেখুন',
};
const messages = ['Secure account access', 'Sign in or create your citizen account.',
  'Signing in does not upload local drafts, sync saved heritage, or grant administrative access.',
  'Browse heritage and keep local drafts without signing in, or connect your citizen account.',
  'Account access does not upload drafts or grant administrative permissions.', 'Signed in',
  'Not signed in', 'Account access unavailable', 'Checking account connection…',
  'Enter your account details to continue.', 'Email confirmation is required before signing in.',
  'Your password is never saved in browser storage.', 'Sylhet pilot account', 'Your full name',
  'Your password', 'Place type', 'Heritage', 'Tourism', 'Show password', 'Hide password', 'Please wait…',
  ...Object.keys(own)];
const enPath = 'lib/l10n/app_en.arb', bnPath = 'lib/l10n/app_bn.arb';
const english = JSON.parse(fs.readFileSync(enPath, 'utf8'));
const bangla = JSON.parse(fs.readFileSync(bnPath, 'utf8'));
let catalog = fs.readFileSync('lib/l10n/catalog.g.dart', 'utf8');
const entries = [];
for (const source of messages) {
  const translation = own[source] ?? reference[source];
  if (!translation) throw new Error(`Missing reference translation: ${source}`);
  const key = 'm' + crypto.createHash('sha1').update(source).digest('hex').slice(0, 12);
  english[key] = source; bangla[key] = translation;
  const literal = JSON.stringify(source).replaceAll('$', '\\$');
  if (!catalog.includes(`l.${key}`)) entries.push(`  ${literal}: (l) => l.${key},`);
}
if (entries.length) catalog = catalog.replace('};\nfinal catalogPatterns', `${entries.join('\n')}\n};\nfinal catalogPatterns`);
fs.writeFileSync(enPath, JSON.stringify(english, null, 2) + '\n');
fs.writeFileSync(bnPath, JSON.stringify(bangla, null, 2) + '\n');
fs.writeFileSync('lib/l10n/catalog.g.dart', catalog);
console.log(`Account/UI wording synced: ${messages.length} reviewed entries.`);
