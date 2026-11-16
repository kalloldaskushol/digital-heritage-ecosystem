import fs from 'node:fs';
const catalog=JSON.parse(fs.readFileSync('.localization/source-catalog.json','utf8'));
const bn=JSON.parse(fs.readFileSync('src/lib/i18n/bn.json','utf8'));
export const isPreserved = (key) => /^(?:--|\[|\d|%|PROTO|CC |ChIJ|Arrow|End$|Escape$|Tab$|use client$|audio\/|auth-|edit-section-|feedback-|h-full|block |pb-|relative h-|status-|upazila-|translate-|digital-heritage:|focus-visible|IMG_)/.test(key)
  || /^(?:-translate|activity-\{|administrator-\{|local-\{|media-\{|min-w-|mt-|next\/|new-tag-pillar-note|publication-visibility-note|name@example\.com$|Language \/$)/.test(key)
  || /^\{0\}(?: (?:appearance-none pr-9|font-bangla|min-w-0 outline-none|outline-none|space-y-[34](?: \{1\})?)|-(?:bangla(?:-note)?|description(?:-note)?|error|name(?:-error|-note(?:\{1\})?)?|panel|tab)|\?preview=samples|pilot-scope-guidance)$/.test(key)
  || ['Keane Bridge structural study — IABSE-JSCE conference','Mazar — Banglapedia','Moulvibazar District Development Plan — Government portal','Muharram at Prithimpasha — Beautiful Bangladesh','Symbols of Sylhet — Prothom Alo'].includes(key)
  || /(?:— (?:Department|The |Moulvibazar|Sylhet|Jugantor|Bangladesh|District|Archaeological)|Google Maps listing|CC BY|creator not stated|Unknown creator)/.test(key)
  || /^(?:Shafqat Rabbi|Samsun Nahar|Gopal Mishty Ghor —|Irabati Panthashala \| Places Vault|Tourist attraction:|The Daily Star —|Choose your language|Close \/|English$|Enable JavaScript|Digital Heritage Ecosystem emblem \/)/.test(key);
const remaining=catalog.filter(({en,sources})=>!bn[en]&&!isPreserved(en)&&!sources.every(source=>source.endsWith('language-provider.tsx')));
const start=Number(process.argv[2]??0),count=Number(process.argv[3]??1000);
if(process.argv[1]?.endsWith('remaining-messages.mjs')) {
  console.log(`Remaining ${remaining.length}`);
  console.log(remaining.slice(start,start+count).map(x=>x.en).join('\n'));
}
export { remaining };
