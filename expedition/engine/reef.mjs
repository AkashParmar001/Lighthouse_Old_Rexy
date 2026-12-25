import * as T from 'three';
import {kit,surface} from './surfaces.mjs';
import {devices,boulders,ground,cavern,wreck} from './physics.mjs';

export function reef(level,scenery,group,obj){
 const gold='#df9746',iron='#194157',aqua='!#7ffff1';
 for(const [x,z,r] of boulders){
  const rock=group(scenery,x,ground(x,z),z);
  obj(rock,'rock','#306075',0,.18*r,0,r,r*1.06,r);
  for(let i=-2;i<=2;i++){
   const stalk=obj(rock,'spike',i%2?'#ed7866':'#ffba84',i*.18*r,r*.97,0,.19,.8+.4*Math.cos(i),.19);
   stalk.rotation.z=-i*.32;
  }
 }
 // Basalt grotto and the split hull of the rescue launch.
 for(const side of [-1,1]){
  for(let j=-3;j<=3;j++){
   const z=cavern[1]+j*2,u=cavern[0]+7*side;
   obj(scenery,'rock','#25465a',u,3,z,2.35,6,2.4).rotation.y=j;
   obj(scenery,'rock','#235469',u-3.6*side,9.6,z,5.6,1.55,2.6);
   for(let n=0;n<4;n++){
    const tip=obj(scenery,'spike',n===1?'!#50fbd6':'#147c8d',u-side*2,1+n*.25,z+.34*n,.21,1.25,.19);
    tip.rotation.z=side*(.45+n*.31);
   }
  }
 }
 for(const [name,kind,color] of [['timber','wood',0xbd804e],['iron','iron',0x9b8575]]){
  const hull=new T.Mesh(kit[name],new T.MeshStandardMaterial({color,...surface(kind)}));
  hull.position.set(wreck[0],0,wreck[1]);scenery.add(hull);
 }
 const jelly=Array.from({length:4},(_,i)=>{
  const base=group(level),tails=[];
  const bell=obj(base,'ball',i%2?'#ca69b0':'#499ac5',0,0,0,.78,.53,.78);
  obj(base,'ring',i%2?'!#ffb0dc':aqua,0,-.19,0,.74).rotation.x=Math.PI/2;
  for(let j=0;j<6;j++)tails.push(obj(base,'tube',aqua,.47*Math.sin(j*1.047),-.92,.47*Math.cos(j*1.047),.018,1.5,.018));
  return {base,bell,tails};
 });
 const models=devices.map(({x,z,dx,dz},id)=>{
  const base=group(level,x,ground(x,z),z);
  const icon=obj(base,'rock',id?aqua:'!#ffe295',0,4,0,.2,.38,.2);
  const ring=obj(base,'ring',id?aqua:'!#ffe295',0,.13,0,1.65);
  ring.rotation.x=Math.PI/2;
  if(!id){
   obj(base,'cube',iron,0,.65,0,2.1,1.1,1.25);
   const lid=group(base,0,1.2,-.62);
   obj(lid,'cube',gold,0,.2,.62,2.18,.45,1.3);
   for(const side of [-.76,.76])obj(base,'cube',gold,side,.69,0,.16,1.23,1.3);
   obj(base,'cube','!#ffd570',0,.89,.66,.32,.4,.12);
   const glow=obj(base,'cube',aqua,0,1.21,0,1.9,.06,1.1);
   return {lid,icon,glow};
  }
  base.rotation.y=Math.atan2(dx,dz);
  obj(base,'tube',iron,0,.84,0,.46,1.65,.46);
  obj(base,'ring',gold,0,2,0,1.45);
  const rotor=group(base,0,2,0);
  obj(rotor,'tube',gold,0,0,0,.32,.6,.32).rotation.x=Math.PI/2;
  for(let j=0;j<4;j++){
   const blade=group(rotor);blade.rotation.z=j*Math.PI/2;
   obj(blade,'cube','#58b6b6',.71,0,0,1,.36,.17).rotation.x=.4;
  }
  const bubbles=Array.from({length:18},()=>obj(base,'ball',aqua,0,0,0,.06));
  return {rotor,icon,bubbles};
 });
 const trail=Array.from({length:18},()=>obj(level,'ball','!#a0e6ef',0,0,0,.048));
 let next=0,last=0;
 return function animate(t,dt,active=[],player){
  jelly.forEach(({base,bell,tails},i)=>{
   const phase=t*.83+i*2;
   base.position.set(-64+10*Math.cos(phase*.22+i),4.8+Math.sin(phase),16+11*Math.sin(phase*.22+i));
   bell.scale.y=.52+.1*Math.sin(phase*2);
   tails.forEach((tail,j)=>tail.rotation.z=.26*Math.sin(phase*2+j*.4));
  });
  models.forEach(({rotor,lid,icon,bubbles,glow},i)=>{
   const on=active.includes(i);
   icon.visible=!on;icon.position.y=4+.18*Math.sin(t*2+i);
   if(lid){
    lid.rotation.x+=((on?-1.55:0)-lid.rotation.x)*(1-Math.exp(-6*dt));
    glow.visible=on;
   }else{
    rotor.rotation.z+=dt*(on?4.8:.18);
    bubbles.forEach((b,j)=>{
     b.visible=on;
     if(on)b.position.set(Math.sin(j*7)*1.4,1.8+Math.cos(j*3+t)*.7,(t*5+j*1.27)%22);
    });
   }
  });
  if(player&&player.speed>1&&t-last>.055){
   const b=trail[next++%trail.length];
   b.position.set(player.x,player.y,player.z);b.userData.born=last=t;
  }
  for(const b of trail){
   const age=t-b.userData.born;b.visible=age<.95;
   if(b.visible){b.position.y+=dt*1.6;b.scale.setScalar(.055*(1-age));}
  }
 };
}
