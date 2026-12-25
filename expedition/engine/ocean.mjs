import * as T from 'three';
import {ground} from './physics.mjs';

const {sin,cos,PI}=Math;
export function ocean(scene,level,sand,group,obj,scenery,divers){
 const time={value:0},detail={value:1};
 const sky=new T.Mesh(new T.SphereGeometry(170,32,16),new T.ShaderMaterial({
  side:T.BackSide,depthWrite:false,uniforms:{time,detail},
  vertexShader:`
   varying vec3 ray;
   void main(){ray=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}
  `,
  fragmentShader:`
   varying vec3 ray;
   uniform float time,detail;
   void main(){
    vec3 d=normalize(ray);
    float h=smoothstep(-.42,.58,d.y);
    vec3 sea=mix(vec3(.001,.009,.028),vec3(.016,.34,.42),h);
    vec3 sun=normalize(vec3(-.36,.45,-1.));
    float bloom=max(dot(d,sun),0.);
    sea+=vec3(.27,.63,.58)*pow(bloom,14.);
    if(detail>.5){
     vec2 p=d.xz/(1.38+d.y);
     float a=atan(d.x+.33,.61-d.y);
     float s=sin(a*37.+time*.33)+sin(a*73.-time*.21)+sin(a*111.+time*.15);
     sea+=vec3(.11,.32,.29)*pow(.5+s/6.,3.)*smoothstep(-.45,.45,d.y)*bloom;
     vec2 q=d.xz/max(.05,d.y)*12.;
     float wave=sin(q.x+sin(q.y+time))+sin(q.y*1.3+time*.7+sin(q.x));
     sea+=vec3(.28,.49,.43)*smoothstep(.09,.7,d.y)*pow(max(wave*.5,0.),4.);
    }
    gl_FragColor=vec4(sea,1.);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
   }`
 }));
 sky.renderOrder=-10;scene.add(sky);
 // Project moving bands of refracted sunlight onto the seabed.
 sand.onBeforeCompile=shader=>{
  Object.assign(shader.uniforms,{time,detail});
  shader.vertexShader='varying vec2 floorXZ;\n'+shader.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\n floorXZ=position.xz;');
  shader.fragmentShader='uniform float time,detail; varying vec2 floorXZ;\n'+shader.fragmentShader.replace('#include <color_fragment>',`
   #include <color_fragment>
   if(detail>.5){
    vec2 p=floorXZ*1.7;
    p+=.61*sin(p.yx*1.4+time*.67)+.28*sin(p.yx*2.7-time*.4);
    float v=abs(sin(p.x+time*.24)+cos(p.y-time*.21));
    float ridges=sin(15.*floorXZ.x+3.*sin(floorXZ.y+floorXZ.x*.65));
    float grain=fract(sin(dot(floor(floorXZ*90.),vec2(32.4,17.7)))*15234.);
    diffuseColor.rgb*=.68+.1*ridges+.17*grain;
    diffuseColor.rgb+=vec3(.07,.16,.13)*exp(-7.*v);
   }`);
 };
 // Branching sea fans and their luminous polyps are batched by patch for frustum culling.
 let seed=3801;
 const rnd=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296);
 const lobby=group(scene);
 function garden(parent,count,preview){
  const patches=new Map();
  let stems,tips;
  const o=new T.Object3D();
  function arm(x,y,z,a,len,depth,color,turn){
   const dx=sin(a)*len,dy=cos(a)*len;
   o.position.set(x+dx*cos(turn)/2,y+dy/2,z-dx*sin(turn)/2);
   o.rotation.set(0,turn,-a,'YXZ');o.scale.set(len*.083,len*1.09,len*.083);
   o.updateMatrix();stems.push([o.matrix.clone(),color]);
   x+=dx*cos(turn);y+=dy;z-=dx*sin(turn);
   if(depth)for(const sign of [-1,1])arm(x,y,z,a*.78+sign*(.24+rnd()*.55),len*(.59+rnd()*.24),depth-1,color,turn);
   else tips.push(new T.Matrix4().makeScale(.037,.054,.037).setPosition(x,y,z));
  }
  for(let i=0;i<count;i++){
   const x=preview?(i%2?1:-1)*(3.2+rnd()*4):rnd()*162-81;
   const z=preview?rnd()*5-4:rnd()*162-81;
   const key=preview?0:Math.floor(x/32)+16*Math.floor(z/32);
   if(!patches.has(key))patches.set(key,{stems:[],tips:[]});
   ({stems,tips}=patches.get(key));
   arm(x,preview?-.85:ground(x,z)-.12,z,rnd()-.5,.33+rnd()*.78,4,
    new T.Color([0xf95353,0xff9960,0x19bba8,0xca68bb][i%4]),preview?rnd()-.5:rnd()*PI);
  }
  const stemGeo=new T.CylinderGeometry(.7,1,1,5);
  const stemMat=new T.MeshStandardMaterial({roughness:.83});
  const tipGeo=new T.IcosahedronGeometry(1);
  const tipMat=new T.MeshBasicMaterial({color:0xffce99});
  const bed=group(parent);
  for(const {stems,tips} of patches.values()){
   const fan=new T.InstancedMesh(stemGeo,stemMat,stems.length);
   stems.forEach(([m,c],i)=>{fan.setMatrixAt(i,m);fan.setColorAt(i,c)});
   const buds=new T.InstancedMesh(tipGeo,tipMat,tips.length);
   tips.forEach((m,i)=>buds.setMatrixAt(i,m));bed.add(fan,buds);
  }
  return [bed];
 }
 const beds=[...garden(lobby,20,true),...garden(level,142,false)];
 const dial=group(lobby,0,.75,-5);
 for(const [radius,width,color] of [[5,.14,0x224857],[4.81,.035,0xe8af60],[4.53,.018,0x70eddf],[4.13,.065,0x91633e]]){
  dial.add(new T.Mesh(new T.TorusGeometry(radius,width,8,100),new T.MeshStandardMaterial({color,metalness:.32,roughness:.4})));
 }
 const ticks=new T.InstancedMesh(new T.BoxGeometry(),new T.MeshBasicMaterial({color:0xffd48b}),96);
 for(let i=0;i<96;i++){
  const a=PI*i/48;
  ticks.setMatrixAt(i,new T.Matrix4().makeRotationZ(a).scale(new T.Vector3(.028,i%8?.12:.42,.04)).setPosition(-4.47*sin(a),4.47*cos(a),0));
 }
 dial.add(ticks);
 for(const side of [-1,1]){
  for(let i=0;i<9;i++)obj(lobby,'rock',i%2?'#164251':'#215c65',side*(4+rnd()*4),-1.5,-rnd()*6,1+rnd(),1+rnd()*2,1.6);
  for(let i=0;i<3;i++){
   const x=side*(6+i*2.2),h=8-i*1.7;
   obj(lobby,'tube','#215061',x,h/2-2,-7,.77,h,.77);
   obj(lobby,'tube','#b18453',x,h-2,-7,.91,.22,.91);
  }
 }
 const rim=new T.DirectionalLight(0x65eeff,2.1);rim.position.set(4,5,-6);scene.add(rim);
 // Soft contact shadows follow the seabed without shadow-map passes.
 const canvas=document.createElement('canvas');canvas.width=canvas.height=96;
 const ctx=canvas.getContext('2d'),fade=ctx.createRadialGradient(48,48,0,48,48,48);
 fade.addColorStop(0,'rgba(0,12,25,.85)');fade.addColorStop(1,'rgba(0,12,25,0)');
 ctx.fillStyle=fade;ctx.fillRect(0,0,96,96);
 const spots=[];
 scenery.traverse(m=>{
  if(!m.isMesh||m.scale.x<.6)return;
  const p=new T.Vector3().setFromMatrixPosition(m.matrixWorld);
  if(p.y<ground(p.x,p.z)+.7)spots.push([p.x,p.z,3.3*m.scale.x,3.3*m.scale.z]);
 });
 const plane=new T.PlaneGeometry(1,1);plane.rotateX(-PI/2);
 const shade=new T.MeshBasicMaterial({map:new T.CanvasTexture(canvas),transparent:true,depthWrite:false});
 shade.onBeforeCompile=shader=>{
  shader.vertexShader=shader.vertexShader.replace('#include <project_vertex>',`
   vec4 spot=instanceMatrix*vec4(transformed,1.);
   spot.y+=.025;
   vec4 mvPosition=modelViewMatrix*spot;
   gl_Position=projectionMatrix*mvPosition;`);
 };
 function shadows(n){
  const mesh=new T.InstancedMesh(plane,shade,n);
  mesh.frustumCulled=false;level.add(mesh);return mesh;
 }
 function place(mesh,i,x,z,w,d){
  const m=new T.Matrix4().makeScale(w,1,d);
  m.elements[1]=(ground(x+.5,z)-ground(x-.5,z))*w;
  m.elements[9]=(ground(x,z+.5)-ground(x,z-.5))*d;
  mesh.setMatrixAt(i,m.setPosition(x,ground(x,z)+.045,z));
 }
 const fixed=shadows(spots.length),moving=shadows(12);
 spots.forEach((spot,i)=>place(fixed,i,...spot));
 // A single transparent batch for exhaled air from the crew.
 const air=new T.InstancedMesh(new T.SphereGeometry(1,8,6),new T.MeshStandardMaterial({
  transparent:true,opacity:.36,depthWrite:false,color:0xbbefff,roughness:.08,metalness:.5
 }),144);
 air.frustumCulled=false;scene.add(air);
 const bubble=new T.Object3D();
 const lamp=new T.PointLight(0xffdfaa,16,8);scene.add(lamp);
 return (t,playing,camera,high,diver)=>{
  time.value=t;detail.value=+high;sky.position.copy(camera.position);
  lobby.visible=!playing;dial.rotation.z=t*.024;
  for(const bed of beds)bed.visible=high;
  fixed.visible=moving.visible=high;
  air.visible=high&&playing;
  if(high&&playing){
   air.count=0;
   for(const d of divers)if(d?.body.visible){
    const p=d.body.position;
    for(let i=0;i<12;i++){
     const age=(t*.32+i/12)%1;
     bubble.position.set(p.x+.26*Math.sin(i+age*9),p.y+2+age*5,p.z+.22*Math.cos(i+age*6));
     bubble.scale.setScalar((.025+.013*(i%4))*Math.sin(Math.PI*age)**.4);
     bubble.updateMatrix();air.setMatrixAt(air.count++,bubble.matrix);
    }
   }
   air.instanceMatrix.needsUpdate=true;
   moving.count=0;
   for(const diverModel of divers)if(diverModel?.body.visible){
    const {x,y,z}=diverModel.body.position;
    const w=Math.max(0,3.9-.48*(y-ground(x,z)));
    place(moving,moving.count++,x,z,w,w*.8);
   }
   moving.instanceMatrix.needsUpdate=true;
  }
  lamp.visible=high&&!!diver?.torch;
  if(lamp.visible)lamp.position.set(diver.x,ground(diver.x,diver.z)+(diver.lift||0)+2.3,diver.z);
 };
}

