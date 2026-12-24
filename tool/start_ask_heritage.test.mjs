import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { copyFile, mkdir, mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { createServer } from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';

const root = new URL('../', import.meta.url);
const launch = JSON.parse(await readFile(new URL('.vscode/launch.json', root), 'utf8')).configurations[0];
const task = JSON.parse(await readFile(new URL('.vscode/tasks.json', root), 'utf8')).tasks[0];

async function fixture(t) {
  const parent = await mkdtemp(join(tmpdir(), 'heritage-split-launch-'));
  const flutter = join(parent, 'digital-heritage-flutter');
  await mkdir(join(flutter, 'tool'), { recursive: true });
  await copyFile(new URL(task.args[0], root), join(flutter, task.args[0]));
  await writeFile(join(flutter, '.env.pilot.json'), JSON.stringify({
    SUPABASE_URL: 'https://catalog.example.test',
    SUPABASE_PUBLISHABLE_KEY: 'sb_publishable_fixture',
  }));
  let child;
  let closed;
  t.after(async () => {
    if (child) {
      if (child.exitCode === null && child.signalCode === null) child.kill();
      await closed;
    }
    await rm(parent, { recursive: true, force: true });
  });
  function start(options = {}) {
    child = spawn(process.execPath, task.args, {
      cwd: flutter,
      stdio: ['ignore', 'pipe', 'pipe'],
      ...options,
    });
    closed = once(child, 'close');
    return { child, closed };
  }
  return { parent, start };
}

test('the fresh clone starts the sibling chatbot with the same pilot settings as Flutter', async (t) => {
  assert.equal(launch.preLaunchTask, task.label);
  assert.equal(launch.templateFor, 'lib/main.dart');
  assert.ok(launch.toolArgs.includes('--dart-define-from-file=.env.pilot.json'));
  assert.ok(launch.toolArgs.includes('--dart-define=HERITAGE_CHAT_URL=http://127.0.0.1:' + task.options.env.HERITAGE_CHAT_PORT));
  assert.equal(task.isBackground, true);

  const { parent, start } = await fixture(t);
  // The older folder name remains usable when the preferred sibling has no chat server.
  await mkdir(join(parent, 'digital-heritage-app'));
  const backend = join(parent, 'digital-heritage-app-bilingual', 'chatbot');
  await mkdir(backend, { recursive: true });
  await writeFile(join(backend, 'catalog.mjs'), `
    export function connectCatalog(config) { return config; }
  `);
  await writeFile(join(backend, 'answer.mjs'), `
    export function localSelector(config) { return config; }
  `);
  await writeFile(join(backend, 'server.mjs'), `
    import { createServer } from 'node:http';
    export function createChatServer({ catalog, origins }) {
      return createServer((request, response) => {
        if (origins.includes(request.headers.origin)) {
          response.setHeader('Access-Control-Allow-Origin', request.headers.origin);
        }
        response.end(JSON.stringify(catalog));
      });
    }
  `);

  const reservation = createServer();
  reservation.listen(0, '127.0.0.1');
  await once(reservation, 'listening');
  const { port } = reservation.address();
  await new Promise(resolve => reservation.close(resolve));

  const { child } = start({
    env: { ...process.env, ...task.options.env, HERITAGE_CHAT_PORT: String(port) },
  });

  const ready = new RegExp(task.problemMatcher.background.endsPattern.replace(task.options.env.HERITAGE_CHAT_PORT, String(port)));
  let output = '';
  for await (const chunk of child.stdout.iterator({ destroyOnReturn: false })) {
    output += chunk;
    if (output.split(/\r?\n/).some(line => ready.test(line))) break;
  }
  assert.ok(output.split(/\r?\n/).some(line => ready.test(line)), 'VS Code receives a readiness signal');
  const origin = 'http://127.0.0.1:5083';
  const response = await fetch('http://127.0.0.1:' + port + '/v1/chat', {
    headers: { Origin: origin },
    signal: AbortSignal.timeout(5000),
  });
  assert.equal(response.headers.get('access-control-allow-origin'), origin);
  assert.deepEqual(await response.json(), {
    url: 'https://catalog.example.test',
    key: 'sb_publishable_fixture',
  });
});

test('the debug task reports how to install a missing sibling chatbot', async (t) => {
  const { start } = await fixture(t);
  const { child, closed } = start();
  let errors = '';
  child.stderr.on('data', chunk => { errors += chunk; });
  const [code] = await closed;
  assert.equal(code, 1);
  assert.match(errors, /Clone digital-heritage-app beside the Flutter folder/);
});
