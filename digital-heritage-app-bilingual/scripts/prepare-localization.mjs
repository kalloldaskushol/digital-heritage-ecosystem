// Mechanical inventory and render-boundary migration. Never run against the original app.
import fs from 'node:fs';
import path from 'node:path';
import ts from 'typescript';

const root = process.cwd();
if (path.basename(root) !== 'digital-heritage-app-bilingual') throw new Error('Bilingual copy only.');
const walk = (dir) => fs.readdirSync(dir, { withFileTypes: true }).flatMap((entry) => entry.isDirectory() ? walk(path.join(dir, entry.name)) : [path.join(dir, entry.name)]);
const files = walk(path.join(root, 'src')).filter((name) => /\.(tsx?|json)$/.test(name) && !name.includes(`${path.sep}i18n${path.sep}`));
const normalize = (text) => text.replace(/\s+/g, ' ').trim();
const entries = new Map();
function add(text, filename) {
  text = normalize(text);
  if (!/[a-zA-Z]/.test(text) || text.length < 2 || /^(https?:|\/|@\/|data:|\.|#)/.test(text) || /[{}<>]/.test(text) || /\b(?:rounded|items|text|bg|border|font|px|py|gap|col|flex|grid|h|w|mt|mb|min|max)-(?:\[|\w)/.test(text)) return;
  if (/^[a-z][\w.-]*$/.test(text) || /^[A-Z_0-9]+$/.test(text)) return;
  if (/^(?:input|button|section|main|dialog|a|span|header|nav|div|form|p|h[123]|body)[\s.#:[>]/.test(text)) return;
  if (!entries.has(text)) entries.set(text, []);
  entries.get(text).push(path.relative(root, filename).replaceAll('\\', '/'));
}
for (const file of files) {
  const source = fs.readFileSync(file, 'utf8');
  if (file.endsWith('.json')) {
    const collect = (value, key = '') => {
      if (typeof value === 'string' && ['alt','modifications','licenseName'].includes(key)) add(value, file);
      else if (Array.isArray(value)) value.forEach((item) => collect(item));
      else if (value && typeof value === 'object') Object.entries(value).forEach(([name,item]) => collect(item,name));
    };
    collect(JSON.parse(source));
    continue;
  }
  const ast = ts.createSourceFile(file, source, ts.ScriptTarget.Latest, true, file.endsWith('.tsx') ? ts.ScriptKind.TSX : ts.ScriptKind.TS);
  const visit = (node) => {
    if (ts.isJsxText(node)) add(node.text, file);
    else if (ts.isStringLiteral(node) || ts.isNoSubstitutionTemplateLiteral(node)) {
      if (!(ts.isJsxAttribute(node.parent) && !['alt','title','placeholder','aria-label'].includes(node.parent.name.getText(ast)))) add(node.text, file);
    } else if (ts.isTemplateExpression(node)) {
      let text = node.head.text;
      node.templateSpans.forEach((span, index) => { text += `{${index}}${span.literal.text}`; });
      // Templates are separately catalogued, including placeholder names.
      const key = normalize(text);
      if (/[a-zA-Z]{3}/.test(key) && !/(?:\b(?:bg|text|border|rounded|flex|grid|items|gap|min-h)-|^\/|^https?:|^request-|^record-|^verification-)/.test(key)) entries.set(key, [path.relative(root, file).replaceAll('\\','/')]);
    }
    ts.forEachChild(node, visit);
  };
  visit(ast);
}
fs.mkdirSync(path.join(root, '.localization'), { recursive: true });
const inventory = [...entries].sort(([a],[b]) => a.localeCompare(b)).map(([en, sources]) => ({ en, sources: [...new Set(sources)] }));
fs.writeFileSync(path.join(root,'.localization/source-catalog.json'), JSON.stringify(inventory,null,2)+'\n');
console.log(`Inventoried ${inventory.length} candidate messages.`);

if (process.argv.includes('--boundaries')) {
  let count = 0;
  for (const file of files.filter((name) => name.endsWith('.tsx') && !name.endsWith('icon.tsx') && !name.endsWith('language-provider.tsx') && !name.endsWith(`${path.sep}app${path.sep}layout.tsx`))) {
    const source = fs.readFileSync(file,'utf8');
    if (source.includes('import { LocalizedContent')) continue;
    const ast = ts.createSourceFile(file,source,ts.ScriptTarget.Latest,true,ts.ScriptKind.TSX);
    const edits = [];
    const protect = (node) => {
      if (ts.isJsxExpression(node) && node.expression && (ts.isJsxElement(node.parent) || ts.isJsxFragment(node.parent))) {
        const text = node.expression.getText(ast);
        const userText = /\b(?:fields(?:\.[a-zA-Z]+|\[[^\]]+\])|draft\.(?:title|description|landmark|traditionBearer)|(?:preview|result|confirmation|proposed)\.(?:note|notes|feedback)|change\.(?:current|proposed)|entry\.value|attachment\.name)\b/.test(text) || /^(?:notes?|feedbackText|reviewNote|changeNote)$/.test(text);
        if (userText && !/[<>]/.test(text) && !/=>|\.map\(/.test(text)) {
          edits.push({ start: node.getStart(ast), end: node.end, value: `<Literal>${node.getText(ast)}</Literal>` });
          return;
        }
      }
      ts.forEachChild(node,protect);
    };
    protect(ast);
    const visit = (node, inComponent = false) => {
      if (ts.isFunctionDeclaration(node)) inComponent = !!node.name && /^[A-Z]/.test(node.name.text);
      else if (ts.isArrowFunction(node) || ts.isFunctionExpression(node)) inComponent = !!node.parent && ts.isVariableDeclaration(node.parent) && /^[A-Z]/.test(node.parent.name.getText(ast));
      if (ts.isReturnStatement(node) && inComponent && node.expression) {
        let expression = node.expression;
        while (ts.isParenthesizedExpression(expression)) expression = expression.expression;
        if (ts.isJsxElement(expression) || ts.isJsxFragment(expression) || ts.isJsxSelfClosingElement(expression)) {
          edits.push({ start: expression.getStart(ast), end: expression.getStart(ast), value: '<LocalizedContent>' });
          edits.push({ start: expression.end, end: expression.end, value: '</LocalizedContent>' });
        }
      }
      ts.forEachChild(node,(child) => visit(child,inComponent));
    };
    visit(ast);
    if (!edits.length) continue;
    let result = source;
    for (const edit of edits.sort((a,b) => b.start-a.start || b.end-a.end)) result = result.slice(0,edit.start)+edit.value+result.slice(edit.end);
    const imports = `import { LocalizedContent${result.includes('<Literal>') ? ', Literal' : ''} } from '@/components/language-provider';\n`;
    const directive = /^(["']use client["'];?\s*)/.exec(result);
    result = directive ? result.slice(0,directive[0].length)+imports+result.slice(directive[0].length) : imports+result;
    fs.writeFileSync(file,result);
    count++;
  }
  console.log(`Added declarative localization boundaries to ${count} components/pages.`);
}
