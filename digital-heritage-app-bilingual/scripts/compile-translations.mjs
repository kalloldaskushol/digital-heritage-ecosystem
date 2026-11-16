import fs from 'node:fs';
import path from 'node:path';
if (path.basename(process.cwd()) !== 'digital-heritage-app-bilingual') throw new Error('Bilingual copy only.');
const result = {};
for (const line of fs.readFileSync('.localization/bn.tsv','utf8').split(/\r?\n/)) {
  if (!line.trim()) continue;
  const fields = line.split('\t');
  if (fields.length !== 2 || !fields[0] || !fields[1]) throw new Error(`Malformed translation: ${line}`);
  if (result[fields[0]] && result[fields[0]] !== fields[1]) throw new Error(`Conflicting translation: ${fields[0]}`);
  result[fields[0]] = fields[1];
}
fs.mkdirSync('src/lib/i18n',{recursive:true});
fs.writeFileSync('src/lib/i18n/bn.json',JSON.stringify(result,null,2)+'\n');
console.log(`Compiled ${Object.keys(result).length} Bangla translations.`);
