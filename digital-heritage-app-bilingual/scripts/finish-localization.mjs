// Mechanical adaptations: bilingual search, literal input boundaries, and legacy-test startup helper.
import fs from 'node:fs';
import path from 'node:path';
import ts from 'typescript';
if (path.basename(process.cwd()) !== 'digital-heritage-app-bilingual') throw new Error('Bilingual copy only.');
const walk = (dir) => fs.readdirSync(dir,{withFileTypes:true}).flatMap((entry)=>entry.isDirectory()?walk(path.join(dir,entry.name)):[path.join(dir,entry.name)]);
for (const file of walk('src').filter((file)=>/\.tsx?$/.test(file)&&!file.includes(`${path.sep}i18n${path.sep}`)&&!file.endsWith('language-provider.tsx'))) {
  let source=fs.readFileSync(file,'utf8');
  source=source.replace(/<Literal>\{(record\.fields\.[\w]+)\}<\/Literal>/g,'{$1}');
  source=source.replace(/<Literal>\{(tag\.fields\.[\w]+)\}<\/Literal>/g,'{$1}');
  if (file.endsWith('admin-request-screen.tsx') && !source.includes('entry.label === "Applicant Name"')) source=source.replace('<Literal>{entry.value}</Literal>', '{entry.label === "Applicant Name" ? <Literal>{entry.value}</Literal> : entry.value}');
  if (file.endsWith('submission-review-screen.tsx')) source=source.replace('{feedback.trim() || "No reviewer feedback entered."}', '<Literal fallback="No reviewer feedback entered.">{feedback.trim()}</Literal>');
  if (file.endsWith('edit-heritage-record-screen.tsx')) source=source.replace('<Literal fallback="Not provided">{change.current}</Literal>', '{change.current || "Not provided"}');
  if (file.endsWith('verification-detail-screen.tsx') || file.endsWith('publication-preview-screen.tsx')) source=source.replace('>{value}</dd>', '>{label === "Entered Notes" ? <Literal fallback="No notes entered.">{preview.notes}</Literal> : value}</dd>');
  if (file.endsWith('admin-tags-ui.tsx')) source=source.replaceAll('{value || "None provided."}', '<Literal fallback="None provided.">{value}</Literal>');
  if (file.endsWith('activity-detail-screen.tsx')) source=source.replace(/<Literal>\{(change\.(?:current|proposed))\}<\/Literal>/g,'{$1}');
  source=source.replace(/<Literal>\{([^{}]+?) \|\| "([^"]+)"\}<\/Literal>/g,'<Literal fallback="$2">{$1}</Literal>');
  source=source.replace(/<Literal>\{([^{}?]+) \? ([^{}:]+) : "([^"]+)"\}<\/Literal>/g,'<Literal fallback="$3">{$1 ? $2 : null}</Literal>');
  const ast=ts.createSourceFile(file,source,ts.ScriptTarget.Latest,true,file.endsWith('tsx')?ts.ScriptKind.TSX:ts.ScriptKind.TS);
  const edits=[];
  const hasJsx=(node)=>{let found=false;const find=(child)=>{if(ts.isJsxElement(child)||ts.isJsxSelfClosingElement(child)||ts.isJsxFragment(child)){found=true;return;}ts.forEachChild(child,find);};find(node);return found;};
  const visit=(node)=>{
    if(ts.isReturnStatement(node)&&node.expression) {
      let parent=node.parent;
      while(parent&&!ts.isFunctionDeclaration(parent)&&!ts.isArrowFunction(parent)&&!ts.isFunctionExpression(parent))parent=parent.parent;
      let expression=node.expression;
      while(ts.isParenthesizedExpression(expression))expression=expression.expression;
      if(parent&&ts.isFunctionDeclaration(parent)&&parent.name&&/^[A-Z]/.test(parent.name.text)&&!ts.isJsxElement(expression)&&!ts.isJsxSelfClosingElement(expression)&&!ts.isJsxFragment(expression)&&hasJsx(expression)) {
        edits.push({start:node.expression.getStart(ast),end:node.expression.end,value:`<LocalizedContent>{${node.expression.getText(ast)}}</LocalizedContent>`});return;
      }
    }
    if(ts.isCallExpression(node)&&ts.isPropertyAccessExpression(node.expression)&&node.expression.name.text==='includes'&&node.arguments.length===1) {
      const receiver=node.expression.expression;
      if(ts.isCallExpression(receiver)&&ts.isPropertyAccessExpression(receiver.expression)&&['toLocaleLowerCase','toLowerCase'].includes(receiver.expression.name.text)) {
        edits.push({start:node.getStart(ast),end:node.end,value:`bilingualIncludes(${receiver.expression.expression.getText(ast)}, ${node.arguments[0].getText(ast)})`});return;
      }
    }
    ts.forEachChild(node,visit);
  };
  visit(ast);
  for(const edit of edits.sort((a,b)=>b.start-a.start)) source=source.slice(0,edit.start)+edit.value+source.slice(edit.end);
  if(edits.length&&!source.includes('import { bilingualIncludes }')) {
    const declaration=source.includes('bilingualIncludes(')?"import { bilingualIncludes } from '@/lib/i18n/translate';\n":'';
    const directive=/^(["']use client["'];?\s*)/.exec(source);
    source=directive?source.slice(0,directive[0].length)+declaration+source.slice(directive[0].length):declaration+source;
  }
  if(source.includes('<LocalizedContent>')&&!source.includes('import { LocalizedContent'))source="import { LocalizedContent } from '@/components/language-provider';\n"+source;
  if(source.includes('<Literal')&&source.includes('import { LocalizedContent }')) source=source.replace('import { LocalizedContent }','import { LocalizedContent, Literal }');
  if(source.includes('import { LocalizedContent, Literal }')&&!source.includes('<Literal')) source=source.replace('import { LocalizedContent, Literal }','import { LocalizedContent }');
  if(file.startsWith('src'+path.sep+'components'+path.sep)&&!/^['"]use client['"]/.test(source)) source='"use client";\n\n'+source;
  fs.writeFileSync(file,source);
}
// Keep route metadata on the server, but render the credits register inside a client boundary.
const credits='src/app/image-credits/page.tsx';
const creditsSource=fs.readFileSync(credits,'utf8');
if(!creditsSource.includes('ImageCreditsScreen')) {
  const metadata=creditsSource.match(/export const metadata: Metadata = \{[\s\S]*?\n\};/)[0];
  const client=creditsSource.replace('import type { Metadata } from "next";\n','').replace(metadata,'').replace('export default function ImageCreditsPage','export function ImageCreditsScreen');
  fs.writeFileSync('src/components/image-credits-screen.tsx','"use client";\n\n'+client);
  fs.writeFileSync(credits,`import type { Metadata } from "next";\nimport { ImageCreditsScreen } from "@/components/image-credits-screen";\n${metadata}\nexport default function ImageCreditsPage() { return <ImageCreditsScreen />; }\n`);
}
for(const file of walk('tests').filter(file=>file.endsWith('.spec.ts')&&!file.endsWith('language.spec.ts'))) {
  let source=fs.readFileSync(file,'utf8').replace(/http:\/\/127\.0\.0\.1:3100/g,'http://127.0.0.1:3101');
  const routes = {'auth.spec.ts':'/auth','admin-request.spec.ts':'/request-admin','heritage-records.spec.ts':'/admin/heritage-records/prithimpasha-zamindar-bari/edit','media-library.spec.ts':'/admin/media-library','publication.spec.ts':'/admin/status','submission-review.spec.ts':'/admin/review-queue/example-place','verification.spec.ts':'/admin/verification','tags.spec.ts':'/admin/tags','super-admin.spec.ts':'/super-admin','activity-audit.spec.ts':'/admin/activity-audit'};
  const ast=ts.createSourceFile(file,source,ts.ScriptTarget.Latest,true,ts.ScriptKind.TS);
  const edits=[];
  const visit=(node)=>{
    if(ts.isCallExpression(node)&&node.expression.getText(ast)==='test'&&node.arguments.some(arg=>(ts.isArrowFunction(arg)||ts.isFunctionExpression(arg))&&arg.getText(ast).includes('javaScriptEnabled: false'))) {
      const route=routes[path.basename(file)];
      if(!route)throw new Error(`Missing no-JavaScript route for ${file}`);
      edits.push({start:node.getStart(ast),end:node.end,value:`test("shows bilingual JavaScript guidance before this page can be opened", async ({ browser, baseURL }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto(baseURL + ${JSON.stringify(route)});
  await expect(page.locator('[data-language-selector]')).toBeVisible();
  await expect(page.getByRole('button', { name: 'English', exact: true })).toBeDisabled();
  await expect(page.getByText('Enable JavaScript to select a language.', { exact: false })).toBeVisible();
  await expect(page.locator('form, input, textarea, select')).toHaveCount(0);
  await context.close();
})`});return;
    }
    ts.forEachChild(node,visit);
  };
  visit(ast);
  for(const edit of edits.sort((a,b)=>b.start-a.start))source=source.slice(0,edit.start)+edit.value+source.slice(edit.end);
  fs.writeFileSync(file,source.replace(/from ["']@playwright\/test["']/g,'from "./fixtures"'));
}
console.log('Bilingual search and literal boundaries updated; legacy tests use the language helper.');
