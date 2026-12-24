import {transport} from './transport.mjs';
import {endpoint} from './serverpod.mjs';
import {mkdirSync,readFileSync,readdirSync,writeFileSync,renameSync,statSync} from 'node:fs';
import {join} from 'node:path';
import {createHash} from 'node:crypto';
export const digest=key=>createHash('sha256').update(key).digest('hex');
const project=process.env.LUMA_CLOUD_PROJECT;
const secret=project?process.env.LUMA_CLOUD_KEY:process.env.LUMA_LOCAL_KEY;
if(project&&(process.env.LUMA_LOCAL_KEY||!secret||!/^[0-9a-f]{64}$/.test(secret)))
 throw Error('A dedicated Cloud host key is required');
export const live=Boolean(secret);
const saves=!live&&process.env.LUMA_SAVE_DIR;
function checkpoint(code,r){
 if(!/^[A-Z0-9]{3,10}$/.test(code))throw Error('Invalid room');
 const file=join(saves,code+'.json');
 const {stream,saved,...data}=r;
 writeFileSync(file+'.tmp',JSON.stringify({...data,players:[...r.players]}),{mode:0o600});
 renameSync(file+'.tmp',file);
 r.saved=Date.now();
}
function createTransport(){
 if(!live)return {};
 const url=new URL('/expedition/v1/live',endpoint(process.env.EXPEDITION_SERVERPOD,project));
 url.protocol=project?'wss:':'ws:';
 return transport(url,secret,{cloud:!!project});
}
const {connect,exchange}=createTransport();
const writes=new WeakMap();
export function syncPending(room){return !!project&&(writes.has(room)||!!room.dirty)}
// A dropped acknowledgement must never cause an older save to overtake a
// newer one. Coalesce concurrent requests and capture the latest state on retry.
async function checkpointCloud(code,r){
 let job=writes.get(r);
 if(job){job.changed=true}
 else{
  job={changed:true};
  writes.set(r,job);
  job.done=(async()=>{
   try{
    while(job.changed){
     job.changed=false;
     const {stream,saved,...data}=r;
     const snapshot=structuredClone({...data,players:[...r.players]});
     if(await exchange({op:'save',code,snapshot})!==true)throw Error('Checkpoint not acknowledged');
     r.saved=Date.now();
    }
   }catch(error){
    r.dirty=true;
    console.warn('Cloud save pending:',error.message);
   }finally{writes.delete(r)}
  })();
 }
 // A brief disconnect should not block controls or discard an ECHO answer.
 let timer;
 try{await Promise.race([job.done,new Promise(resolve=>{timer=setTimeout(resolve,1600)})])}
 finally{clearTimeout(timer)}
}
export async function loadRooms(){
 const rooms=new Map();
 if(saves){
  mkdirSync(saves,{recursive:true});
  for(const file of readdirSync(saves)){
   if(!/^[A-Z0-9]{3,10}\.json$/.test(file))continue;
   const path=join(saves,file);
   if(Date.now()-statSync(path).mtimeMs>86400000)continue;
   const r=JSON.parse(readFileSync(path,'utf8'));
   r.players=new Map(r.players);rooms.set(file.slice(0,-5),r);
  }
 }
 if(!live)return rooms;
 const rows=await exchange({op:'restore',code:'ALL'});
 for(const [code,r] of rows){
  r.players=new Map(r.players);
  rooms.set(code,r);
 }
 console.log((project?'Cloud':'Local')+' Serverpod connected • '+rooms.size+' PostgreSQL checkpoints');
 return rooms;
}
export async function frame(code,r,player,save=false){
 const all=[...r.players.values()];
 if(!live){
  if(saves&&r.nereus&&(save||Date.now()-(r.saved||0)>5000))checkpoint(code,r);
  return all;
 }
 // Keep movement local. Checkpoint actions and periodic snapshots across the WAN.
 if(project){
  if(save||(!writes.has(r)&&Date.now()-(r.saved||0)>10000))await checkpointCloud(code,r);
  return all;
 }
 // A new stream needs a full roster for each room before accepting deltas.
 const {ws:socket}=await connect();
 const full=r.stream!==socket||save;
 const players=await exchange({op:'frame',code,active:all.map(p=>p.seat),players:full?all:[player]});

 r.stream=socket;
 if(save||Date.now()-(r.saved||0)>2000){
  const {stream,saved,...data}=r;
  await exchange({op:'save',code,snapshot:{...data,players:[...r.players]}});
  r.saved=Date.now();
 }
 return players;
}
