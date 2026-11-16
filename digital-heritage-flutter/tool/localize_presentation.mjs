// Mechanical migration of display widgets, not fixture IDs or editable values.
import fs from 'node:fs';
import path from 'node:path';
if(path.basename(process.cwd())!=='digital-heritage-flutter')throw Error('Flutter project only');
const walk=dir=>fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(path.join(dir,e.name)):[path.join(dir,e.name)]);
for(const file of walk('lib/features').filter(f=>f.endsWith('.dart')&&!f.endsWith('reference_icon.dart'))) {
  let source=fs.readFileSync(file,'utf8');
  if(source.includes("heritage_localizations.dart"))continue;
  const classNames=[...source.matchAll(/class (\w+)/g)].map(m=>m[1]);
  for(const name of classNames) source=source.replace(new RegExp(`const ${name}\\(`),`KEEP_CONST ${name}(`);
  source=source.replace(/\bconst\s+(?=[A-Z_<\[])/g,'').replaceAll('KEEP_CONST','const');
  source=source.replace(/\bText\(/g,'HeritageText(');
  // Uploaded filenames remain literal, even when they match a dictionary key.
  source=source.replace(/HeritageText\(\s*file\.name/g,'Text(file.name');
  source=source.replace(/\b(hintText|labelText|tooltip|semanticLabel|semanticsLabel):\s*('(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*"|[\w]+(?:\.[\w]+)*)/g, (all,name,value)=>value==='null'?all:`${name}: localize(context, ${value})`);
  const relative=path.relative(path.dirname(file),'lib/l10n/heritage_localizations.dart').replaceAll('\\','/');
  source=`import '${relative}';\n${source}`;
  fs.writeFileSync(file,source);
}
