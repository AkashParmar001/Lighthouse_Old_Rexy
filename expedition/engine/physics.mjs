import {places} from '../lore.mjs';

export const ground=(x,z)=>.7*Math.sin(x*.15)*Math.cos(z*.11)+.32*Math.sin((x+z)*.26);
export const arches=[[-27,-12,.55],[21,-17,-.6],[18,28,.5],[-32,39,1.2],[52,4,.1],[-12,-51,-.2]];
export const boulders=[[-10,12,2.5],[10,15,2.8],[-18,-30,3],[28,-25,2.8],[25,46,3.4],[-42,32,2.7],[6,-48,3.2]];
export const devices=[
 {name:'Salvage chest',x:0,z:14},
 {name:'East turbine',x:12,z:21,dx: .77,dz: .64},
 {name:'West turbine',x:-12,z:21,dx:-.98,dz:-.2}
];
// Spacing leaves a navigable channel beneath the arch and through the wreck.
export const cavern=[-70,20],wreck=[20,48];
const solids=[];
let custom=[];
export function setFootprints(cells){custom=cells}
const walls=[{x:-4.5,z:43,r:1.5,h:3.4}];
for(let z=37;z<=47;z++)for(const x of [-8,-1])walls.push({x,z,r:.68,h:11});
for(let x=-8;x<=-1;x++)walls.push({x,z:47,r:.68,h:11});
const door=Array.from({length:7},(_,i)=>({x:i-7.5,z:37,r:.62,h:11}));
const crate=[{x:-4.5,z:32,r:1.35,h:3.7}];
function obstacles(x,z,range,vault){
 const local=custom.length?solids.concat(custom.filter(s=>Math.abs(s.x-x)<range&&Math.abs(s.z-z)<range)):solids;
 if(!vault||Math.abs(x+4.5)>range+4||z<31-range||z>48+range)return local;
 return local.concat(walls,vault.open?[]:door,vault.broken?[]:crate);
}
function solid(x,z,r=.75,h=12){solids.push({x,z,r,h})}
for(const side of [-1,1]){
 for(let j=-3;j<=3;j++)solid(cavern[0]+side*7,cavern[1]+j*2,2.1,9);
 for(let j=-3;j<=3;j++)if(j!==0)solid(wreck[0]+j*2,wreck[1]+side*5,.63,3.5);
}
for(const [x,z,r] of boulders)solid(x,z,r*.9,r*1.25);
for(const d of devices)solid(d.x,d.z,.92,d.dx?3.4:1.7);
for(const [x,z,a] of arches){
 for(let j=-2;j<=2;j++)solid(x+5*j*Math.cos(a),z-5*j*Math.sin(a),.79,j===2?3:7.6);
}
places.forEach(({id,x,z,model})=>{
 if(model)return;
 if(id==='bell')for(const i of [-1,1])for(const j of [-1,1])solid(x+2.6*i,z+2.6*j);
 if(id==='wreck'){
  for(let i=-7;i<=7;i+=2)solid(x+i,z-4,2.25,2.8);
  solid(x,z-4,.55);
 }
 if(id==='gate')for(const i of [-7,7])solid(x+i,z);
 if(id==='archives')for(let i=-2;i<=2;i++)solid(x+i*3,z-4);
 if(id==='chapel'){
  for(const u of [-4.5,4.5])for(const v of [-2.5,2.5])solid(x+u,z+v);
  solid(x,z-4.2,1.8,2.5);
 }
 if(id==='market')for(const [u,v] of [[-5,-3],[5,-3],[0,-5.5]])solid(x+u,z+v);
 if(id==='theatre'){
  solid(x-5.5,z-4);solid(x+5.5,z-4);
  solid(x,z-2.5,.5,3);
 }
 if(id==='station')for(const u of [-4,4])for(const v of [-4,2])solid(x+u,z+v);
 if(id==='lighthouse')solid(x,z-4,3.5,18);
 if(id==='observatory')for(let i=0;i<8;i++)solid(x+6*Math.cos(i*Math.PI/4),z+6*Math.sin(i*Math.PI/4));
});
export const maxLift=5;
const clamp=(n,min,max)=>Math.max(min,Math.min(max,n));
export const motion=()=>({vx:0,vz:0,vy:0,lift:0,current:0});
export function flow(x,z,devicesOn=[]){
 let vx=0,vz=0;
 for(const id of devicesOn){
  const d=devices[id];
  if(!d?.dx)continue;
  const u=x-d.x,v=z-d.z,along=u*d.dx+v*d.dz,across=u*d.dz-v*d.dx;
  if(along< -3||along>24||Math.abs(across)>4)continue;
  const strength=5*(1-(across/4)**2)*Math.min(1,(24-along)/5,(along+3)/2);
  vx+=d.dx*strength;vz+=d.dz*strength;
 }
 return [vx,vz];
}

