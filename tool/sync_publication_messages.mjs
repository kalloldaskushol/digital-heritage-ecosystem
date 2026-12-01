// Mechanical ARB/catalog generation from the reviewed local wording source.
import fs from 'node:fs';
import crypto from 'node:crypto';
const wording=JSON.parse(fs.readFileSync('tool/publication_messages.json','utf8'));
const enPath='lib/l10n/app_en.arb',bnPath='lib/l10n/app_bn.arb';
const en=JSON.parse(fs.readFileSync(enPath,'utf8')),bn=JSON.parse(fs.readFileSync(bnPath,'utf8'));
const known=new Set(Object.values(en)),entries=[];
for(const [source,translation] of Object.entries(wording)){
  if(known.has(source))continue;
  const key='pub'+crypto.createHash('sha1').update(source).digest('hex').slice(0,12);
  en[key]=source;bn[key]=translation;
  entries.push(`  ${JSON.stringify(source)}: (l) => l.${key},`);
}
let catalog=fs.readFileSync('lib/l10n/catalog.g.dart','utf8');
if(entries.length)catalog=catalog.replace('final catalogMessages = <String, String Function(AppLocalizations)>{',
  'final catalogMessages = <String, String Function(AppLocalizations)>{\n'+entries.join('\n'));
fs.writeFileSync(enPath,JSON.stringify(en,null,2)+'\n');fs.writeFileSync(bnPath,JSON.stringify(bn,null,2)+'\n');
fs.writeFileSync('lib/l10n/catalog.g.dart',catalog);
console.log(`${entries.length} publication/certificate messages added.`);
