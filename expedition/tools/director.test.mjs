import {test} from 'node:test';
import {strict as assert} from 'node:assert';
import {sites} from '../lore.mjs';
import {direct,discover,guide,tune,useSkill} from '../ai/director.mjs';

for(let a=0;a<4;a++){
 test('adaptive relay for role '+a,()=>{
  const p={avatar:a,seat:a,bag:[],x:0,z:0},q={avatar:(a+1)%4,seat:(a+1)%4,bag:[],x:0,z:0};
  const r={players:new Map([[1,p],[2,q]]),ending:null,book:[{id:1,choice:0,seat:a}]};
  discover(r,p,1,0,0);direct(r,0);
  assert.match(useSkill(r,p,100),/within/);
  direct(r,120001);assert.equal(r.level,3);
  for(const v of [p,q]){
   const task=guide(r,v,120001);
   [,v.x,v.z]=sites[task.target];
  }
  useSkill(r,p,120002);const expiry=r.relay.until;
  direct(r,expiry+1);assert.equal(r.relay.misses,1);
  useSkill(r,p,expiry+2);useSkill(r,q,expiry+3);
  assert(r.relay.solved);assert(p.bag.includes('Pearl of dawn'));
  r.book.push({id:4},{id:0});p.x=p.z=0;
  tune(r,p,0,expiry+4);assert.equal(r.notes,0);
  for(const note of [1,4,0])tune(r,p,note,expiry+5);
  assert(r.song);assert(q.bag.includes('Luma music box'));
  for(const id of [2,3,5,6,7,8,9,10])r.book.push({id,choice:0});
  assert.equal(guide(r,p,expiry+6).target,11);
 });
}

test('all twelve roles apply their own relay effects',()=>{
 for(let seat=0;seat<12;seat++){
  const p={seat,avatar:seat%4,bag:[],air:40,x:sites[0][1],z:sites[0][2]};
  const q={seat:(seat+1)%12,air:10,bag:[],x:0,z:0};
  const relay={tasks:[{seat,id:0},{seat:q.seat,id:1}],misses:0};
  const r={relay,book:[{id:0}],players:new Map([[1,p],[2,q]]),ending:null,level:0};
  useSkill(r,p,100);
  const checks=[relay.chart,relay.until===45100,relay.decoded,relay.until===70100,
   relay.survey,p.tank,relay.melody,q.air===100,relay.tracking,p.air===60&&q.air===30,
   relay.amplified,p.torch&&q.torch];
  assert.equal(checks[seat],true,'skill '+seat);
  assert.match(useSkill(r,p,101),/already armed/);
 }
});

import {activity,remember} from '../ai/coach.mjs';
import {answer} from '../echo.mjs';

const crewRoom=()=>{
 const players=new Map(Array.from({length:12},(_,seat)=>[seat,{
  seat,avatar:seat%4,air:50,bag:[],activeAt:100,x:0,z:0
 }]));
 return {players,book:[{id:1,choice:0,by:0,seat:0}],ending:null};
};
test('idle and departed divers yield mission tasks to active crew',()=>{
 const r=crewRoom();
 direct(r,100);
 const old=r.relay.tasks.map(t=>t.seat);
 for(const p of r.players.values())p.activeAt=50000;
 r.players.get(old[0]).activeAt=100;
 r.players.delete(old[1]);
 direct(r,50001);
 assert.equal(r.relay.tasks.length,2);
 assert(!r.relay.tasks.some(t=>old.includes(t.seat)));
 r.relay.misses=3;direct(r,50002);
 assert.equal(r.level,3);
});
test('generated signal puzzle requires proximity, teamwork and only rewards once',async()=>{
 const r=crewRoom(),a=r.players.get(0);
 activity(r,a,100,true);
 const m=r.ai.puzzle;
 assert.equal(new Set(m.tasks.map(t=>t.id)).size,3);
 for(const t of m.tasks){
  const p=r.players.get(t.seat);
  const ask=()=>answer(r,p,{id:-1,topic:'puzzle'});
  p.x=85;p.z=85;await ask();assert.equal(t.ready,false);
  [,p.x,p.z]=sites[t.id];await ask();assert(t.ready);
 }
 assert(m.done);assert([...r.players.values()].every(p=>p.air===100));
 a.air=18;await answer(r,a,{id:-1,topic:'puzzle'});assert.equal(a.air,18);
});
test('private summaries, progressive hints, seven local witness voices and invalid input',async()=>{
 const r=crewRoom(),p=r.players.get(0);
 activity(r,p,101,true);
 const hints=new Set();
 for(let i=0;i<40;i++){
  const result=await answer(r,p,{id:-1,question:'I am stuck'});
  remember(r,p,-1,result,101+i);hints.add(result.text);
 }
 assert.equal(hints.size,4);
 assert.equal(p.recall.length,8);assert.equal(r.ai.events.length,32);
 assert(!JSON.stringify(r.ai).includes('I am stuck'));
 assert(!r.players.get(1).recall);
 const names=new Set();
 for(let id=0;id<7;id++){
  [,p.x,p.z]=sites[id];
  const reply=await answer(r,p,{id,topic:'past'});
  names.add(reply.name);
  p.lastTopic={[id]:'past'};
  const follow=await answer(r,p,{id,question:'Tell me more'});
  assert.equal(follow.topic,'past');
  assert.notEqual(follow.text,reply.text);
 }
 assert.equal(names.size,7);
 assert.equal(await answer(r,p,{id:-1,topic:'__proto__'}),null);
 assert.equal(await answer(r,p,{id:7,topic:'past'}),null);
});
