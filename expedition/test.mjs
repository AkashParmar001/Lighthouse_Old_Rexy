import assert from 'node:assert/strict';
import { sites, endings } from './lore.mjs';
import { randomUUID } from 'node:crypto';
let code=randomUUID().slice(0,8).toUpperCase();
async function send(p,action,expected=200){
 const response=await fetch(new URL('/sync', process.argv[2]),{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...p,action,code,yaw:0})});
 assert.equal(response.status,expected);
 const data=await response.json();
 if(response.ok)p.key=data.key;
 return data;
}
const team=Array.from({length:4},(_,avatar)=>({avatar,size:4,x:(avatar-1.5)*3,z:21}));
for(const p of team)await send(p);
await send({...team[0],key:null},null,409);
assert.equal((await send(team[0])).players.length,4);
assert.equal((await send(team[0],{id:0,choice:0})).book.length,0);
assert.equal(endings([]).length,2);
async function visit(p,id,choice){
 const [,x,z]=sites[id];
 for(let i=0;i<100;i++){
  const dx=x-p.x,dz=z-p.z,len=Math.hypot(dx,dz);
  if(len<=4.5)break;
  await new Promise(resolve=>setTimeout(resolve,120));
  const prevX=p.x,prevZ=p.z,step=Math.min(2.2,len);
  p.x+=dx/len*step;p.z+=dz/len*step;
  let res=await send(p),me=res.players.find(o=>o.seat===res.seat);
  if(Math.hypot(me.x-prevX,me.z-prevZ)<0.4){
   p.x=me.x-dz/len*2;p.z=me.z+dx/len*2;
   await new Promise(resolve=>setTimeout(resolve,120));
   res=await send(p);me=res.players.find(o=>o.seat===res.seat);
  }
  p.x=me.x;p.z=me.z;
 }
 assert(Math.hypot(p.x-x,p.z-z)<=5.8,'Failed to reach site '+id+' from ('+p.x.toFixed(1)+','+p.z.toFixed(1)+')');
 return send(p,{id,choice});
}
await ask(team[0],{id:1,topic:'past'},400);
const distance=([,x,z])=>Math.hypot(team[0].x-x,team[0].z-z);
const closest=sites.slice(0,11).sort((a,b)=>distance(a)-distance(b))[0];
assert.equal((await ask(team[0],{id:-1,topic:'route'})).target,sites.indexOf(closest));
await Promise.all([visit(team[0],1,0),visit(team[1],4,0),visit(team[2],0,0)]);
const snapshot=await send(team[3]);
assert.equal(snapshot.book.length,3);assert.equal(endings(snapshot.book).length,3);
assert.match((await ask(team[0],{id:1,topic:'love'})).text,/Mira/);
assert.notEqual((await ask(team[3],{id:-1,topic:'bridge'})).target,11);
await visit(team[3],11,2);
assert.equal((await send(team[1])).ending,null);
await send(team[0],{id:0,choice:1});
assert.equal((await send(team[0])).book.length,3);
await Promise.all([
 (async()=>{await visit(team[0],9,0);await visit(team[0],7,0)})(),
 visit(team[1],10,0),
 visit(team[2],6,0),
 (async()=>{await visit(team[3],3,0);await visit(team[3],5,0);await visit(team[3],8,0);await visit(team[3],2,0)})(),
]);
assert.equal((await send(team[0])).book.length,11);
assert.equal((await ask(team[3],{id:-1,topic:'bridge'})).target,11);
await visit(team[3],11,2);
assert.equal((await send(team[1])).ending,2);
console.log('PASS: four unique divers, distance gating, shared memories and secret ending');
async function ask(p,ask,status=200){
 const res=await fetch(new URL('/echo',process.argv[2]),{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...p,code,yaw:0,ask})});
 assert.equal(res.status,status);
 return res.json();
}

const group=randomUUID().slice(0,8).toUpperCase();
const join=avatar=>fetch(new URL('/sync',process.argv[2]),{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({code:group,avatar,size:6,x:0,z:21,yaw:0})});
const lobby=async()=> (await fetch(new URL('/roles?code='+group+'&size=12',process.argv[2]))).json();
assert.equal((await join(0)).status,200);
const race=await Promise.all([join(0),join(0)]);
assert.deepEqual(race.map(r=>r.status).sort(),[200,409]);
assert.equal((await lobby()).capacity,6);
for(const role of [1,1])assert.equal((await join(role)).status,200);
assert.deepEqual((await lobby()).free,[0,0,1,1]);
assert.equal((await join(2)).status,200);
assert.equal((await join(2)).status,409);
const full=await (await join(3)).json();
assert.equal(new Set(full.players.map(p=>p.seat)).size,6);
assert.equal((await join(3)).status,409);
assert.deepEqual((await lobby()).free,[0,0,0,0]);
console.log('PASS: six seats, concurrent claim, live vacancies and room cap');

