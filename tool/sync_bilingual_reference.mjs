// Deterministic, one-way import. Next.js references are never written.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { createRequire } from 'node:module';
const root = process.cwd();
if (path.basename(root) !== 'digital-heritage-flutter') throw Error('Run inside the Flutter project.');
const reference = path.resolve('../digital-heritage-app-bilingual');
const requireReference = createRequire(path.join(reference,'package.json'));
const ts = requireReference('typescript');
const cache = new Map();
function readModule(filename) {
  if(cache.has(filename)) return cache.get(filename);
  if(filename.endsWith('.json')) return JSON.parse(fs.readFileSync(filename,'utf8'));
  const module={exports:{}}; cache.set(filename,module.exports);
  const source=ts.transpileModule(fs.readFileSync(filename,'utf8'),{compilerOptions:{module:ts.ModuleKind.CommonJS,target:ts.ScriptTarget.ES2022,esModuleInterop:true}}).outputText;
  const requireLocal=(name)=>{
    if(!name.startsWith('@/')&&!name.startsWith('./')&&!name.startsWith('../'))throw Error(`Unexpected fixture import: ${name}`);
    let target=name.startsWith('@/')?path.join(reference,'src',name.slice(2)):path.resolve(path.dirname(filename),name);
    if(!target.startsWith(path.join(reference,'src')+path.sep))throw Error('Fixture import escaped the read-only source tree.');
    if(!path.extname(target))target+='.ts';
    return readModule(target);
  };
  new Function('require','module','exports',source)(requireLocal,module,module.exports);
  return module.exports;
}
const data=readModule(path.join(reference,'src/lib/heritage-data.ts'));
const photos=JSON.parse(fs.readFileSync(path.join(reference,'src/lib/heritage-images.json'),'utf8'));
const imageFile='assets/data/heritage_images.json';
const existing=JSON.parse(fs.readFileSync(imageFile,'utf8'));
const imageId=(image)=>Object.keys(photos).find(key=>photos[key].src===image.src)??(()=>{throw Error('Unregistered photograph');})();
const imageRecords=Object.fromEntries(Object.entries(photos).map(([id,image])=>{
  const assetPath=existing[id].assetPath;
  const sourcePath=path.join(reference,'public',decodeURIComponent(image.src.split('?')[0]));
  if(!sourcePath.startsWith(path.join(reference,'public','images')))throw Error('Unsafe image path');
  fs.copyFileSync(sourcePath,assetPath);
  const {src,...metadata}=image;
  return [id,{assetPath,...metadata}];
}));
fs.writeFileSync(imageFile,JSON.stringify(imageRecords,null,2)+'\n');
const normalizeRecord = ({image, connected, related, ...record}) => ({
  ...record, imageId: imageId(image),
  ...(connected ? {connected: connected.map(normalizeRecord)} : {}),
  ...(related ? {related: related.map(normalizeRecord)} : {}),
});
const monuments = [data.prithimpashaMonumentRecord, data.shahJalalMonumentRecord,
  data.aliAmjadKeaneBridgeRecord, data.irabatiPanthashalaRecord];
