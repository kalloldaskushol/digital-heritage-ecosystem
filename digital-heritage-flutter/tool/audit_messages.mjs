import fs from 'node:fs';
import path from 'node:path';
const walk=dir=>fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(path.join(dir,e.name)):[path.join(dir,e.name)]);
const known=new Set(Object.values(JSON.parse(fs.readFileSync('lib/l10n/app_en.arb','utf8'))).filter(x=>typeof x==='string'));
const missing=new Set();
for(const file of walk('lib/features').filter(f=>f.endsWith('.dart')&&!f.endsWith('reference_icon.dart'))) {
 const source=fs.readFileSync(file,'utf8');
 for(const [,raw] of source.matchAll(/'((?:\\.|[^'\\\r\n])*)'/g)) {
   const text=raw.replaceAll('\\n','\n');
   if(!/[A-Za-z]/.test(text)||!(/[A-Z]/.test(text)||text.includes(' '))||/^(?:http|\.\.|\/|assets\/|package:|\$|#|0x)/.test(text)||text.includes('${')||known.has(text))continue;
   if(/^(?:[\d.]+|CC BY|IMG_|Noto|JetBrains|PlusJakarta)/.test(text))continue;
   missing.add(text);
 }
}
console.log([...missing].sort().join('\n'));
