import {sweep,setFootprints} from '../engine/physics.mjs';
import {initialVault} from '../engine/vault.mjs';
import {sites} from '../lore.mjs';
import {setTimeout as wait} from 'node:timers/promises';

const vault=initialVault();
export async function loadMap(url){
 const res=await fetch(new URL('/collision.json',url));
 if(!res.ok)throw Error('Missing collision data');
 setFootprints(await res.json());
}

// Plan against the same collision volumes as the host. Replan after a
// collision with another diver rather than walking through the obstacle.
function path(start,x,z){
 const queue=[{...start,path:[]}],seen=new Set();
 while(queue.length&&seen.size<32000){
  const p=queue.pop();
  if(Math.hypot(p.x-x,p.z-z)<3)return p.path;
  for(const a of [-1,0,1])for(const b of [-1,0,1]){
   const u=p.x+a,v=p.z+b,key=Math.round(u)+','+Math.round(v);
   if(seen.has(key)||(!a&&!b))continue;
   const q=sweep(p,u,v,0,null,vault);
   if(Math.hypot(q.x-u,q.z-v)>.01)continue;
   seen.add(key);
   queue.push({...q,path:[...p.path,q],cost:p.path.length+1.4*Math.hypot(u-x,v-z)});
  }
  queue.sort((a,b)=>b.cost-a.cost);
 }
 throw Error('No route to '+x+','+z);
}
export async function swimTo(p,id,send){
 const [,x,z]=sites[id];
 for(let n=0;n<8;n++){
  if(Math.hypot(p.x-x,p.z-z)<=3)return;
  for(const q of path(p,x,z)){
   await wait(60);
   p.x=q.x;p.z=q.z;
   const state=await send(p),me=state.players.find(d=>d.seat===state.seat);
   p.x=me.x;p.z=me.z;
   if(Math.hypot(p.x-q.x,p.z-q.z)>.15)break;
  }
 }
 throw Error('Failed to reach '+sites[id][0]);
}
