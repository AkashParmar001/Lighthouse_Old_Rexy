import {test} from 'node:test';
import assert from 'node:assert/strict';
import {motion,swim,sweep,cameraArm,interact,flow} from '../engine/physics.mjs';

test('drag, lift, bounds and frame-rate independence',()=>{
 function run(fps){
  const body=motion();
  let p={x:60,z:60};
  for(let i=0;i<fps;i++)p=swim(body,p.x,p.z,1,0,1,1/fps);
  assert(body.vx>8&&body.lift>3);
  const end=swim(body,p.x,p.z,0,0,-1,2);
  assert(end.x>p.x&&body.vx<.01);
  assert.equal(body.lift,0);
  return end.x;
 }
 assert(Math.abs(run(30)-run(120))<.08);
 const b=motion();
 assert.equal(swim(b,85,85,1,0,1,2).x,86);
 assert.equal(b.lift,5);
});

test('swept collisions block solid pillars and permit sliding',()=>{
 const direct=sweep({x:6,z:9},6,-8,0);
 assert(direct.z>1.2);
 const slide=sweep({x:6.6,z:3},6.6,0,0);
 assert(slide.x>7);
 assert(cameraArm(6,3,2.55,0,-9,3)<1);
});

test('swim over low obstacles, settle on top and dive away',()=>{
 const low=sweep({x:10,z:21},10,10,0);
 assert(low.z>17);
 const high=sweep({x:10,z:21,lift:5},10,15,5);
 assert(Math.abs(high.z-15)<1e-8);
 const landed=sweep(high,10,15,0);
 assert(landed.lift>2&&landed.x===10);
 assert.equal(sweep(landed,10,9,0).lift,0);
});

test('one shared key, proximity, activation and directional flow',()=>{
 const room={ending:null},p={x:12,z:23,bag:[]},q={x:0,z:16,bag:[]};
 assert.match(interact(room,p,0),/closer/);
 assert.match(interact(room,p,1),/chest/);
 assert.equal(flow(14,23,room.devices)[0],0);
 interact(room,q,0);interact(room,q,0);
 assert.deepEqual(q.bag,['Tide key']);
 interact(room,p,1);
 assert(flow(14,23,room.devices)[0]>3);
 assert.deepEqual(flow(60,60,room.devices),[0,0]);
 const moved=swim(motion(),14,23,0,0,0,1,room.devices);
 assert(moved.x>16);
 assert.deepEqual(room.devices,[0,1]);
});
import {initialVault,simulate,perform,separate,breathe,available} from '../engine/vault.mjs';
test('carry, drop, pass, throw and recover the core, break crate, unlock passage',()=>{
 const v=initialVault(),a={seat:0,x:-4.5,z:26,yaw:0,bag:[]},b={...a,seat:1,z:27};
 const crew=[a,b],act=(op,p=a)=>perform(v,p,crew,op,100);
 act('grab');act('grab',b);assert.equal(v.core.owner,0);
 act('drop');act('grab',b);assert.equal(v.core.owner,1);
 act('throw',b);simulate(v,crew,600);assert(v.broken);
 assert.equal(v.core.owner,null);
 a.z=30;act('grab');a.z=34;simulate(v,crew,800);
 assert.equal(v.core.owner,0);
 assert(sweep(a,a.x,41,0,null,v).z<37);
 act('unlock');assert(!v.open);
 act('torch');act('unlock');assert(v.open);
 assert(sweep(a,a.x,41,0,null,v).z>40);
 act('equip');assert(!a.tank);
 a.z=41;act('equip');act('equip');assert.equal(a.bag.length,1);
 assert(sweep(a,a.x,46,0,null,v).z<42);
 assert(!available(v,b).includes('grab'));
});
test('air consumption, buddy transfer, emergency ascent, equipment and disconnect',()=>{
 const v=initialVault(),a={x:0,z:27,seat:0,air:90},b={...a,seat:1,air:1};
 separate(a,[b],v);assert(Math.hypot(a.x-b.x,a.z-b.z)>=1.23);
 perform(v,a,[a,b],'air',0);assert.equal(b.air,26);assert.equal(a.air,65);
 breathe(b,100,50);assert(b.emergency);
 b.lift=5;breathe(b,2,0);assert(!b.emergency);
 const diver={air:100},equipped={air:100,tank:true};
 breathe(diver,20,20);breathe(equipped,20,20);assert(Math.abs((100-diver.air)-2*(100-equipped.air))<1e-6);
 v.core.owner=1;simulate(v,[a],1000);assert.equal(v.core.owner,null);
});
test('new landmarks have valid collision solids and clear spawn',()=>{
 assert(sweep({x:-65,z:-10}, -65,-25,0).z > -19.5); // chapel altar at (-65, -19.2)
 assert(sweep({x:-45,z:-60}, -45,-75,0).z > -69);   // lighthouse tower at (-45, -69)
});
