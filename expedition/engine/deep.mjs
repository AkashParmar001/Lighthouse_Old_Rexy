import * as T from 'three';
import {ground} from './physics.mjs';
import {vaultX as X} from './vault.mjs';

let audio,bus,muted=false;
export function sound(toggle=false){
 if(!window.AudioContext)return false;
 if(!audio){
  audio=new AudioContext();
  bus=audio.createGain();bus.connect(audio.destination);
 }
 if(toggle)muted=!muted;
 bus.gain.value=muted?0:.6;
 if(audio.state==='suspended')audio.resume().catch(()=>{});
 return !muted;
}
export function gameAudio(){return audio}
function tone(hz,duration,pan,gain=.15,end=hz*1.01){
 if(!audio||muted)return;
 const start=audio.currentTime;
 const source=audio.createOscillator(),amp=audio.createGain(),position=audio.createStereoPanner();
 position.pan.value=Math.min(1,Math.max(-1,pan));
 source.frequency.value=hz;source.frequency.exponentialRampToValueAtTime(end,start+duration);
 amp.gain.setValueAtTime(0,start);amp.gain.linearRampToValueAtTime(gain,start+.022);
 amp.gain.exponentialRampToValueAtTime(.0001,start+duration);
 source.connect(amp).connect(position).connect(bus);
 source.start();source.stop(start+duration);
}