// Sweep small segments on both ends of the connection. Remove inward
// velocity at contact, retaining the tangential component for sliding.
export function sweep(start,x,z,lift,velocity,vault){
 let u=start.x,v=start.z;
 const dx=x-u,dz=z-v,steps=Math.max(1,Math.ceil(Math.hypot(dx,dz)/.2));
 const nearby=obstacles(u,v,Math.hypot(dx,dz)+2,vault);
 const initial=start.lift??0;
 let safeLift=initial;
 for(let i=1;i<=steps;i++){
  u+=dx/steps;v+=dz/steps;
  const requested=initial+(lift-initial)*i/steps;
  let floor=0;
  for(const s of nearby){
   if(safeLift+1.05>s.h&&(u-s.x)**2+(v-s.z)**2<(s.r+.51)**2)
    floor=Math.max(floor,s.h-1.05+.002);
  }
  safeLift=Math.max(floor,requested);
  const feet=1.05+safeLift;
  for(const s of nearby){
   const a=u-s.x,b=v-s.z,r=s.r+.51;
   if(feet>s.h||a*a+b*b>=r*r)continue;
   const length=Math.hypot(a,b);
   const nx=length?a/length:1,nz=length?b/length:0;
   u=s.x+nx*r;v=s.z+nz*r;
   if(velocity){
    const inward=Math.min(0,velocity.vx*nx+velocity.vz*nz);
    velocity.vx-=inward*nx;velocity.vz-=inward*nz;
   }
  }
 }
 return {x:clamp(u,-86,86),z:clamp(v,-86,86),lift:safeLift};
}
export function swim(body,x,z,dx,dz,vertical,dt,active,vault){
 const steps=Math.ceil(dt*90);
 for(let i=0;i<steps;i++){
  const h=dt/steps;
  const [cx,cz]=flow(x,z,active);
  body.current=Math.hypot(cx,cz);
  const response=1-Math.exp(-h*(dx||dz?6:4.6));
  body.vx+=(dx*9+cx-body.vx)*response;
  body.vz+=(dz*9+cz-body.vz)*response;
  body.vy+=(vertical*4-body.vy)*(1-Math.exp(-7*h));
  const lift=clamp(body.lift+body.vy*h,0,maxLift);
  if(lift===0||lift===maxLift)body.vy=0;
  const next=sweep({x,z,lift:body.lift},x+body.vx*h,z+body.vz*h,lift,body,vault);
  if(next.lift>lift)body.vy=0;
  body.lift=next.lift;
  x=next.x;z=next.z;
 }
 return {x,z};
}
export function cameraArm(x,z,height,dx,dz,dy,vault){
 let arm=1;
 const eye=ground(x,z)+height;
 for(const s of obstacles(x,z,12,vault)){
  const t=clamp(((s.x-x)*dx+(s.z-z)*dz)/(dx*dx+dz*dz),0,1);
  if(t>=arm||eye+t*dy>ground(s.x,s.z)+s.h+.35)continue;
  const d=Math.hypot(x+t*dx-s.x,z+t*dz-s.z);
  if(d<s.r+.35)arm=Math.max(.32,t-(s.r+.4)/Math.hypot(dx,dz));
 }
 return arm;
}
export function interact(room,p,id){
 if(!Number.isInteger(id)||!devices[id]||room.ending!==null)return 'Unavailable';
 const d=devices[id];
 if(Math.hypot(p.x-d.x,p.z-d.z,p.lift||0)>4)return 'Move closer and dive down.';
 const active=room.devices??=[];
 if(active.includes(id))return id?'This current is already running.':'The crew has the tide key.';
 if(id&&!active.includes(0))return 'Find the gold chest north of the arrival point.';
 active.push(id);
 if(!id)p.bag.push('Tide key');
 return id?'Turbine online. Swim into the bubble trail to ride the current.':'Tide key recovered. The whole crew can now power the two turbines beside the arrival point.';
}
