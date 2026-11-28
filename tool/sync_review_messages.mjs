// Reuse approved reference wording. Only new presentation messages are added;
// local/user content, roles, IDs and existing translations are never rewritten.
import fs from 'node:fs';
import crypto from 'node:crypto';
const referencePath=['../digital-heritage-app-bilingual/src/lib/i18n/bn.json','../digital-heritage-app/src/lib/i18n/bn.json'].find(fs.existsSync);
const reference=referencePath?JSON.parse(fs.readFileSync(referencePath,'utf8')):{};
const own={
  'Registered heritage records':'নিবন্ধিত ঐতিহ্য রেকর্ড',
  'Pending submissions':'সিদ্ধান্তের অপেক্ষায় থাকা জমা',
  'Live dashboard totals':'ড্যাশবোর্ডের বর্তমান মোট সংখ্যা',
  'Totals cover your authorized areas, not just the current queue page. Registered records include unpublished candidates.':'মোট সংখ্যায় আপনার অনুমোদিত এলাকার সব তথ্য ধরা হয়, শুধু তালিকার বর্তমান পৃষ্ঠা নয়। নিবন্ধিত রেকর্ডের মধ্যে অপ্রকাশিত প্রার্থী রেকর্ডও রয়েছে।',
  'Loading dashboard totals…':'ড্যাশবোর্ডের মোট সংখ্যা লোড হচ্ছে…',
  'Dashboard totals could not be confirmed. Refresh totals or check account access. No zero has been assumed.':'ড্যাশবোর্ডের মোট সংখ্যা নিশ্চিত করা যায়নি। সংখ্যা আবার লোড করুন অথবা অ্যাকাউন্টের প্রবেশাধিকার পরীক্ষা করুন। কোনো সংখ্যা শূন্য ধরে নেওয়া হয়নি।',
  'No permission assigned for this total.':'এই মোট সংখ্যা দেখার অনুমতি দেওয়া হয়নি।',
  'Refresh totals':'মোট সংখ্যা আবার লোড করুন',
  'Review, record maintenance and live totals use server-assigned permissions. Other Super Admin tools remain previews.':'পর্যালোচনা, রেকর্ড রক্ষণাবেক্ষণ ও বর্তমান মোট সংখ্যায় সার্ভারের নির্ধারিত অনুমতি ব্যবহার করা হয়। সুপার অ্যাডমিনের অন্য সরঞ্জাম এখনো নমুনা প্রদর্শন।',
  'Open Account Records':'অ্যাকাউন্ট রেকর্ড খুলুন',
  'Account records':'অ্যাকাউন্ট রেকর্ড',
  'Record changes are sent only after explicit confirmation. Verification and publication remain separate.':'স্পষ্ট নিশ্চিতকরণের পরই শুধু রেকর্ডের পরিবর্তন পাঠানো হয়। যাচাই ও প্রকাশ আলাদা বিষয়।',
  'Access is checked on the server. Record maintenance requires separate permission; some tools remain previews.':'সার্ভারে প্রবেশাধিকার পরীক্ষা করা হয়। রেকর্ড রক্ষণাবেক্ষণে আলাদা অনুমতি লাগে; কিছু সরঞ্জাম এখনো নমুনা প্রদর্শন।',
  'Review and record maintenance use separate server-assigned permissions. Super Admin tools and dashboard totals remain previews.':'পর্যালোচনা ও রেকর্ড রক্ষণাবেক্ষণে সার্ভারে নির্ধারিত আলাদা অনুমতি ব্যবহার করা হয়। সুপার অ্যাডমিন সরঞ্জাম ও ড্যাশবোর্ডের মোট সংখ্যা এখনো নমুনা প্রদর্শন।',
  'Account review':'অ্যাকাউন্ট পর্যালোচনা',
  'Previous':'আগের পৃষ্ঠা',
  'Next':'পরের পৃষ্ঠা',
  'Version':'সংস্করণ',
  'Review access is checked on the server. Other workspace tools remain previews.':'সার্ভারে পর্যালোচনার অনুমতি পরীক্ষা করা হয়। কর্মক্ষেত্রের অন্য সরঞ্জাম এখনো নমুনা প্রদর্শন।',
  'Review actions are sent only after your explicit confirmation. Verification and publication remain separate.':'আপনার স্পষ্ট নিশ্চিতকরণের পরই শুধু পর্যালোচনার সিদ্ধান্ত পাঠানো হয়। যাচাই ও প্রকাশ আলাদা বিষয়।',
  'Account review is connected':'অ্যাকাউন্টের পর্যালোচনা সেবা সংযুক্ত হয়েছে',
  'The Review Queue uses your account and server-assigned permissions. Other administrative tools and dashboard totals remain previews.':'পর্যালোচনা তালিকায় আপনার অ্যাকাউন্ট ও সার্ভারে নির্ধারিত অনুমতি ব্যবহার করা হয়। অন্য প্রশাসনিক সরঞ্জাম ও ড্যাশবোর্ডের মোট সংখ্যা এখনো নমুনা প্রদর্শন।',
  'Scope and review access are checked by the server for each request. No area or total is inferred from your role label.':'প্রতিটি অনুরোধে সার্ভার এলাকা ও পর্যালোচনার অনুমতি পরীক্ষা করে। শুধু ভূমিকার নাম থেকে কোনো এলাকা বা মোট সংখ্যা ধরে নেওয়া হয় না।',
  'View dashboard preview':'ড্যাশবোর্ডের নমুনা দেখুন',
  'Pilot location names are unavailable. Area identifiers are shown instead.':'পাইলট এলাকার নাম এখন পাওয়া যাচ্ছে না। পরিবর্তে এলাকার শনাক্তকারী দেখানো হচ্ছে।',
  'The private evidence did not pass file checks. No file was opened.':'ব্যক্তিগত প্রমাণের ফাইল পরীক্ষায় সমস্যা পাওয়া গেছে। কোনো ফাইল খোলা হয়নি।',
  'You are reviewing the last explicitly submitted snapshot.':'আপনি সর্বশেষ স্পষ্টভাবে জমা দেওয়া তথ্যের সংরক্ষিত সংস্করণ পর্যালোচনা করছেন।',
  'Unfinished citizen corrections are private until resubmitted.':'আবার জমা দেওয়ার আগে নাগরিকের অসম্পূর্ণ সংশোধন ব্যক্তিগত থাকে।',
  'Admin Workspace':'অ্যাডমিন কর্মক্ষেত্র',
  'Open the account review workspace. The server checks your assigned permissions.':'অ্যাকাউন্টের পর্যালোচনা কর্মক্ষেত্র খুলুন। সার্ভার আপনার নির্ধারিত অনুমতি পরীক্ষা করে।',
};
const sources=new Set([...Object.keys(own),'Begin Review','Approve Contribution','Request Changes','Reject Contribution',
  'Revision','Description','Record title','Bangla title','Historical context','Visiting hours','Site conditions','Visitor etiquette','View revision']);
for(const path of ['lib/features/admin/connected_review_widgets.dart','lib/features/admin/connected_review_queue_screen.dart','lib/features/admin/connected_submission_review_screen.dart',
  'lib/features/admin/connected_record_widgets.dart','lib/features/admin/connected_records_screen.dart','lib/features/admin/connected_record_screen.dart',
  'lib/features/admin/connected_admin_counts.dart']){
  for(const match of fs.readFileSync(path,'utf8').matchAll(/'((?:\\.|[^'\n\\])*)'/g)){
    const text=match[1].replace(/\\'/g,"'").replace(/\\\\/g,'\\');
    if(/^[A-Z]/.test(text)&&(/\s[A-Za-z]/.test(text)||text.includes('…')))sources.add(text);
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
console.log(`Review wording: ${sources.size} entries checked, ${entries.length} added.`);
