import assert from 'node:assert/strict';
import {fork} from 'node:child_process';
import {once} from 'node:events';
import {randomUUID} from 'node:crypto';
import {sites} from '../lore.mjs';

if(!process.env.LUMA_LOCAL_KEY)throw Error('Start local Serverpod and set LUMA_LOCAL_KEY');
const code=randomUUID().slice(0,8).toUpperCase();
let host,url;
async function start(){
 host=fork(new URL('../server.mjs',import.meta.url),['127.0.0.1','0']);
 const [port]=await once(host,'message',{signal:AbortSignal.timeout(10000)});
 url='http://127.0.0.1:'+port;
}
async function stop(){const done=once(host,'exit');host.kill();await done}
const group=[0,1].map(avatar=>({code,avatar,size:2,x:0,z:0,yaw:0}));
async function send(p,action,ask){
 const res=await fetch(url+(ask?'/echo':'/sync'),{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...p,action,ask})});
 const data=await res.json();assert.equal(res.status,200,JSON.stringify(data));
 if(!ask){
  assert(data.live);
  p.key=data.key;
  const player=data.players.find(v=>v.seat===data.seat);
  p.x=player.x;p.z=player.z;
 }
 return data;
}
async function swim(p,id){
 const [,x,z]=sites[id];
 for(let i=0;i<120;i++){
  const len=Math.hypot(x-p.x,z-p.z);
  if(len<=3)return;
  await new Promise(resolve=>setTimeout(resolve,90));
  p.x+=(x-p.x)/len*2.5;p.z+=(z-p.z)/len*2.5;
  await send(p);
 }
 throw Error('Unreachable beacon');
}
try{
 await start();
 const [a,b]=group;
 await send(a);await send(b);
 await swim(a,1);
 const discovery=await send(a,{id:1,choice:0});
 const other=discovery.relay.tasks[1].id;
 await send(a,null,{id:1,topic:'love'});
 await send(a,{skill:true});
 await send(a,null,{id:-1,topic:"bag"});
 await stop();await start();
 const reload=await send(a);
 assert.equal(reload.book.length,1);
 assert.match((await send(a,null,{id:-1,topic:'memory'})).text,/inventory/);
 assert(reload.players[0].bag.includes('Living seed'));
 assert.match((await send(a,null,{id:1,topic:'past'})).text,/Welcome back/);
 await swim(b,other);
 assert((await send(b,{skill:true})).relay.solved);
 await Promise.all([swim(a,4),swim(b,0)]);
 await send(a,{id:4,choice:0});await send(b,{id:0,choice:0});
 await swim(a,11);
 for(const note of [1,4,0])await send(a,{note});
 assert((await send(a)).song);
 for(const id of [2,3,5,6,7,8,9,10]){
  await swim(a,id);await send(a,{id,choice:0});
 }
 await swim(a,11);
 assert.equal((await send(a,{id:11,choice:2})).ending,2);
 await stop();await start();
 assert.equal((await send(b)).ending,2);
 console.log('PASS: two live divers, relay, melody, NPC recall, inventory, secret ending and two PostgreSQL restores');
}finally{if(host?.exitCode===null&&!host.killed)await stop()}
