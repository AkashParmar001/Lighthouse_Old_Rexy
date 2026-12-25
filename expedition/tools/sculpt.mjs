// Run from expedition with Node 24. Original geometry, no external downloads.
import * as T from 'three';
import {mergeGeometries} from 'three/addons/utils/BufferGeometryUtils.js';
import {GLTFExporter} from 'three/addons/exporters/GLTFExporter.js';
import {writeFileSync} from 'node:fs';
import roster from '../avatars/crew.json' with {type:'json'};
globalThis.FileReader=class{
 async readAsArrayBuffer(blob){this.result=await blob.arrayBuffer();this.onloadend()}
};
const save=async(path,obj,animations=[])=>{
 obj.updateMatrixWorld(true);
 writeFileSync(path,Buffer.from(await new GLTFExporter().parseAsync(obj,{binary:true,animations})));
};
const {PI,sin,cos}=Math;
function deform(g,fn){
 const p=g.attributes.position;
 for(let i=0;i<p.count;i++)p.setXYZ(i,...fn(p.getX(i),p.getY(i),p.getZ(i)));
 g.computeVertexNormals();return g;
}
const pack=new T.Group();
function add(name,g){
 const mesh=new T.Mesh(g,new T.MeshStandardMaterial());mesh.name=name;pack.add(mesh);
}
add('basalt',deform(new T.IcosahedronGeometry(1,2),(x,y,z)=>{
 const n=.95+.1*sin(6*x+2*y)*cos(7*z)+.04*cos(13*y);
 return [x*n+.13*y,n*y+.05*sin(6*x),n*z];
}));
add('frond',deform(new T.PlaneGeometry(1,1,2,16),(x,y)=>{
 const u=y+.5;
 return [x*(.08+sin(PI*u))+.24*sin(u*7),y,.1*sin(u*11+x)];
}));
const twigs=[];
function fork(x,y,z,a,h,r,n){
 const end=[x+h*sin(a),y+h*cos(a),z+h*.21*sin(a*6+y)];
 const path=new T.CatmullRomCurve3([new T.Vector3(x,y,z),new T.Vector3((x+end[0])/2+.03,y+.5*h,z),new T.Vector3(...end)]);
 twigs.push(new T.TubeGeometry(path,3,r,5,false));
 if(n)for(const s of [-1,1])fork(...end,.67*a+s*(.4+y*.32),h*.71,r*.72,n-1);
 else twigs.push(new T.SphereGeometry(r*1.4,6,4).translate(...end));
}
fork(0,0,0,0,.34,.055,3);
add('fan',mergeGeometries(twigs));
const ribs=[],strakes=[];
for(const side of [-1,1])for(const half of [-1,1]){
 const hull=(u,y)=>new T.Vector3(half*(1.1+u*6),y+.35*u*u,side*(5+.3*Math.sin(y)-.92*u**3));
 for(let i=0;i<6;i++){
  const p=new T.CatmullRomCurve3([0,1,2,3,3.45+.38*sin(i*3)].map(y=>hull(i/5,y)));
  ribs.push(new T.TubeGeometry(p,7,.15,7,false));
 }
 for(let j=0;j<6;j++){
  const g=new T.BoxGeometry(1,1,1,12,1,1);
  strakes.push(deform(g,(x,y,z)=>{
   const p=hull((x+.5)*(.96+.04*cos(j*7+side)),.35+.55*j+.51*y);
   return [p.x,p.y,p.z+side*.16+.16*z];
  }));
 }
 for(const u of [.2,.6,.88]){
  const p=hull(u,2.26);
  ribs.push(new T.TorusGeometry(.32,.062,6,18).translate(p.x,p.y,p.z+side*.27));
 }
}
add('timber',mergeGeometries(strakes));add('iron',mergeGeometries(ribs));
await save('engine/reef-kit.glb',pack);
for(const [id,{color,id:name}] of roster.entries()){
 const parts=[],bones=[],clips=[];
 function bone(x,y,z){
  const b=new T.Bone();b.name='joint'+bones.length;b.position.set(x,y,z);
  if(bones.length)bones[0].add(b);bones.push(b);
 }
 bone(0,0,0);
 const rubber=0x102234,steel=0x567987,gold=0xe6ac57;
 function part(c,x,y,z,w,h,d,j=0,g=new T.SphereGeometry(1,12,8)){
  g.scale(w,h,d).translate(x,y,z);
  const n=g.attributes.position.count;
  for(const [key,values,Type] of [['color',new T.Color(c).toArray(),T.Float32BufferAttribute],['skinIndex',[j,0,0,0],T.Uint16BufferAttribute],['skinWeight',[1,0,0,0],T.Float32BufferAttribute]])
   g.setAttribute(key,new Type(Array(n).fill(values).flat(),values.length));
  parts.push(g);
 }
 const ring=(c,x,y,z,w,h,r)=>part(c,x,y,z,w,h,w,0,new T.TorusGeometry(1,r,7,24));
 part(rubber,0,1.12,0,.4,.55,.29);
 part(color,0,1.34,0,.42,.3,.29);
 part(gold,0,.89,0,.4,.09,.3);
 part(steel,0,1.85,0,.49,.49,.47);
 part(0x093450,0,1.88,.24,.455,.36,.34);
 ring(color,0,1.88,.39,.42,.335,.089);
 part(0xc6faff,-.17,2.02,.535,.109,.029,.03);
 part(gold,0,1.61,.48,.12,.1,.09);
 for(const s of [-1,1]){
  part(color,s*.46,1.86,0,.083,.19,.18);
  part(steel,s*.165,1.29,-.355,.146,.49,.146);
  for(const y of [1.08,1.45])part(gold,s*.165,y,-.355,.15,.052,.15);
  const path=new T.CatmullRomCurve3([[.05,1.6,.47],[.33,1.39,.4],[.44,1.46,.03],[.18,1.56,-.36]].map(([x,y,z])=>new T.Vector3(x*s,y,z)));
  part(rubber,0,0,0,1,1,1,0,new T.TubeGeometry(path,16,.036,6));
  bone(.44*s,1.41,0);const a=bones.length-1;
  part(rubber,.46*s,1.1,0,.135,.38,.13,a);
  part(color,.46*s,1.38,0,.16,.154,.16,a);
  part(gold,.46*s,.92,0,.14,.066,.14,a);
  part(steel,.46*s,.77,.06,.124,.16,.15,a);
  if(s===1){
   part(rubber,.46,.78,.21,.095,.095,.26,a);
   part(0xfff4be,.46,.78,.45,.1,.1,.03,a);
  }
  bone(.18*s,.84,0);const l=bones.length-1;
  part(rubber,.18*s,.52,0,.16,.42,.165,l);
  part(color,.18*s,.45,.11,.14,.14,.082,l);
  part(steel,.18*s,.18,.08,.145,.13,.24,l);
  part(color,.18*s,.095,.36,.19,.046,.41,l);
 }
 for(let k=0;k<=id;k++)part(color,(k-id/2)*.115,2.28,.19,.047,.079,.08);
 if(id===1)part(gold,0,2.22,.32,.13,.11,.1);
 if(id===2)ring(gold,0,1.87,-.16,.57,.57,.038);
 if(id===3)for(const s of [-1,1])part(gold,s*.33,2.2,0,.064,.19,.082);
 const mesh=new T.SkinnedMesh(mergeGeometries(parts),new T.MeshStandardMaterial({vertexColors:true,metalness:.27,roughness:.36}));
 mesh.add(bones[0]);mesh.bind(new T.Skeleton(bones));
 for(const swim of [false,true]){
  const times=[0,.25,.5,.75,1].map(t=>t*(swim ? .87 : 3));
  const tracks=bones.map((b,i)=>new T.QuaternionKeyframeTrack(b.name+'.quaternion',times,times.flatMap((_,k)=>{
   const wave=sin(k*PI/2)*(i>2?1:-1);
   const angle=i===0?0:i%2?-.26+(swim?-1.07+.34*wave:.09*wave):.14+(swim ? .65 : .08)*wave;
   return new T.Quaternion().setFromEuler(new T.Euler(angle,0,i%2?(i>2 ? .19 : -.19):0)).toArray();
  })));
  clips.push(new T.AnimationClip(swim?'Swim':'Idle',-1,tracks));
 }
 await save('avatars/'+name+'.glb',mesh,clips);
}