export function recorder(root,i,obj){
 const brass='#e9a450',steel='#153347';
 obj(root,'tube',steel,0,.35,0,.83,.7,.83);
 obj(root,'tube',brass,0,.73,0,.88,.09,.88);
 obj(root,'tube',steel,0,1,0,.55,.48,.55);
 obj(root,'ball','!#84ffde',0,1.26,0,.41,.38,.41);
 for(let n=0;n<3;n++){
  const a=n*PI*2/3;
  obj(root,'cube',brass,cos(a)*.93,.26,sin(a)*.93,.87,.24,.19).rotation.y=-a;
 }
 const badge=document.createElement('canvas');badge.width=badge.height=128;
 const c=badge.getContext('2d');
 c.fillStyle='#042332';c.strokeStyle='#80ffde';c.lineWidth=5;
 c.beginPath();c.arc(64,64,58,0,PI*2);c.fill();c.stroke();
 c.fillStyle='#fff1c0';c.font='bold 65px system-ui';c.textAlign='center';c.fillText(String(i+1).padStart(2,'0'),64,87);
 const map=new T.CanvasTexture(badge);map.colorSpace=T.SRGBColorSpace;
 const tag=new T.Sprite(new T.SpriteMaterial({map,depthWrite:false}));
 tag.position.y=3.25;tag.scale.setScalar(1.44);root.add(tag);
}