export function chamber(level,group,obj){
 const gold='#dc9959',slate='#18425b',jade='!#57ffe6',pearl='!#fff4ba';
 const gate=group(level,X,ground(X,37),37);
 const cube=(base,color,x,y,z,w,h,d)=>obj(base,'cube',color,x,y,z,w,h,d);
 const doors=[];
 for(const side of [-1,1]){
  cube(gate,slate,3.5*side,4,5,1,11,11);
  for(let i=0;i<4;i++){
   const p=group(gate,3.52*side,0,i*3);
   obj(p,'tube','#266273',0,4,0,.86,10,.86);
   for(const y of [1,6.5,7])obj(p,'tube',gold,0,y,0,.91,.26,.91);
   obj(p,'rock',jade,0,8.6,0,.46,1.45,.46);
  }
  const leaf=group(gate,side*1.62,0,0);doors.push(leaf);
  cube(leaf,'#173b54',0,3.6,0,3.26,10,.76);
  for(const x of [-1.4,1.4])cube(leaf,gold,x,4,-.44,.12,9,.12);
  for(let i=0;i<5;i++)cube(leaf,i===2?jade:gold,0,i*1.35+.5,-.47,2.35,.095,.13).rotation.z=.45*side;
 }
 cube(gate,slate,0,4,10.3,8,11,1);
 const lintel=cube(gate,slate,0,8.6,0,9,1.6,1.6);
 const seal=group(gate,0,3.25,-.65);
 for(const r of [1.1,1.42,1.54])obj(seal,'ring',r===1.42?pearl:gold,0,0,0,r);
 const rune=obj(seal,'rock',jade,0,0,-.2,.42,.86,.42);
 const crate=group(level,X,ground(X,32)+1.55,32);
 const shards=[];
 for(let i=0;i<7;i++){
  const plank=cube(crate,i%2?'#975644':'#c87e4c',(i-3)*.42,0,0,.39,3,1.75);
  shards.push(plank);
 }
 for(const side of [-1,1]){
  shards.push(cube(crate,gold,0,side*1.18,0,3.15,.19,1.96));
  shards.push(cube(crate,'#593f3e',0,0,-.98,3.6,.23,.13));shards.at(-1).rotation.z=side*.7;
 }
 const core=group(level,X,ground(X,27)+1.8,27);
 obj(core,'rock',jade,0,0,0,.43,.75,.43);
 for(let i=0;i<3;i++)obj(core,'ring',i?gold:pearl,0,0,0,.68).rotation.y=i*1.04;
 const lamp=new T.PointLight(0x33ffd9,12,6);core.add(lamp);
 const station=group(level,X,ground(X,43),43);
 obj(station,'tube',slate,0,.45,0,1.65,1,1.65);
 for(const s of [-1,1]){
  obj(station,'tube',gold,s*.43,2,0,.38,2.1,.38);
  obj(station,'ball',jade,s*.43,3.1,0,.31,.24,.31);
 }
 obj(station,'ring',jade,0,2,0,1.75);
 const spots=Array.from({length:3},()=>{
  const light=new T.SpotLight(0xffe8a4,0,21,.48,.64,1.35);
  level.add(light,light.target);
  return light;
 });
 const ray=group(level,X+3,4,28);
 obj(ray,'ball','#164b74',0,0,0,.95,.28,1.4);
 obj(ray,'ball',jade,0,.18,.25,.35,.12,.65);
 const wings=[];
 for(const side of [-1,1]){
  const wing=group(ray,side*.52,0,0);wings.push(wing);
  obj(wing,'spike','#2687a2',side*1.03,0,0,1.12,2.85,.16).rotation.set(Math.PI/2,0,-side*Math.PI/2);
  obj(wing,'ball',jade,side*1.76,.05,0,.16,.075,.24);
  obj(ray,'ball',pearl,side*.48,.095,1,.1);
 }
 obj(ray,'spike','#186581',0,0,-2,.11,2.6,.11).rotation.x=-Math.PI/2;
 let blast=null,lastOpen=false,lastSound=0,lastAir=0,previous=null;
 const focus=new T.Vector3();
 return function update(state,t,dt,viewer){
  const v=state.vault;if(!v)return;
  const {players}=state,c=v.core;
  const p=players.find(o=>o.seat===c.owner);
  const x=p?.x??c.x,z=p?.z??c.z;
  const h=p?.lift??c.lift;
  focus.set(x+(p?Math.cos(p.yaw)*.87:0),ground(x,z)+1.85+h+.16*Math.sin(3*t),z-(p?Math.sin(p.yaw)*.87:0));
  core.visible=!v.open;core.position.lerp(focus,1-Math.exp(-dt*19));core.rotation.y=t*1.9;
  const spatial=(x,z,hz,duration,volume,end)=>{
   const a=x-viewer.x,b=z-viewer.z;
   tone(hz,duration,(a*Math.cos(viewer.heading)-b*Math.sin(viewer.heading))/8,volume/(1+Math.hypot(a,b)*.13),end);
  };
  if(previous!==c.owner&&!v.open)spatial(x,z,640,.55,.28,previous===null?1024:220);
  previous=c.owner;
  if(v.broken&&blast===null){
   blast=t;
   spatial(X,32,164,.68,.65,32);
   for(let i=0;i<8;i++)spatial(X+i-4,32,510+i*71,.18+i*.025,.06,75);
  }
  if(blast!==null){
   const age=t-blast;
   shards.forEach((m,i)=>{
    m.position.y=Math.max(-1.6,age*(3+i%4)-5*age*age);
    m.position.x=(i%2?1:-1)*(1+Math.min(age*3,2.3))*(.65+i%3*.23);
    m.rotation.z=(i%2?1:-1)*Math.min(age*4,Math.PI/2);
    m.scale.setScalar(Math.max(0,1-age*.36));
   });
   crate.visible=age<2.8;
  }
  if(v.open&&!lastOpen){
   for(const hz of [196,294,392,494])spatial(X,37,hz,2.7,.24);
   lastOpen=true;
  }
  const lights=players.filter(a=>a.torch).sort((a,b)=>Math.hypot(a.x-viewer.x,a.z-viewer.z)-Math.hypot(b.x-viewer.x,b.z-viewer.z));
  spots.forEach((light,i)=>{
   const a=lights[i];light.intensity=a?78:0;
   if(a){
    const y=ground(a.x,a.z)+3.18+(a.lift||0);
    light.position.set(a.x,y,a.z);
    light.target.position.set(a.x+Math.sin(a.yaw)*9,y-2,a.z+Math.cos(a.yaw)*9);
   }
  });
  rune.visible=lights.some(a=>Math.hypot(a.x-X,a.z-37)<8);
  rune.rotation.y=t;seal.visible=!v.open;
  // Lift the entire header above the highest trailing camera.
  for(const leaf of doors)leaf.position.y+=(Number(v.open)*22-leaf.position.y)*(1-Math.exp(-dt*1.55));
  lintel.position.y=8.6+doors[0].position.y;
  const close=players.find(a=>Math.hypot(a.x-ray.position.x,a.z-ray.position.z)<4);
  const lure=lights.find(a=>Math.hypot(a.x-X,a.z-33)<17);
  const flee=close&&!close.torch;
  const tx=flee?X+7:lure?X+1.8:X+Math.sin(t*.46)*5;
  const tz=flee?29:lure?(v.open?42:v.broken?36:31):29+Math.cos(t*.46)*4;
  const speed=flee?6:lure?4:2.3;
  const angle=Math.atan2(tx-ray.position.x,tz-ray.position.z);
  ray.rotation.y+=Math.sin(angle-ray.rotation.y)*dt*4;
  if(Math.hypot(tx-ray.position.x,tz-ray.position.z)>.6){
   ray.position.x+=speed*dt*Math.sin(ray.rotation.y);
   ray.position.z+=speed*dt*Math.cos(ray.rotation.y);
  }
  ray.position.y=5.4+.7*Math.sin(t*1.5)+(flee?1:0)+Math.max(0,1-Math.hypot(viewer.x-ray.position.x,viewer.z-ray.position.z)/10)*6;
  wings.forEach((w,i)=>w.rotation.z=(i?1:-1)*.4*Math.sin(t*3));
  if(t-lastSound>3.2){
   lastSound=t;spatial(ray.position.x,ray.position.z,440,1,.16,740);
   for(const id of state.devices||[])if(id)spatial(id===1?12:-12,21,84,2,.13,62);
  }
  if(t-lastAir>1.45){
   lastAir=t;
   tone(viewer.air<20?560:125,.42,0,.046,viewer.air<20?620:65);
  }
 };
}