const tideRoom=randomUUID().slice(0,8).toUpperCase();
async function tide(p,device){
 const res=await fetch(new URL('/sync',process.argv[2]),{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...p,code:tideRoom,size:3,yaw:0,action:device===undefined?undefined:{device}})});
 assert.equal(res.status,200);
 const data=await res.json();
 p.key=data.key;
 const me=data.players.find(o=>o.seat===data.seat);
 p.x=me.x;p.z=me.z;
 return data;
}
const divers=[1,2,3].map(avatar=>({avatar,x:0,z:0}));
await Promise.all(divers.map(p=>tide(p)));
assert.match((await tide(divers[2],0)).message,/closer/);
for(let step=0;step<6;step++){
 await new Promise(resolve=>setTimeout(resolve,95));
 await Promise.all(divers.map((p,i)=>{if(i===2)p.x+=1;else p.z-=1;return tide(p)}));
}
await Promise.all(divers.slice(0,2).map(p=>tide(p,0)));
const shared=await tide(divers[2],1);
assert.deepEqual(shared.devices,[0,1]);
assert.equal(shared.players.flatMap(p=>p.bag).filter(v=>v==='Tide key').length,1);
assert.deepEqual((await tide(divers[0])).devices,[0,1]);
console.log('PASS: simultaneous salvage, remote unlock and shared current');

const vaultCode=randomUUID().slice(0,8).toUpperCase();
const diver={avatar:0,code:vaultCode,x:-4.5,z:21,yaw:0};
async function vaultStep(gear,step=0){
 await new Promise(resolve=>setTimeout(resolve,95));
 diver.z+=step;
 const response=await fetch(new URL('/sync',process.argv[2]),{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...diver,action:gear?{gear}:undefined})});
 assert.equal(response.status,200);
 const data=await response.json();
 diver.key=data.key;diver.z=data.players[0].z;
 return data;
}
await vaultStep();
await vaultStep(null,2);
await vaultStep('grab',2);
await vaultStep('drop');
await vaultStep('grab');
await vaultStep('throw');
for(let i=0;i<9;i++)await vaultStep();
assert((await vaultStep()).vault.broken);
await vaultStep(null,2);
await vaultStep('grab',2);
await vaultStep('torch',2);
await vaultStep(null,2);
assert((await vaultStep('unlock',1)).vault.open);
for(let i=0;i<3;i++)await vaultStep(null,2);
assert((await vaultStep('equip')).players[0].tank);
console.log('PASS: vault throw, torch, door and tank on host');

const twelve=randomUUID().slice(0,8).toUpperCase();
const claim=(specialty,avatar=specialty%4)=>fetch(new URL('/sync',process.argv[2]),{
 method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({code:twelve,avatar,specialty,x:0,z:21,yaw:0})
});
assert.equal((await claim(9,0)).status,400);
const claims=await Promise.all([...Array.from({length:12},(_,i)=>claim(i)),claim(7)]);
assert.equal(claims.filter(r=>r.status===409).length,1);
const crew12=await Promise.all(claims.filter(r=>r.ok).map(r=>r.json()));
for(const field of ['role','ability'])assert.equal(new Set(crew12.map(p=>p.mission[field])).size,12);
assert.equal(new Set(crew12.map(p=>p.seat)).size,12);
assert.equal((await claim(3)).status,409);
console.log('PASS: 12 unique roles and skills, competing claims and room limit');

code=randomUUID().slice(0,8).toUpperCase();
const pair=[0,1].map(avatar=>({avatar,size:2,investigation:true,x:(avatar-1.5)*3,z:21}));
for(const p of pair)await send(p);
assert.equal((await ask(pair[0],{id:-1,topic:'route'})).evidenceTarget,0);
assert.equal((await fetch(new URL('/story/nereus.json',process.argv[2]))).status,404);
for(const p of pair)await send(p,{gear:'torch'});
let mystery;
for(let step=0;step<24;step++){
 await new Promise(resolve=>setTimeout(resolve,150));
 await send(pair[0]);
 mystery=(await send(pair[1])).investigation;
}
assert.equal(mystery.ending,null);
assert.equal(mystery.markers.length,15);
const answer=mystery.markers[0].choices.indexOf('The ID card and crew manifest');
await send(pair[0],{evidence:0,answer});
assert.deepEqual((await send(pair[1])).investigation.found,[0]);
console.log('PASS: two torches, ECHO directions, private story and shared evidence');
