import fs from 'node:fs';
import path from 'node:path';
if(path.basename(process.cwd())!=='digital-heritage-flutter')throw Error('Flutter project only');
const file='lib/features/add/add_screen.dart';
let s=fs.readFileSync(file,'utf8');
if(!s.includes("data/evidence_picker.dart")) {
  s=s.replace("import 'package:file_selector/file_selector.dart';", "import 'dart:typed_data';\nimport '../../data/evidence_picker.dart';");
  s=s.replace('List<XFile> _attachments = <XFile>[];', 'List<FieldAttachment> _attachments = [...initialFieldAttachments];');
  s=s.replace(/    final accepted = kind == 'image'[\s\S]*?    try \{\s*final files = await openFiles\(acceptedTypeGroups: <XTypeGroup>\[accepted\]\);/, "    try {\n      final files = await ref.read(evidencePickerProvider)(kind);");
  s=s.replaceAll('<XFile>[','<FieldAttachment>[').replace('final List<XFile> attachments;', 'final List<FieldAttachment> attachments;');
  s=s.replace('...files.take(3 - _attachments.length),', "...files.take(3 - _attachments.length).map((file) => FieldAttachment.file(file, audio: kind == 'audio')),");
  s=s.replace(/  bool _isAudio\(XFile file\)[\s\S]*?\.any\([\s\S]*?;\r?\n/, '');
  s=s.replace('final audio = _isAudio(file);', 'final audio = file.audio;');
  s=s.replace(/: HeritageAssetImage\(\s*image: previewImage,\s*fit: BoxFit.cover,\s*\)/, `: file.assetPath != null
      ? Image.asset(file.assetPath!, fit: BoxFit.cover, semanticLabel: localize(context, 'Attached field evidence preview'))
      : FutureBuilder<Uint8List>(future: file.bytes, builder: (context, snapshot) => snapshot.hasData
        ? Image.memory(snapshot.data!, fit: BoxFit.cover, semanticLabel: localize(context, 'Local field photograph'), errorBuilder: (context, error, stack) => const ReferenceIcon('camera'))
        : const Center(child: ReferenceIcon('camera')))`);
  s=s.replace(/child: Text\(\s*file.name,/, "child: file.isFixture ? HeritageText(file.name, style: const TextStyle(color: Colors.white, fontSize: 10)) : Text(file.name,");
  fs.writeFileSync(file,s);
}
// Existing English regression suites explicitly choose a test locale; new tests exercise the real opening screen.
for(const file of fs.readdirSync('test').filter(f=>f.endsWith('_test.dart')&&!f.startsWith('bilingual'))) {
  const full='test/'+file;let source=fs.readFileSync(full,'utf8');
  if(!source.includes('ProviderScope(')||source.includes('localized_test_support.dart'))continue;
  source="import 'localized_test_support.dart';\n"+source;
  source=source.replaceAll('const ProviderScope(', 'ProviderScope(');
  source=source.replace(/ProviderScope\(\s*overrides:\s*\[/g, 'ProviderScope(overrides: [englishLocaleOverride,');
  source=source.replace(/ProviderScope\(\s*child:/g, 'ProviderScope(overrides: [englishLocaleOverride], child:');
  fs.writeFileSync(full,source);
}
