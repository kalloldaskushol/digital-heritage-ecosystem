import fs from 'node:fs';
import path from 'node:path';
if(path.basename(process.cwd())!=='digital-heritage-flutter')throw Error('Flutter project only');
for (const file of ['lib/features/add/add_screen.dart','lib/features/places/places_screen.dart','lib/features/places/place_detail_screen.dart','lib/features/credits/image_credits_screen.dart']) {
  let source=fs.readFileSync(file,'utf8');
  if(source.includes('child: WithMediaFooter('))continue;
  const start=source.indexOf('ContentWidth(',source.indexOf('SingleChildScrollView('));
  if(start<0)throw Error('Missing scroll content: '+file);
  let level=0,quote='',end=-1;
  for(let i=start+'ContentWidth'.length;i<source.length;i++){
    const c=source[i];
    if(quote){if(c==='\\')i++;else if(c===quote)quote='';continue;}
    if(c==='"'||c==="'"){quote=c;continue;}
    if(c==='(')level++;
    if(c===')'&&--level===0){end=i+1;break;}
  }
  if(end<0)throw Error('Unbalanced scroll content');
  source=source.slice(0,start)+'WithMediaFooter(child: '+source.slice(start,end)+')'+source.slice(end);
  fs.writeFileSync(file,source);
}
