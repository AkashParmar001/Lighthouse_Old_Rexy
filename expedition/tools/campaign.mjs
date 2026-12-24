import {fork} from 'node:child_process';
import {once} from 'node:events';
import assert from 'node:assert/strict';
import {setTimeout as wait} from 'node:timers/promises';
import {charts} from '../engine/atlas.mjs';
import {sweep,setFootprints} from '../engine/physics.mjs';
import {initialVault} from '../engine/vault.mjs';
const host=fork(new URL('../server.mjs',import.meta.url),['127.0.0.1','0'],{env:{...process.env,LUMA_SAVE_DIR:'',LUMA_LOCAL_KEY:''}});
try{
 const [port]=await once(host,'message',{signal:AbortSignal.timeout(12000)});
 const url='http://127.0.0.1:'+port;
 setFootprints(await (await fetch(url+'/collision.json')).json());
 const diver={avatar:0,x:-4.5,z:21,lift:0,yaw:0,investigation:true,size:1,code:'PILOT'};
 let c,response;
 async function sync(action){
  const r=await fetch(url+'/sync',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...diver,action})});
  assert.equal(r.status,200);
  response=await r.json();c=response.investigation;
  const {x,z,lift}=response.players[0];
  Object.assign(diver,{x,z,lift,key:response.key});
 }
 const vault=initialVault();
 function route(m){
  const queue=[{...diver,path:[]}],seen=new Set();
  while(queue.length){
   const p=queue.pop();
   if(Math.hypot(p.x-m.x,p.z-m.z)<3.5)return p.path;
   for(const [a,b] of [[1,0],[-1,0],[0,1],[0,-1],[1,1],[-1,1],[1,-1],[-1,-1]]){
    const x=p.x+a,z=p.z+b,key=x+','+z;
    if(seen.has(key))continue;
    const q=sweep(p,x,z,0,null,vault);
    if(Math.hypot(q.x-x,q.z-z)>.01)continue;
    seen.add(key);queue.push({x,z,lift:0,path:[...p.path,{x,z}],cost:p.path.length+Math.hypot(x-m.x,z-m.z)*1.4});
   }
   queue.sort((a,b)=>b.cost-a.cost);
  }
  throw Error('No route to '+m.area);
 }
 const answers=['The ID card','A memory','The body','Compare room','In a reflection','Before the rescue','Compare physical','Door access','How the figure','Five registered','A record','A seismograph','Someone carrying','An old expedition','The invitation'];
 await sync();await sync({gear:'torch'});
 for(const k of [0,1,0,2,3,4]){
  if(c.found.length){await sync({travel:k});assert.match(response.notice,/Arrived/)}
  for(const i of charts[k].sites){
   if(c.found.includes(i))continue;
   for(const step of route(c.markers[i])){Object.assign(diver,step);await wait(62);await sync()}
   for(let n=0;n<26&&!c.markers[i].choices;n++){await wait(160);await sync()}
   const m=c.markers[i];assert(m.choices,'Scan '+m.area);
   await sync({evidence:i,answer:m.choices.findIndex(a=>a.startsWith(answers[i]))});
   assert(c.found.includes(i),m.area);console.log(c.found.length,m.area);
  }
  await sync({salvage:true});
 }
 await sync({repair:response.repair.options.indexOf('Storm Relay')});
 await sync({resolve:0});assert.match(c.epilogue,/transmit/);assert.equal(c.relics.length,5);
 console.log('PASS: full HTTP expedition');
}finally{host.kill()}
