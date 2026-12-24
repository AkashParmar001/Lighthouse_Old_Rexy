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
let socket,connecting,sequence=0,fresh=true;
const pending=new Map();
async function connect(){
 if(connecting)return connecting;
 const url=new URL('/expedition/v1/live',endpoint(process.env.EXPEDITION_SERVERPOD,project));
 url.protocol=project?'wss:':'ws:';
 connecting=new Promise((resolve,reject)=>{
  const ws=socket=new WebSocket(url);
  const timer=setTimeout(()=>ws.close(),project?18000:6000);
  ws.onopen=()=>ws.send(JSON.stringify({secret}));
  ws.onmessage=({data})=>{
   const m=JSON.parse(data);
   if(m.ready){clearTimeout(timer);fresh=true;resolve();return}
   pending.get(m.id)?.(m.data);
  };
  ws.onerror=()=>ws.close();
  ws.onclose=()=>{
   clearTimeout(timer);connecting=null;
   reject(Error('Serverpod unavailable'));
   for(const finish of pending.values())finish(undefined);
  };
 });
 return connecting;
}
async function exchange(message){
 await connect();
 const id=++sequence;
 return new Promise((resolve,reject)=>{
  const timer=setTimeout(()=>socket.close(),project?10000:4000);
  pending.set(id,data=>{
   clearTimeout(timer);pending.delete(id);
   if(data===undefined)reject(Error('Lost Serverpod stream'));
   else resolve(data);
  });
  socket.send(JSON.stringify({...message,id}));
 });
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
  if(save||Date.now()-(r.saved||0)>10000){
   const {stream,saved,...data}=r;
   const previous=r.saved;
   r.saved=Date.now();
   try{await exchange({op:'save',code,snapshot:{...data,players:[...r.players]}})}
   catch(e){r.saved=previous;r.dirty=true;throw e}
  }
  return all;
 }
 // A new stream needs a full roster for each room before accepting deltas.
 await connect();
 const full=fresh||r.stream!==socket||save;
 const players=await exchange({op:'frame',code,active:all.map(p=>p.seat),players:full?all:[player]});
 fresh=false;
 r.stream=socket;
 if(save||Date.now()-(r.saved||0)>2000){
  const {stream,saved,...data}=r;
  await exchange({op:'save',code,snapshot:{...data,players:[...r.players]}});
  r.saved=Date.now();
 }
 return players;
}
