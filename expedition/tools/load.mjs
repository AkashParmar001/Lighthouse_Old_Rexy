import {strict as assert} from 'node:assert';
import {randomUUID} from 'node:crypto';
import {performance} from 'node:perf_hooks';
import {setTimeout as sleep} from 'node:timers/promises';

const url=new URL('/sync',process.argv[2]);
const code=randomUUID().slice(0,8).toUpperCase();
const count=Number(process.argv[3]||12);
assert(Number.isInteger(count)&&count>=1&&count<=12);
const clients=Array.from({length:count},(_,i)=>({avatar:i%4,size:count,code,x:0,z:0,yaw:0}));
const latencies=[];
async function update(p,join=false){
 const start=performance.now();
 const res=await fetch(url,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(p),signal:AbortSignal.timeout(5000)});
 const data=await res.json();
 assert.equal(res.status,200,JSON.stringify(data));
 if(join){
  const me=data.players.find(v=>v.seat===data.seat);
  Object.assign(p,{key:data.key,seat:data.seat,x:me.x,z:me.z});
 }else{
  latencies.push(performance.now()-start);
  assert.equal(new Set(data.players.map(v=>v.seat)).size,count);
  assert.equal(data.players.find(v=>v.seat===p.seat).x,p.x);
 }
 return data;
}
await Promise.all(clients.map(p=>update(p,true)));
for(let i=0;i<45;i++){
 await sleep(110);
 await Promise.all(clients.map(p=>{p.x+=i%16<8?.25:-.25;return update(p)}));
}
const final=await update(clients[0]);
for(const p of clients)assert.equal(final.players.find(v=>v.seat===p.seat).x,p.x);
latencies.sort((a,b)=>a-b);
console.log(count+' synchronized players, '+latencies.length+' replies, p95 '+latencies[Math.floor(latencies.length*.95)].toFixed(1)+' ms, max '+latencies.at(-1).toFixed(1)+' ms, Serverpod '+final.live);
