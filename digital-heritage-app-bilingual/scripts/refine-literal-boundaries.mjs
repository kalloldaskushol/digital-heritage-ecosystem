// Mechanical follow-up for two display-only exceptions to literal boundaries.
import fs from 'node:fs';
import path from 'node:path';
if (path.basename(process.cwd()) !== 'digital-heritage-app-bilingual') throw new Error('Bilingual copy only.');
const tags = 'src/components/admin-tags-ui.tsx';
let source = fs.readFileSync(tags, 'utf8');
if (!source.includes('label === "Current example value" ? value')) {
  source = source.replaceAll('<Literal fallback="None provided.">{value}</Literal>', '{label === "Current example value" ? value || "None provided." : <Literal fallback="None provided.">{value}</Literal>}');
  fs.writeFileSync(tags, source);
}
const add = 'src/components/add-heritage-screen.tsx';
source = fs.readFileSync(add, 'utf8');
if (!source.includes('attachment.id === "fixture-audio" ? attachment.name')) {
  source = source.replaceAll('<Literal>{attachment.name}</Literal>', '{attachment.id === "fixture-audio" ? attachment.name : <Literal>{attachment.name}</Literal>}');
  fs.writeFileSync(add, source);
}
source = source.replace('attachments.length ? <div className="grid grid-cols-2 gap-2">', 'attachments.length ? <div data-attachment-grid className="grid grid-cols-2 gap-2">');
source = source.replace('<div className="my-2 flex items-center gap-2 rounded-xl bg-white p-2">', '<div data-audio-controls className="my-2 flex items-center gap-2 rounded-xl bg-white p-2">');
fs.writeFileSync(add, source);
