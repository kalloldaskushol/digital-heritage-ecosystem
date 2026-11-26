// Presentation-only translations; never rewrite heritage or user-entered text.
import fs from 'node:fs';
import crypto from 'node:crypto';
const referencePath=['../digital-heritage-app-bilingual/src/lib/i18n/bn.json','../digital-heritage-app/src/lib/i18n/bn.json'].find(fs.existsSync);
const reference=referencePath?JSON.parse(fs.readFileSync(referencePath,'utf8')):{};
const own={
  'Submit for Review':'পর্যালোচনার জন্য জমা দিন',
  'Resubmit for Review':'পর্যালোচনার জন্য আবার জমা দিন',
  'Community contributions remain unverified. Saving, submitting or Admin approval does not automatically verify or publish a heritage record.':'কমিউনিটির অবদান এখনো যাচাই করা হয়নি। সংরক্ষণ, জমা দেওয়া বা অ্যাডমিনের অনুমোদন কোনো ঐতিহ্য রেকর্ডকে স্বয়ংক্রিয়ভাবে যাচাই বা প্রকাশ করে না।',
  'GPS is not enabled':'জিপিএস চালু করা হয়নি',
  'Choose an account pilot location below':'নিচে অ্যাকাউন্টের পাইলট এলাকা নির্বাচন করুন',
  'View account contributions and continue your drafts.':'অ্যাকাউন্টের অবদান দেখুন এবং খসড়া সম্পাদনা চালিয়ে যান।',
  'Follow account submissions and citizen-visible Admin feedback.':'অ্যাকাউন্টে জমা দেওয়া অবদান ও নাগরিকের জন্য অ্যাডমিনের মতামত দেখুন।',
  'Offline drafts and saved heritage stay on this device. Account contributions sync only through explicit account actions.':'অফলাইন খসড়া ও সংরক্ষিত ঐতিহ্য এই ডিভাইসেই থাকে। অ্যাকাউন্টের কাজগুলো আলাদাভাবে করলেই শুধু অবদান সমন্বিত হয়।',
  'Account pilot location':'অ্যাকাউন্টের পাইলট এলাকা',
  'Choose an enabled pilot location':'সক্রিয় পাইলট এলাকা নির্বাচন করুন',
  'Historical context (optional)':'ঐতিহাসিক প্রেক্ষাপট (ঐচ্ছিক)',
  'Save account draft':'অ্যাকাউন্টে খসড়া সংরক্ষণ করুন',
  'Retry account connection':'অ্যাকাউন্ট সংযোগ আবার চেষ্টা করুন',
  'Retry pending request':'অসম্পূর্ণ অনুরোধ আবার চেষ্টা করুন',
  'Submit contribution for review?':'অবদানটি পর্যালোচনার জন্য জমা দেবেন?',
  'Only the saved text and explicitly uploaded private evidence will be sent for review. This does not verify or publish a heritage record.':'শুধু সংরক্ষিত লেখা ও আলাদাভাবে আপলোড করা ব্যক্তিগত প্রমাণ পর্যালোচনায় পাঠানো হবে। এতে কোনো ঐতিহ্য রেকর্ড যাচাই বা প্রকাশ করা হয় না।',
  'Account changed':'অ্যাকাউন্ট পরিবর্তিত হয়েছে',
  'Account contribution content is hidden. Sign in to the original account or reopen Add Heritage.':'অ্যাকাউন্টের অবদানের তথ্য লুকানো হয়েছে। আগের অ্যাকাউন্টে প্রবেশ করুন অথবা ঐতিহ্য যোগ করার পাতা আবার খুলুন।',
  'Account draft':'অ্যাকাউন্টের খসড়া',
  'Play private audio':'ব্যক্তিগত অডিও শুনুন',
  'Pause private audio':'ব্যক্তিগত অডিও বিরতি দিন',
  'The private audio could not be played on this device.':'এই ডিভাইসে ব্যক্তিগত অডিও চালানো যায়নি।',
  'The private file could not be displayed.':'ব্যক্তিগত ফাইলটি দেখানো যায়নি।',
};
const sources=new Set(Object.keys(own));
for(const path of ['lib/features/add/account_contribution_panel.dart','lib/features/workspace/account_contributions.dart','lib/features/workspace/private_audio_controls.dart']){
  for(const match of fs.readFileSync(path,'utf8').matchAll(/'([^'\n]+)'/g)){
    const text=match[1];
    if(/^[A-Z]/.test(text)&&(/\s[a-zA-Z]/.test(text)||text.includes('…'))) sources.add(text);
  }
}
const enPath='lib/l10n/app_en.arb',bnPath='lib/l10n/app_bn.arb';
const en=JSON.parse(fs.readFileSync(enPath,'utf8')),bn=JSON.parse(fs.readFileSync(bnPath,'utf8'));
const known=new Set(Object.values(en));
const missing=[...sources].filter(source=>!known.has(source)&&!own[source]&&!reference[source]);
if(missing.length)throw new Error('Missing Bangla wording:\n'+missing.join('\n'));
let catalog=fs.readFileSync('lib/l10n/catalog.g.dart','utf8');
const entries=[];
for(const source of sources){
  if(known.has(source))continue;
  const key='m'+crypto.createHash('sha1').update(source).digest('hex').slice(0,12);
  en[key]=source;bn[key]=own[source]??reference[source];
  entries.push(`  ${JSON.stringify(source).replaceAll('$','\\$')}: (l) => l.${key},`);
}
if(entries.length)catalog=catalog.replace('};\nfinal catalogPatterns',`${entries.join('\n')}\n};\nfinal catalogPatterns`);
fs.writeFileSync(enPath,JSON.stringify(en,null,2)+'\n');
fs.writeFileSync(bnPath,JSON.stringify(bn,null,2)+'\n');
fs.writeFileSync('lib/l10n/catalog.g.dart',catalog);
console.log(`Contribution wording: ${sources.size} entries checked, ${entries.length} added.`);
