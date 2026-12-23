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
