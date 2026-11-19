// Source snapshot and read-only reference hashes before Part 4C edits.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import assert from 'node:assert/strict';
const root=path.resolve('..');
const source=path.join(root,'digital-heritage-flutter');
const backup=path.join(root,'digital-heritage-flutter-backup-part4c-20261119');
assert(!fs.existsSync(backup),'Refusing to overwrite an existing backup.');
const skip=new Set(['.git','node_modules','.next','.dart_tool','.gradle','.kotlin','.idea','.vscode','build','coverage','out','playwright-report','test-results','failures','.pub-cache','.pub']);
const hash=file=>crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex').toUpperCase();
function walk(dir) { return fs.readdirSync(dir,{withFileTypes:true}).flatMap(item=>{
  const file=path.join(dir,item.name);
  assert(!item.isSymbolicLink(),'Unexpected symlink: '+file);
  if(item.isDirectory())return skip.has(item.name)?[]:walk(file);
  return item.isFile()&&!/\.(?:log|tsbuildinfo|iml|apk|aab)$/.test(item.name)&&!['local.properties','.flutter-plugins-dependencies','gradlew','gradlew.bat','gradle-wrapper.jar'].includes(item.name)?[file]:[];
}); }
const manifest=walk(source).map(file=>{
  const relative=path.relative(source,file),target=path.join(backup,relative);
  fs.mkdirSync(path.dirname(target),{recursive:true});fs.copyFileSync(file,target);
  assert.equal(hash(file),hash(target));return [relative,hash(file)];
});
const references=['digital-heritage-app','digital-heritage-app-bilingual'].flatMap(project=>walk(path.join(root,project)).map(file=>[path.relative(root,file),hash(file)]));
const csv=rows=>'"Path","SHA256"\n'+rows.map(([p,h])=>`"${p}","${h}"`).join('\n')+'\n';
fs.writeFileSync(path.join(backup,'backup-manifest.csv'),csv(manifest));
fs.writeFileSync(path.join(backup,'next-reference-manifest.csv'),csv(references));
console.log(JSON.stringify({backup,files:manifest.length,references:references.length}));
