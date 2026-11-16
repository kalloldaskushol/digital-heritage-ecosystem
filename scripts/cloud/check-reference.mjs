import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';
import {fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../..');
const snapshot=JSON.parse(fs.readFileSync(path.join(root,'source-snapshot.json'),'utf8'));
const initial=process.argv.includes('--initial');
const files=snapshot.files.filter(file=>initial||file.path.startsWith('digital-heritage-app-bilingual/'));
assert(files.length>0,'Missing protected source manifest');
for(const file of files){
  const target=path.resolve(root,file.path);
  assert(target.startsWith(root+path.sep),'Invalid manifest path');
  const digest=crypto.createHash('sha256').update(fs.readFileSync(target)).digest('hex');
  assert.equal(digest,file.sha256,`Protected file changed: ${file.path}`);
}
console.log(`${initial?'Initial source copy':'Frozen Next.js reference'} verified: ${files.length} unchanged files.`);
