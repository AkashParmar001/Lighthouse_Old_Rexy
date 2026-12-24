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
  const order=[0,2,1,3,4];
  assert.deepEqual(view.chapters.map(Boolean),charts.map((_,k)=>order.indexOf(k)<Math.floor(step/3)));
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
   const log=brief(r).chapters[k];
   assert.equal(log.length,5);
   assert(log.every(line=>line.trim().length>0));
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

test('shared voyage, equipment gates, stale commands, reserve and all twelve landfalls',()=>{
 const r=setup(12);
 const view=()=>brief(r).voyage;
 const send=a=>{
  const p=r.players.get(view().version%12);
  const {anchor:[x,z],depth}=view();
  Object.assign(p,{x,z,lift:a.move!==undefined||!depth?5:0});
  return investigate(r,p,{voyage:{version:view().version,...a}},100);
 };
 assert.match(investigate(r,r.players.get(0),{voyage:{version:0,move:1}},100),/surface/);
 const move=move=>send({move});
 const solve=(tool,label)=>{
  send({tool});
  const answer=view().choices.indexOf(label);
  assert(answer>=0);
  assert.match(send({answer}),/Recovered/);
 };
 move(11);assert.equal(view().site,0);
 move(4);assert.match(send({tool:'Line cutter'}),/Missing/);
 move('return');assert.match(send({version:0,move:1}),/updated/);
 solve('Notebook','Salt line');
 move(1);solve('Compass','South');
 move(3);solve('Prism','Blue');
 move(0);move(2);solve('Compass','090°');
 move(0);move(4);solve('Line cutter','Free the anchor line');
 move(7);solve('Slate','18');
 move('return');move(5);solve('Prism','White inspection lamp');
 move(8);solve('Hydrophone','20 seconds');
 move(11);assert.match(view().detail,/Seal/);
 move('return');move(3);move(6);solve('Camera','10');
 move(9);solve('Winch','4');
 move(10);solve('Heat shield','12');
 assert.match(move(11),/Reserve/);
 move('return');assert.equal(view().air,100);
 move(5);move(8);move(11);solve('Acoustic key','23');
 assert.equal(view().count,12);
 assert.match(view().detail,/Leela/);
});

test('voyage requires a nearby diver, reserves air and rejects replayed answers',()=>{
 const r=setup(1),p=r.players.get(0);
 const view=()=>brief(r).voyage;
 const send=a=>investigate(r,p,{voyage:{version:view().version,...a}},100);
 p.lift=5;
 p.emergency=true;
 assert.match(send({move:4}),/Recover/);
 p.emergency=false;
 send({move:4});
 const [x,z]=view().anchor;
 assert.match(send({tool:'Line cutter'}),/within 5/);
 Object.assign(p,{x,z,lift:0});
 r.nereus.voyage.done=[0,1,3];
 send({tool:'Line cutter'});
 const {choices,version,air}=view();
 const wrong=choices.indexOf('Cut the tail');
 assert(wrong>=0);
 assert.match(send({answer:wrong}),/No match/);
 assert.equal(view().air,air-5);
 assert.match(send({version,answer:wrong}),/updated/);
 assert.equal(view().air,air-5);
 assert.equal(view().choices,null);
 assert.equal(view().count,3);
});

test('linked expedition waits for both trails whichever finishes first',()=>{
 for(const first of ['records','register']){
  const r=setup(1),c=r.nereus,p=r.players.get(0);
  c.linked=true;
  c.found=Array.from({length:14},(_,i)=>i);
  c.voyage={site:11,air:50,version:0,done:Array.from({length:11},(_,i)=>i)};
  const register=()=>{
   Object.assign(p,{x:-55,z:-55,lift:0});
   investigate(r,p,{voyage:{version:0,tool:'Acoustic key'}},5000);
   const answer=brief(r).voyage.choices.indexOf('23');
   investigate(r,p,{voyage:{version:1,answer}},5001);
  };
  const records=()=>{
   hold(r,14,1000);
   investigate(r,p,{evidence:14,answer:c.order[14]},4100);
  };
  (first==='register'?register:records)();
  assert.equal(brief(r).ending,null);
  assert.equal(panel(r,p),undefined);
  (first==='register'?records:register)();
  assert.match(brief(r).ending,/two ferry tickets/);
  assert(panel(r,p));
 }
});
