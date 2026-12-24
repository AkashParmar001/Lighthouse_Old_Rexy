import * as T from 'three';
import {charts,opened,cleared} from './atlas.mjs';
import {ground} from './physics.mjs';

const {cos,sin,PI}=Math;
export function districts(level,group,obj){
 const rotors=[],lit=[],routes=[],gates=[];
 const iron='#15374b',brass='#d39352';
 const root=group(level),staticParts=group(root);
 function batch(parent){
  const meshes=new Map();
  parent.updateMatrixWorld(true);
  parent.traverse(o=>{
   if(!o.isMesh)return;
   const key=o.geometry.uuid+o.material.uuid;
   if(!meshes.has(key))meshes.set(key,[]);
   meshes.get(key).push(o);
  });
  for(const list of meshes.values()){
   const m=new T.InstancedMesh(list[0].geometry,list[0].material,list.length);
   list.forEach((o,i)=>m.setMatrixAt(i,o.matrixWorld));root.add(m);
  }
  root.remove(parent);
 }
 charts.forEach(({x,z,color,links},k)=>{
  const glow='!'+color;
  const port=group(root,x,ground(x,z),z);
  const beacon=obj(port,'ring',glow,0,5.3,0,1.05);gates.push(beacon);
  const rotor=group(root,x,ground(x,z)+9,z-9);rotors.push(rotor);
  const p=group(staticParts,x,ground(x,z),z);
  const pillar=(a,b,h,w)=>{
   obj(p,'tube',iron,a,h/2-1,b,w,h+2,w);
   for(const y of [h*.23,h-.6,h])obj(p,'tube',y===h?glow:brass,a,y,b,w*1.13,.18,w*1.13);
  };
  for(let n=0;n<12;n++){
   const a=n*PI/6;
   obj(p,'cube',n%3?brass:glow,4.5*cos(a),.29,4.5*sin(a),.64,.18,.29).rotation.y=-a;
  }
  // District skylines sit behind the buoys, leaving the approach open.
  if(k===0){
   for(const s of [-1,1]){
    pillar(s*8,-9,13,1);
    obj(p,'spike',brass,s*8,15,-9,1.65,4,1.65);
    for(let j=0;j<4;j++)obj(p,'ball',glow,s*8,4+j*2,-7.9,.35);
   }
   obj(p,'cube',iron,0,12,-9,16,.65,1);
   for(let i=0;i<8;i++)obj(rotor,'cube',brass,0,0,0,.12,5,.19).rotation.z=i*PI/8;
   obj(rotor,'ring',glow,0,0,0,2.6);
  }else if(k===1){
   for(let n=0;n<13;n++){
    const a=n*PI/12,h=4+3*sin(n*2)+4*sin(a);
    const u=13*cos(a),v=-11*sin(a);
    pillar(u,v,h,.47);
    for(let j=-1;j<=1;j++){
     const petal=obj(p,'rock',j?'#bc497d':glow,u+j*.75,h+1.2,v,.65,2,.6);
     petal.rotation.z=-j*.63;
    }
   }
   for(let i=0;i<6;i++)obj(rotor,'ring',glow,0,0,0,3.2,.92,1).rotation.z=i*PI/6;
  }else if(k===2){
   for(let s of [-1,1])for(let n=0;n<6;n++){
    const a=s*(7+cos(n)),b=5-n*3;
    pillar(a,b,8,.75);
    for(let j=0;j<7;j++)obj(p,'cube',(n+j)%4?brass:glow,a,1+j,b,1.65,.26,2.7);
   }
   for(let i=0;i<7;i++)obj(rotor,'ring',i%2?glow:brass,0,i*.64-2,0,3.6-Math.abs(i-3)*.44).rotation.x=PI*.44;
  }else if(k===3){
   for(let j=-2;j<=2;j++){
    const h=12+6*cos(j*3);
    pillar(j*6,-14,h,.45);
    for(let n=0;n<4;n++)obj(p,'cube',n%2?glow:brass,j*6,h-n,-14,3.5-n*.62,.12,.16);
   }
   for(let i=0;i<5;i++){
    const a=i*PI*.4;
    obj(rotor,'cube',glow,2*cos(a),2*sin(a),0,3.7,.62,.22).rotation.z=a+.22;
   }
  }else{
   for(let n=0;n<6;n++){
    const a=n*PI/3;
    const slab=obj(p,'cube',iron,11*cos(a),5,11*sin(a),3,13,1.5);
    slab.rotation.y=PI/2-a;
    obj(p,'cube',glow,10*cos(a),6,10*sin(a),.23,10,.23);
   }
   for(let n=0;n<6;n++)obj(rotor,'ring',n%2?glow:brass,0,0,0,4.2).rotation.y=n*PI/6;
   obj(rotor,'rock','!#fff0c7',0,0,0,1.8);
  }
  lit.push({position:new T.Vector3(x,4,z),color:new T.Color(color)});
  for(const j of links)if(j>k){
   const d=charts[j],points=[];
   for(let i=0;i<=24;i++){
    const u=x+(d.x-x)*i/24,v=z+(d.z-z)*i/24;
    points.push(new T.Vector3(u,ground(u,v)+.4,v));
   }
   const line=new T.Line(new T.BufferGeometry().setFromPoints(points),new T.LineDashedMaterial({color,dashSize:1.4,gapSize:1,transparent:true,opacity:.82}));
   line.computeLineDistances();root.add(line);routes.push({line,j});
  }
 });
 batch(staticParts);
 const light=new T.PointLight(0xffffff,78,18);root.add(light);
 const fog=charts.map(c=>new T.Color(c.color).multiplyScalar(.21));
 return (t,c,x,z,scene,high)=>{
  let closest=0,distance=Infinity;
  charts.forEach((ch,k)=>{
   const d=Math.hypot(x-ch.x,z-ch.z);
   if(d<distance){distance=d;closest=k}
   rotors[k].rotation.z=t*(k===3?.63:.14);
   rotors[k].position.y=9+.52*sin(t+k);
   gates[k].rotation.y=t;
   gates[k].visible=opened(c.found,k);
   gates[k].scale.setScalar(cleared(c.found,k)?1.36:.88);
  });
  light.visible=high;
  light.position.copy(lit[closest].position);light.color.copy(lit[closest].color);
  scene.fog.color.lerp(fog[closest],.025);
  for(const {line,j} of routes)line.visible=opened(c.found,j);
  return closest;
 };
}
