import {test} from 'node:test';
import assert from 'node:assert/strict';
import {brief,newCase,investigate,panel} from '../backend/nereus.mjs';
import {sweep} from '../engine/physics.mjs';
const setup=(size=2)=>{
 const players=new Map(Array.from({length:size},(_,i)=>[i,{seat:i,last:0,torch:true,lift:0}]));
 return {players,size,nereus:newCase()};
};
function hold(r,i,from){
 const m=brief(r).markers[i];
 for(let t=from;t<=from+3000;t+=250){
  for(const [id,p] of r.players)Object.assign(p,{last:t,x:m.x+id,z:m.z});
  investigate(r,r.players.get(0),null,t);
 }
}
test('five charts, east first, one award each, no early disclosure',()=>{
 const r=setup(),p=r.players.get(0);
 let step=0;
 for(const i of [3,10,0,12,1,7,4,2,11,13,6,5,8,9,14]){
  const view=brief(r);
  assert.equal(view.ending,null);
  assert(!view.markers[i].text);
  const now=100000+(step++)*5000;
  hold(r,i,now);
  const marker=brief(r).markers[i];
  assert.equal(marker.choices.length,3);
  const a={evidence:i,answer:r.nereus.order[i]};
  investigate(r,p,a,now+3010);investigate(r,p,a,now+3020);
  assert.equal(r.nereus.found.length,step);
  assert(brief(r).markers[i].question.endsWith('?'));
 }
 assert.match(brief(r).ending,/which one of you is next/);
});
test('solo scan, wrong answer, out-of-range attempts and interrupted holds',()=>{
 const r=setup(1),p=r.players.get(0);
 hold(r,10,1000);p.x=0;
 investigate(r,p,{evidence:10,answer:r.nereus.order[10]},4100);
 assert.deepEqual(r.nereus.found,[]);
 p.x=brief(r).markers[10].x;
 investigate(r,p,{evidence:10,answer:(r.nereus.order[10]+1)%3},4200);
 assert(!brief(r).markers[10].choices);
 const team=setup();team.players.get(1).torch=false;
 hold(team,3,5000);
 assert(!brief(team).markers[3].choices);
 team.players.get(1).torch=true;
 for(const q of team.players.values())q.last=8100;
 investigate(team,team.players.get(0),null,8100);
 for(const q of team.players.values())q.last=11500;
 investigate(team,team.players.get(0),null,11500);
 assert(!brief(team).markers[3].choices);
});
test('each site has space for two divers outside obstacles',()=>{
 for(const m of brief(setup()).markers){
  const safe=[];
  for(let dx=-3;dx<=3;dx++)for(let dz=-3;dz<=3;dz++){
   const x=m.x+dx,z=m.z+dz;
   const point=sweep({x,z,lift:0},x,z,0,null,null);
   if(Math.hypot(point.x-x,point.z-z)<.01)safe.push(point);
  }
  assert(safe.some(a=>safe.some(b=>Math.hypot(a.x-b.x,a.z-b.z)>3)),m.area);
 }
});

import {charts} from '../engine/atlas.mjs';
for(const size of [1,12])for(const choice of [0,1]){
 test(size+' divers, transit, artifacts and relay ending '+choice,()=>{
  const r=setup(size),p=r.players.get(0),c=r.nereus;
  const act=(action,d=p)=>investigate(r,d,action,clock++);
  let clock=100;
  hold(r,14,clock);clock+=3100;
  assert(!brief(r).markers[14].choices);
  Object.assign(p,{x:-3,z:24});
  act({travel:3});assert.equal(p.z,24);
  for(const k of [0,1,0,2,3,4]){
   if(c.found.length){
    assert.match(act({travel:k}),/Arrived/);
    assert.equal(p.x,charts[k].x);
   }
   for(const i of charts[k].sites){
    if(c.found.includes(i))continue;
    hold(r,i,clock);clock+=3100;
    act({evidence:i,answer:c.order[i]});
    assert(c.found.includes(i));
   }
   act({salvage:true});
   if(k===2){
    assert.match(act({travel:1}),/Arrived/);
    assert.match(act({travel:2}),/Arrived/);
   }
  }
  assert.equal(c.relics.length,5);
  act({resolve:choice});assert.equal(c.choice,undefined);
  for(let n=0;n<Math.min(size,2);n++){
   const d=r.players.get(n);
   assert(panel(r,d));
   const repair=(c.order[n]+c.order[14])%3;
   act({repair:(repair+1)%3},d);assert(panel(r,d));
   act({repair},d);act({repair},d);assert.equal(c.repairs.length,n+1);
  }
  act({resolve:choice});act({resolve:1-choice});
  assert.equal(c.choice,choice);
  assert.match(brief(r).epilogue,choice?/flood/:/transmit/);
 });
}
