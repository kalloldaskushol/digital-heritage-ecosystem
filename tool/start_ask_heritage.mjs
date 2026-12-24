import { existsSync, readFileSync } from 'node:fs';

const repository = new URL('../', import.meta.url);

function readPilotConfig() {
  let config;
  try {
    config = JSON.parse(readFileSync(new URL('.env.pilot.json', repository), 'utf8').replace(/^\uFEFF/, ''));
  } catch {
    throw new Error('Create or fix .env.pilot.json in the Flutter folder as described in README.md.');
  }
  const supabaseUrl = URL.parse(config?.SUPABASE_URL ?? '');
  if (supabaseUrl?.protocol !== 'https:' || supabaseUrl.username || supabaseUrl.password ||
      typeof config?.SUPABASE_PUBLISHABLE_KEY !== 'string' ||
      !config.SUPABASE_PUBLISHABLE_KEY.startsWith('sb_publishable_')) {
    throw new Error('Use the hosted Supabase URL and publishable key in .env.pilot.json.');
  }
  return { url: supabaseUrl.origin, key: config.SUPABASE_PUBLISHABLE_KEY };
}

async function start() {
  console.info('Starting Ask Heritage');
  const config = readPilotConfig();
  const backend = ['digital-heritage-app', 'digital-heritage-app-bilingual']
    .map(name => new URL('../' + name + '/chatbot/', repository))
    .find(folder => existsSync(new URL('server.mjs', folder)));
  if (!backend) {
    throw new Error('Clone digital-heritage-app beside the Flutter folder so Ask Heritage can find chatbot/server.mjs.');
  }

  const port = Number(process.env.HERITAGE_CHAT_PORT ?? 8787);
  if (!Number.isInteger(port) || port < 1024 || port > 65535) {
    throw new Error('The Ask Heritage port must be between 1024 and 65535.');
  }
  const origins = (process.env.HERITAGE_CHAT_WEB_ORIGINS ?? 'http://127.0.0.1:5083,http://localhost:5083')
    .split(',').map(origin => origin.trim()).filter(Boolean);
  const [{ createChatServer }, { connectCatalog }, { localSelector }] = await Promise.all(
    ['server.mjs', 'catalog.mjs', 'answer.mjs'].map(file => import(new URL(file, backend))),
  ).catch(() => {
    throw new Error('The sibling chatbot could not load. Update digital-heritage-app from main.');
  });
  const server = createChatServer({
    catalog: connectCatalog(config),
    select: localSelector({ url: process.env.HERITAGE_CHAT_MODEL_URL ?? 'http://127.0.0.1:8788' }),
    origins,
  });
  server.on('error', error => {
    console.error(error.code === 'EADDRINUSE'
      ? 'Ask Heritage port ' + port + ' is already in use. Stop the earlier chat task and try again.'
      : 'Ask Heritage could not listen on loopback port ' + port + '.');
    process.exitCode = 1;
  });
  server.listen(port, '127.0.0.1', () => console.info('Heritage Chat listening on loopback port ' + port));
}

try {
  await start();
} catch (error) {
  console.error(error.message);
  process.exitCode = 1;
}
