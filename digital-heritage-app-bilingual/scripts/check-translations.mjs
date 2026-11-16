import fs from 'node:fs';
import crypto from 'node:crypto';
import path from 'node:path';
import { remaining } from './remaining-messages.mjs';
const bn=JSON.parse(fs.readFileSync('src/lib/i18n/bn.json','utf8'));
const errors=[];
for (const message of remaining) errors.push(`Untranslated source message: ${message.en}`);
for(const [en,text] of Object.entries(bn)) {
  if(!text.trim()||!/[\u0980-\u09ff]/.test(text)) errors.push(`Missing Bangla: ${en}`);
  const keys=(en.match(/\{\d+\}/g)??[]).filter((key)=>!(en.includes('item{1}')||en.includes('draft{1}')||en.includes('record{1}'))||key!=='{1}');
  // Plural suffix placeholders may intentionally disappear in Bangla.
  for(const key of keys) if(!text.includes(key)) errors.push(`Missing placeholder ${key}: ${en}`);
}
const sourceRoot=path.resolve('../digital-heritage-app');
const manifest=fs.readFileSync('original-copy-manifest.csv','utf8').replace(/^\ufeff/,'').trim().split(/\r?\n/).slice(1);
for(const line of manifest) {
  const fields=line.match(/^"([^"]+)","([A-Fa-f0-9]+)","(\d+)"$/);
  if(!fields) {errors.push(`Invalid baseline row: ${line}`);continue;}
  const [relative,expected]=fields.slice(1);
  const original=path.join(sourceRoot,relative);
  const actual=crypto.createHash('sha256').update(fs.readFileSync(original)).digest('hex').toUpperCase();
  if(actual!==expected) errors.push(`Original changed: ${relative}`);
  if(relative.startsWith('public\\')||relative.startsWith('public/')) {
    const copy=crypto.createHash('sha256').update(fs.readFileSync(relative)).digest('hex').toUpperCase();
    if(copy!==expected) errors.push(`Copied asset changed: ${relative}`);
  }
}
if(errors.length) {console.error(errors.join('\n'));process.exitCode=1;}
else console.log(`PASS: ${Object.keys(bn).length} Bangla entries; ${manifest.length} original files unchanged; copied assets unchanged.`);
