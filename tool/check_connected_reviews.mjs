// Anonymous, read-only security/connectivity probe. No remote data changes.
import fs from 'node:fs';
const file = ['../digital-heritage-app-bilingual/.env.local', '../digital-heritage-app/.env.local'].find(fs.existsSync);
const config = {};
if (file) for (const line of fs.readFileSync(file, 'utf8').split(/\r?\n/)) {
  const match = line.match(/^(NEXT_PUBLIC_SUPABASE_URL|NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY)=(.*)$/);
  if (match) config[match[1]] = match[2].trim().replace(/^['"]|['"]$/g, '');
}
const url = config.NEXT_PUBLIC_SUPABASE_URL, key = config.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;
if (!url?.startsWith('https://') || !key?.startsWith('sb_publishable_')) throw new Error('Public connection configuration unavailable.');
for (const [name, params] of [
  ['list_review_queue', {p_limit: 10, p_before_time: null, p_before_id: null}],
  ['read_review_submission', {p_id: '20000000-0000-4000-8000-000000000001'}],
  ['list_heritage_records', {p_limit: 10, p_before_time: null, p_before_id: null}],
  ['read_heritage_record', {p_id: '40000000-0000-4000-8000-000000000001', p_version: null}],
  ['list_record_revisions', {p_id: '40000000-0000-4000-8000-000000000001', p_before_version: null, p_limit: 10}],
]) {
  const response = await fetch(`${url}/rest/v1/rpc/${name}`, {
    method: 'POST', signal: AbortSignal.timeout(20000),
    headers: {apikey: key, 'Content-Type': 'application/json', 'Content-Profile': 'api', 'Accept-Profile': 'api'},
    body: JSON.stringify(params),
  });
  const body = await response.json();
  if (![401, 403].includes(response.status) || !['42501', 'PT401'].includes(body.code)) {
    throw new Error(`Unexpected anonymous ${name} response (${response.status}).`);
  }
  console.log(`${name}: anonymous access denied (${response.status}).`);
}
console.log('Read-only review/record probes passed. Authenticated actions/private evidence still need real-account acceptance.');