const content={
  dataStatus:data.demoDataStatus,locations:data.locationScopes,pillars:data.heritagePillars,nearby:data.nearbyRecords,
  highlights:data.highlightRecords.map(({media,...record})=>({...record,media:media.kind==='image'?{kind:'image',imageId:imageId(media.image),fit:media.fit??'cover'}:media})),
  places:data.placeVaultRecords.map(({image,...record})=>({...record,imageId:imageId(image)})),
  food: data.foodVaultRecords.map(normalizeRecord),
  culture: data.cultureVaultRecords.map(normalizeRecord),
  dossiers: Object.fromEntries([
    ...monuments.map(record => [record.id, {kind:'places', ...normalizeRecord(record)}]),
    ...data.foodVaultRecords.map(record => [record.id, {kind:'food', ...normalizeRecord(record)}]),
    [data.sylhetiDhamailRecord.id, {kind:'culture', ...normalizeRecord(data.sylhetiDhamailRecord)}],
  ]),
  contribution:{pillars:data.contributionPillars,locations:data.contributionLocations,defaultDraft:data.defaultContributionDraft},
};
fs.writeFileSync('assets/data/heritage_content.json',JSON.stringify(content,null,2)+'\n');
const queue=readModule(path.join(reference,'src/lib/review-queue-preview.ts'));
const review=readModule(path.join(reference,'src/lib/submission-review-preview.ts'));
fs.writeFileSync('assets/data/admin_review_preview.json',JSON.stringify({
  samples:queue.reviewQueueSamples, statuses:queue.reviewStatuses, checklist:review.reviewChecklist,
},null,2)+'\n');
const adminRecords=readModule(path.join(reference,'src/lib/admin-heritage-records.ts'));
fs.writeFileSync('assets/data/admin_heritage_records.json',JSON.stringify({
  records:adminRecords.adminHeritageRecords.map(normalizeRecord),
},null,2)+'\n');
const adminMedia=readModule(path.join(reference,'src/lib/admin-media-library.ts'));
fs.writeFileSync('assets/data/admin_media_library.json',JSON.stringify({
  records:adminMedia.adminMediaRecords.map(normalizeRecord),
},null,2)+'\n');
const verification=readModule(path.join(reference,'src/lib/verification-preview.ts'));
const publication=readModule(path.join(reference,'src/lib/publication-preview.ts'));
const tags=readModule(path.join(reference,'src/lib/tag-preview.ts'));
const activity=readModule(path.join(reference,'src/lib/activity-audit-preview.ts'));
const access=readModule(path.join(reference,'src/lib/super-admin-preview.ts'));
fs.writeFileSync('assets/data/administration_examples.json',JSON.stringify({
  checklist:verification.verificationChecklist, outcomes:verification.verificationOutcomes,
  visibility:publication.publicationVisibilityOptions, orderedRecordIds:verification.verificationRecords.map(r=>r.id),
  tags:tags.tagExamples, activity:activity.activityExamples,
  pilotAreas:access.pilotAreas, permissions:access.permissionChoices,
  requests:access.accessRequestExamples, administrators:access.administratorExamples,
},null,2)+'\n');
const bangla={...JSON.parse(fs.readFileSync(path.join(reference,'src/lib/i18n/bn.json'),'utf8')),...JSON.parse(fs.readFileSync('tool/flutter_messages_bn.json','utf8'))};
const en={'@@locale':'en'},bn={'@@locale':'bn'};
const dart=(value)=>JSON.stringify(value).replaceAll('$','\\$');
const staticEntries=[],dynamicEntries=[];
for(const [english,translation] of Object.entries(bangla).sort(([a],[b])=>a.localeCompare(b))) {
  const key='m'+crypto.createHash('sha1').update(english).digest('hex').slice(0,12);
  const indices=[...new Set((english.match(/\{\d+\}/g)??[]).map(v=>Number(v.slice(1,-1))))].sort((a,b)=>a-b);
  const convert=value=>value.replace(/\{(\d+)\}/g,'{arg$1}');
  en[key]=convert(english);bn[key]=convert(translation);
  if(indices.length) {
    en['@'+key]={placeholders:Object.fromEntries(indices.map(i=>['arg'+i,{type:'String'}]))};
    dynamicEntries.push(`  CatalogPattern(${dart(english)}, (l, a) => l.${key}(${indices.map(i=>`a[${indices.indexOf(i)}]`).join(', ')})),`);
  } else staticEntries.push(`  ${dart(english)}: (l) => l.${key},`);
}
// Stable typed accessors for Flutter-only citizen features. Reference import
// must not erase these additions or reintroduce duplicate catalog keys.
for(const [key,value] of Object.entries({
  ...JSON.parse(fs.readFileSync('tool/phase2_messages.json','utf8')),
  ...JSON.parse(fs.readFileSync('tool/phase3_messages.json','utf8')),
  ...JSON.parse(fs.readFileSync('tool/phase4_messages.json','utf8')),
})) {
  en[key]=value.en;bn[key]=value.bn;
  const prefix='  '+dart(value.en)+':';
  const existing=staticEntries.findIndex(entry=>entry.startsWith(prefix));
  const entry=`  ${dart(value.en)}: (l) => l.${key},`;
  if(existing<0)staticEntries.push(entry);else staticEntries[existing]=entry;
}
fs.writeFileSync('lib/l10n/app_en.arb',JSON.stringify(en,null,2)+'\n');
fs.writeFileSync('lib/l10n/app_bn.arb',JSON.stringify(bn,null,2)+'\n');
fs.writeFileSync('lib/l10n/catalog.g.dart',`// GENERATED by tool/sync_bilingual_reference.mjs.\nimport 'generated/app_localizations.dart';\nclass CatalogPattern {\n  CatalogPattern(this.source, this.render);\n  final String source;\n  final String Function(AppLocalizations, List<String>) render;\n}\nfinal catalogMessages = <String, String Function(AppLocalizations)>{\n${staticEntries.join('\n')}\n};\nfinal catalogPatterns = <CatalogPattern>[\n${dynamicEntries.join('\n')}\n];\n`);
console.log(`Imported ${content.places.length} places, ${Object.keys(imageRecords).length} photographs, and ${Object.keys(bangla).length} bilingual messages.`);
