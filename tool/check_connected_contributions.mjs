// READ ONLY connectivity probe. No user credentials or remote writes.
import fs from 'node:fs';
const file=['../digital-heritage-app-bilingual/.env.local','../digital-heritage-app/.env.local'].find(fs.existsSync);
const config={};
if(file) for(const line of fs.readFileSync(file,'utf8').split(/\r?\n/)){
  const match=line.match(/^(NEXT_PUBLIC_SUPABASE_URL|NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY)=(.*)$/);
  if(match)config[match[1]]=match[2].trim().replace(/^['"]|['"]$/g,'');
}
const url=config.NEXT_PUBLIC_SUPABASE_URL,key=config.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;
if(!url?.startsWith('https://')||!key?.startsWith('sb_publishable_')) throw new Error('Public connection configuration unavailable.');
async function rpc(name,params={}){
  const response=await fetch(`${url}/rest/v1/rpc/${name}`,{method:'POST',signal:AbortSignal.timeout(20000),
    headers:{apikey:key,'Content-Type':'application/json','Content-Profile':'api','Accept-Profile':'api'},
    body:JSON.stringify(params)});
  return {status:response.status,value:await response.json()};
}
const divisions=await rpc('list_locations',{p_parent_id:null});
if(divisions.status!==200||!Array.isArray(divisions.value))throw new Error(`Pilot geography API unavailable (${divisions.status}).`);
let areas=0;
for(const v of divisions.value){
  const districts=await rpc('list_locations',{p_parent_id:v.id});
  if(districts.status!==200||!Array.isArray(districts.value))throw new Error('District API unavailable.');
  for(const d of districts.value){
    const upazilas=await rpc('list_locations',{p_parent_id:d.id});
    if(upazilas.status!==200||!Array.isArray(upazilas.value))throw new Error('Upazila API unavailable.');
    areas+=upazilas.value.length;
  }
}
const session=await rpc('read_session');
if(session.status<400)throw new Error('Anonymous request unexpectedly read an account session.');
console.log(`Live read-only API check passed: ${areas} pilot areas; anonymous account access denied (${session.status}).`);
console.log('Signed-in saving, storage and submission still require real-account acceptance on the device. No remote data was changed.');
