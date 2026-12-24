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
