import {sweep} from './physics.mjs';
export const vaultX=-4.5;
export const locations={core:27,barrier:32,lock:37,tank:43};
export const distance=(p,x,z,y=0)=>Math.hypot(p.x-x,p.z-z,(p.lift||0)-y);
export function initialVault(){
 return {core:{x:vaultX,z:27,lift:0,owner:null},broken:false,open:false};
}
export function available(v,p){
 if(!v||!p)return [];
 const c=v.core,out=[];
 if(c.owner===p.seat)out.push('throw','drop');
 else if(!v.open&&c.owner===null&&!c.flight&&distance(p,c.x,c.z,c.lift)<3.6)out.push('grab');
 if(!v.broken&&distance(p,vaultX,32)<4)out.push('break');
 if(!v.open&&v.broken&&distance(p,vaultX,37)<4)out.push('unlock');
 if(v.open&&distance(p,vaultX,43)<4)out.push('equip');
 if(distance(p,vaultX,27)<3&&!v.open&&c.owner===null&&!c.flight&&distance(p,c.x,c.z)>4)out.push('recall');
 return out;
}
export const labels={grab:'Grab core',throw:'Throw',drop:'Drop',break:'Break crate',unlock:'Power door',equip:'Fit air tank',recall:'Recall core',torch:'Torch',air:'Share air'};
export function simulate(v,players,now){
 const c=v.core;
 if(c.owner!==null){
  const holder=players.find(p=>p.seat===c.owner);
  if(holder)Object.assign(c,{x:holder.x,z:holder.z,lift:holder.lift||0});
  else c.owner=null;
 }
 if(!c.flight)return;
 const f=c.flight;
 const t=Math.max(0,Math.min(1,(now-f.start)/950));
 const step=8*(t-(f.t||0));
 const next=sweep(c,c.x+step*f.dx,c.z+step*f.dz,Math.min(5,(1-t)*f.height+5*t*(1-t)),null,v);
 Object.assign(c,next);f.t=t;
 if(!v.broken&&Math.abs(c.x-vaultX)<2.3&&Math.abs(c.z-32)<1.92){
  v.broken=true;c.lift=0;delete c.flight;
 }else if(t>=1)delete c.flight;
}
export function breathe(p,dt,travel){
 p.air??=100;
 const rate=p.tank ? .5 : 1;
 if(p.lift>=4.65)p.air=Math.min(100,p.air+dt*19);
 else p.air=Math.max(0,p.air-(dt*.32+travel*.048)*rate);
 if(p.air<=0)p.emergency=true;
 if(p.emergency&&p.air>=25)p.emergency=false;
}
export function perform(v,p,players,op,now){
 const c=v.core;
 if(op==='torch'){p.torch=!p.torch;return p.torch?'Torch lit':'Torch off'}
 if(op==='air'){
  const other=players.filter(o=>o.seat!==p.seat&&distance(p,o.x,o.z,o.lift)<3).sort((a,b)=>a.air-b.air)[0];
  if(!other||p.air<=25||other.air>=99)return 'Move close to a diver who needs air. Keep 25% in reserve.';
  const transfer=Math.min(25,p.air-25,100-other.air);
  p.air-=transfer;other.air+=transfer;
  return 'Shared '+Math.round(transfer)+'% air';
 }
 if(!available(v,p).includes(op))return 'Move closer or check who holds the core.';
 switch(op){
  case 'recall':Object.assign(c,{x:vaultX,z:27,lift:0});return 'Core recalled';
  case 'grab':c.owner=p.seat;return 'Core secured';
  case 'drop':case 'throw':
   Object.assign(c,{owner:null,x:p.x,z:p.z,lift:p.lift||0});
   if(op==='throw')c.flight={start:now,dx:Math.sin(p.yaw),dz:Math.cos(p.yaw),height:c.lift};
   return op==='throw'?'Core launched':'Core released';
  case 'break':v.broken=true;return 'Crate shattered';
  case 'unlock':
   if(!p.torch)return 'Light your torch to reveal the lock.';
   if(c.owner!==p.seat)return 'Carry the blue core to the lock.';
   v.open=true;Object.assign(c,{owner:null,x:vaultX,z:37,lift:2});return 'Secret passage open';
  case 'equip':
   if(!p.tank)p.bag.push('Rebreather');
   p.air=100;p.tank=true;return 'Rebreather fitted • half air consumption';
 }
}
export function separate(p,others,v){
 for(const other of others){
  if(p.seat===other.seat||Math.abs((p.lift||0)-(other.lift||0))>2)continue;
  const dx=p.x-other.x,dz=p.z-other.z,d=Math.hypot(dx,dz);
  if(d>=1.24)continue;
  const nx=d?dx/d:Math.sign(p.seat-other.seat),nz=d?dz/d:0;
  Object.assign(p,sweep(p,other.x+nx*1.24,other.z+nz*1.24,p.lift||0,null,v));
 }
}
