import assert from 'node:assert/strict';
import { sites, endings } from './lore.mjs';
import { randomUUID } from 'node:crypto';
const code=randomUUID().slice(0,8).toUpperCase();
async function send(p,action,expected=200){
 const response=await fetch(new URL('/sync', process.argv[2]),{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...p,action,code,yaw:0})});
 assert.equal(response.status,expected);
 const data=await response.json();
 if(response.ok)p.key=data.key;
 return data;
}
const team=Array.from({length:4},(_,avatar)=>({avatar,x:(avatar-1.5)*3,z:21}));
for(const p of team)await send(p);
await send({...team[0],key:null},null,409);
assert.equal((await send(team[0])).players.length,4);
assert.equal((await send(team[0],{id:0,choice:0})).book.length,0);
assert.equal(endings([]).length,2);
async function visit(p,id,choice){
 const [,x,z]=sites[id];
 const dx=x-p.x,dz=z-p.z,steps=Math.ceil(Math.hypot(dx,dz)/2.5);
 for(let i=0;i<steps;i++){
  await new Promise(resolve=>setTimeout(resolve,150));
  p.x+=dx/steps;p.z+=dz/steps;await send(p)
 }
 return send(p,{id,choice});
}
await ask(team[0],{id:1,topic:'past'},400);
const distance=([,x,z])=>Math.hypot(team[0].x-x,team[0].z-z);
const closest=sites.slice(0,6).sort((a,b)=>distance(a)-distance(b))[0];
assert.equal((await ask(team[0],{id:-1,topic:'route'})).target,sites.indexOf(closest));
await Promise.all([visit(team[0],1,0),visit(team[1],4,0),visit(team[2],0,0)]);
const snapshot=await send(team[3]);
assert.equal(snapshot.book.length,3);assert.equal(endings(snapshot.book).length,3);
assert.match((await ask(team[0],{id:1,topic:'love'})).text,/Mira/);
assert.equal((await ask(team[3],{id:-1,topic:'bridge'})).target,6);
await visit(team[3],6,2);
assert.equal((await send(team[1])).ending,2);
console.log('PASS: four unique divers, distance gating, shared memories and secret ending');
async function ask(p,ask,status=200){
 const res=await fetch(new URL('/echo',process.argv[2]),{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...p,code,yaw:0,ask})});
 assert.equal(res.status,status);
 return res.json();
}
