import assert from 'node:assert/strict';
import {fork} from 'node:child_process';
import {once} from 'node:events';
import {randomUUID} from 'node:crypto';
import {roles} from '../specialties.mjs';
import {fileURLToPath} from 'node:url';
import './offline-only.cjs';

async function run(fallback){
 const guard=fileURLToPath(new URL('./offline-only.cjs',import.meta.url)).replaceAll(String.fromCharCode(92),'/');
 const host=fork(new URL('../server.mjs',import.meta.url),['127.0.0.1','0'],{
  env:{...process.env,NODE_OPTIONS:'--require="'+guard+'"',ECHO_DISABLE_MODEL:fallback?'1':'0'}
 });
 try{
  const [port]=await once(host,'message',{signal:AbortSignal.timeout(15000)});
  const base='http://127.0.0.1:'+port,code=randomUUID().slice(0,8).toUpperCase();
  const team=roles.map((_,seat)=>({code,specialty:seat,avatar:seat%4,size:12,x:0,z:21,yaw:0}));
  async function post(p,ask,status=200){
   const res=await fetch(base+(ask?'/echo':'/sync'),{method:'POST',headers:{'content-type':'application/json'},
    body:JSON.stringify({...p,ask}),signal:AbortSignal.timeout(28000)});
   const data=await res.json();
   assert.equal(res.status,status,'unexpected HTTP '+res.status);
   return data;
  }
  await Promise.all(team.map(async(p,i)=>{
   const data=await post(p);
   assert.equal(data.seat,i);
   p.key=data.key;
   const me=data.players.find(v=>v.seat===i);p.x=me.x;p.z=me.z;
  }));
  const batch=q=>Promise.all(team.map((p,i)=>post(p,{id:-1,question:q(i)})));
  const skills=await batch(()=> 'What is my role?');
  skills.forEach((v,i)=>assert(v.text.includes(roles[i][0])&&v.text.includes(roles[i][1])));
  const start=performance.now();
  const queries=i=>'Tell me about the old city number '+i;
  const motion=(async()=>{
   const timings=[];
   for(let turn=0;turn<20;turn++){
    const tick=performance.now();
    await Promise.all(team.map(async p=>{
     p.x+=turn%2?-.12:.12;
     const frame=await post(p);
     assert.equal(frame.players.length,12);
     assert.equal(frame.live,!!process.env.LUMA_LOCAL_KEY);
     assert(frame.players.some(a=>a.seat===p.specialty&&Number.isFinite(a.x)));
    }));
    timings.push(performance.now()-tick);
    await new Promise(done=>setTimeout(done,110));
   }
   console.log('240 movement replies, slowest group ms',Math.round(Math.max(...timings)));
  })();
  const results=await batch(queries);
  const elapsed=Math.round(performance.now()-start);
  assert(results.every(r=>r.mode===(fallback?'Field guide':'Local AI')&&r.text.length>0));
  await batch(queries);
  const plans=await batch(()=> 'Who is on my team?');
  assert(plans.every(r=>r.text.includes('Pair with')));
  const summaries=await batch(()=> 'What do you remember?');
  assert(summaries.every(r=>r.text.includes('your team')));
  await motion;
  const status=await (await fetch(base+'/echo-health')).json();
  assert.equal(status.starts,fallback?0:1);
  if(!fallback){assert.equal(status.completed,12);assert.equal(status.hits,12)}
  if(!fallback){
   const result=await post(team[0],{id:-1,question:'What was this place like before?'});
   assert.equal(result.mode,'Local AI');
   assert.equal(result.topic,'past');
  }
  const frame=await post(team[0]);
  assert.equal(frame.players.length,12);
  assert(frame.players.every(p=>!p.recall&&!p.lastTopic&&!p.talks));
  await post(team[0],{id:-1,question:'x'.repeat(121)},400);
  await post({...team[0],key:'invalid'},{id:-1,topic:'team'},400);
  for(let i=0;i<=12;i++){
   const r=await fetch(base+'/echo',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({...team[0],ask:{id:-1,topic:'team'}})});
   if(r.status===429)break;
   assert(i<12);
  }
  console.log('PASS',fallback?'fallback':'model','12 concurrent players, 60 replies, classification batch ms',elapsed,'live',frame.live,status);
 }finally{host.kill()}
}
await run(true);
await run(false);
