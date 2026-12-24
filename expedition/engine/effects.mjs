import * as T from '../node_modules/three/build/three.module.js';
import {ground} from './physics.mjs';

export function applyCaustics(material){
 const uniform={value:0};
 const prev=material.onBeforeCompile;
 material.customProgramCacheKey=()=>'caustics';
 material.onBeforeCompile=(shader,renderer)=>{
  prev?.(shader,renderer);
  if(!shader.vertexShader.includes('#include <project_vertex>')||!shader.fragmentShader.includes('#include <fog_fragment>')){
   console.warn('Caustics shader insertion point missing');
   return;
  }
  shader.uniforms.uTime=uniform;
  shader.vertexShader=shader.vertexShader
   .replace('#include <common>','#include <common>\nvarying vec3 vCausticPos;')
   .replace('#include <project_vertex>','#include <project_vertex>\nvCausticPos=(modelMatrix*vec4(transformed,1.0)).xyz;');
  shader.fragmentShader=shader.fragmentShader
   .replace('#include <common>','#include <common>\nuniform float uTime;\nvarying vec3 vCausticPos;')
   .replace('#include <fog_fragment>',`
    vec2 cp=vCausticPos.xz*0.24;
    float c1=sin(cp.x*1.7+uTime*1.15+cos(cp.y*1.3-uTime*0.8));
    float c2=sin(cp.y*1.9-uTime*0.95+cos(cp.x*1.4+uTime*1.05));
    float caustic=pow(clamp(1.0-abs(c1+c2)*0.5,0.0,1.0),4.0);
    float fade=clamp(1.0-length(vCausticPos.xz)*0.0085,0.18,1.0);
    gl_FragColor.rgb+=vec3(0.18,0.52,0.58)*caustic*0.42*fade;
    #include <fog_fragment>
   `);
 };
 return uniform;
}

function makeMarkerTexture(num){
 const canvas=document.createElement('canvas');
 canvas.width=64;canvas.height=64;
 const ctx=canvas.getContext('2d');
 ctx.fillStyle='rgba(3,25,35,0.88)';
 ctx.beginPath();ctx.arc(32,32,26,0,Math.PI*2);ctx.fill();
 ctx.strokeStyle='#57ffe6';ctx.lineWidth=3.5;ctx.stroke();
 ctx.fillStyle='#fff4d2';ctx.font='bold 28px system-ui, Arial';
 ctx.textAlign='center';ctx.textBaseline='middle';
 ctx.fillText(String(num),32,33);
 const tex=new T.CanvasTexture(canvas);
 tex.colorSpace=T.SRGBColorSpace;
 return tex;
}

export function createObjectiveEffects(level,sites,places){
 const uTime={value:0};
 const rippleMat=new T.ShaderMaterial({
  uniforms:{uTime},
  transparent:true,depthWrite:false,blending:T.AdditiveBlending,side:T.DoubleSide,
  vertexShader:`
   varying vec2 vUv;
   void main(){
    vUv=uv;
    vec4 wp=modelMatrix*vec4(position,1.0);
    wp.y=0.7*sin(wp.x*0.15)*cos(wp.z*0.11)+0.32*sin((wp.x+wp.z)*0.26)+0.18;
    gl_Position=projectionMatrix*viewMatrix*wp;
   }
  `,
  fragmentShader:`
   uniform float uTime;
   varying vec2 vUv;
   void main(){
    vec2 p=vUv*2.0-1.0;
    float r=length(p);
    if(r>1.0)discard;
    float pulse=0.88+0.12*sin(uTime*2.4);
    float ring=smoothstep(0.055,0.0,abs(r-0.70))*1.05*pulse;
    float outerEdge=smoothstep(0.022,0.0,abs(r-0.745))*0.85;
    float wave=pow(0.5+0.5*sin(r*24.0-uTime*2.6),3.0)*(1.0-smoothstep(0.2,0.98,r))*0.36;
    float inner=smoothstep(0.32,0.0,r)*0.18;
    float alpha=ring+outerEdge+wave+inner;
    vec3 col=mix(vec3(0.18,0.88,0.95),vec3(0.62,1.0,0.96),ring+outerEdge);
    gl_FragColor=vec4(col,clamp(alpha,0.0,0.92));
   }
  `
 });
 const beamMat=new T.ShaderMaterial({
  uniforms:{uTime},
  transparent:true,depthWrite:false,blending:T.AdditiveBlending,side:T.DoubleSide,
  vertexShader:`varying vec2 vUv;void main(){vUv=uv;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0);}`,
  fragmentShader:`
   uniform float uTime;
   varying vec2 vUv;
   void main(){
    float vFade=smoothstep(0.0,0.12,vUv.y)*(1.0-smoothstep(0.35,1.0,vUv.y));
    float shimmer=0.78+0.22*sin(uTime*1.8+vUv.y*8.0);
    gl_FragColor=vec4(0.32,0.95,0.98,vFade*0.24*shimmer);
   }
  `
 });
 const portalMat=new T.MeshBasicMaterial({color:0x57ffe6,transparent:true,opacity:0.72,blending:T.AdditiveBlending,depthWrite:false});
 const ringGeo=new T.PlaneGeometry(13.5,13.5,16,16);ringGeo.rotateX(-Math.PI/2);
 const beamGeo=new T.CylinderGeometry(0.18,0.75,28,12,1,true);
 const portalGeo=new T.TorusGeometry(4.6,0.11,10,48);
 const pedGlowGeo=new T.TorusGeometry(2.6,0.07,8,36);

 const entries=sites.map(([,x,z],i)=>{
  const y=ground(x,z);
  const ripple=new T.Mesh(ringGeo,rippleMat);
  ripple.position.set(x,0,z);
  level.add(ripple);

  const beam=new T.Mesh(beamGeo,beamMat);
  beam.position.set(x,y+14.2,z);
  level.add(beam);

  const pedGlow=new T.Mesh(pedGlowGeo,portalMat);
  pedGlow.rotation.x=Math.PI/2;
  pedGlow.position.set(x,y+0.82,z);
  level.add(pedGlow);

  let portal=null;
  if(places[i].id==='observatory'||places[i].id==='gate'){
   portal=new T.Mesh(portalGeo,portalMat);
   portal.position.set(x,y+(places[i].id==='observatory'?5.6:6.0),z);
   level.add(portal);
  }

  const marker=new T.Sprite(new T.SpriteMaterial({map:makeMarkerTexture(i+1),transparent:true,depthWrite:false}));
  marker.renderOrder=2;
  marker.scale.set(1.15,1.15,1);
  marker.position.set(x,y+4.4,z);
  level.add(marker);

  return {x,z,y,ripple,beam,pedGlow,portal,marker};
 });

 const lights=[new T.PointLight(0x4ff6ff,8,18),new T.PointLight(0x4ff6ff,8,18)];
 lights.forEach(l=>level.add(l));

 return function update(t,book,viewer){
  uTime.value=t;
  const discovered=new Set(book.map(b=>b.id));
  const nearest=[];
  entries.forEach((e,i)=>{
   const found=discovered.has(i);
   e.ripple.visible=!found;
   e.beam.visible=!found;
   e.pedGlow.scale.setScalar(found?0.85:1+0.04*Math.sin(t*2.6+i));
   e.marker.position.y=e.y+4.4+0.18*Math.sin(t*2.1+i);
   e.marker.material.opacity=found?0.45:0.95;
   if(e.portal){
    e.portal.rotation.y=t*0.35+(i*0.7);
    e.portal.scale.setScalar(1+0.03*Math.sin(t*2+i));
   }
   if(!found){
    const d=Math.hypot(e.x-viewer.x,e.z-viewer.z);
    nearest.push({d,e});
   }
  });
  nearest.sort((a,b)=>a.d-b.d);
  lights.forEach((l,k)=>{
   const item=nearest[k];
   l.intensity=item?8:0;
   if(item)l.position.set(item.e.x,item.e.y+3.2,item.e.z);
  });
 };
}

export function createAtmosphere(scene,level){
 const uTime={value:0};
 const rayMat=new T.ShaderMaterial({
  uniforms:{uTime},
  transparent:true,depthWrite:false,blending:T.AdditiveBlending,side:T.DoubleSide,
  vertexShader:`varying vec2 vUv;void main(){vUv=uv;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0);}`,
  fragmentShader:`
   uniform float uTime;
   varying vec2 vUv;
   void main(){
    float xFade=sin(vUv.x*3.14159);
    float yFade=smoothstep(0.0,0.28,vUv.y)*(1.0-smoothstep(0.55,1.0,vUv.y));
    float shimmer=0.65+0.35*sin(uTime*0.75+vUv.x*6.0);
    gl_FragColor=vec4(0.58,0.95,0.96,xFade*xFade*yFade*0.095*shimmer);
   }
  `
 });
 const rayGeo=new T.PlaneGeometry(8,44);
 for(const [x,z,rot] of [[-24,-18,0.3],[22,-22,-0.4],[-10,16,0.9],[30,24,-0.7],[-45,35,0.5],[45,-35,-0.5],[0,-50,0.1]]){
  const ray=new T.Mesh(rayGeo,rayMat);
  ray.position.set(x,18,z);
  ray.rotation.set(0.18,rot,-0.22);
  level.add(ray);
 }

 const count=650;
 const base=new Float32Array(count*3);
 const pos=new Float32Array(count*3);
 for(let i=0;i<count;i++){
  base[i*3]=(Math.random()-0.5)*160;
  base[i*3+1]=Math.random()*22;
  base[i*3+2]=(Math.random()-0.5)*160;
 }
 pos.set(base);
 const bubbleGeo=new T.BufferGeometry();
 bubbleGeo.setAttribute('position',new T.BufferAttribute(pos,3));
 const bubbles=new T.Points(bubbleGeo,new T.PointsMaterial({color:0xc9fff9,size:0.15,transparent:true,opacity:0.55,depthWrite:false}));
 scene.add(bubbles);

 return function update(t){
  uTime.value=t;
  const attr=bubbleGeo.attributes.position;
  for(let i=0;i<count;i++){
   const bx=base[i*3],by=base[i*3+1],bz=base[i*3+2];
   attr.setXYZ(i,bx+Math.sin(t*0.8+i)*0.45,(by+t*0.65)%22,bz+Math.cos(t*0.7+i)*0.45);
  }
  attr.needsUpdate=true;
 };
}

export function createTitleScene(scene,obj,coral,pillar){
 const root=new T.Group();
 scene.add(root);

 // Sculpted seabed floor beneath the four divers
 const floor=new T.Mesh(
  new T.CircleGeometry(18,48),
  new T.MeshStandardMaterial({color:'#196873',roughness:0.9})
 );
 floor.rotation.x=-Math.PI/2;
 floor.position.set(0,-0.06,-3);
 root.add(floor);

 // Ancient underwater pillars framing the crew
 for(const [x,z,h] of [[-5.2,-6.5,8.5],[5.2,-6.5,8.5],[-8.2,-10.5,11],[8.2,-10.5,11]]){
  pillar(root,x,z,h);
  obj(root,'ring','!#57ffe6',x,h-1.1,z,0.85).rotation.x=Math.PI/2;
 }

 // Glowing coral/reef branches and seabed rocks
 for(const [x,z,h,c] of [[-4.2,-2.2,1.6,'#16dba3'],[4.4,-2.5,1.8,'#ec5776'],[-6.5,-4.5,2.2,'#0cae9b'],[6.8,-4.2,2.1,'#ff9460'],[-2.6,-5.8,1.5,'#8c69c9'],[2.8,-5.5,1.7,'#16dba3']]){
  coral(root,x,0,z,h,c);
 }
 for(const [x,z,s] of [[-3.1,-1.8,0.65],[3.4,-1.6,0.72],[-5.8,-3.2,0.9],[5.6,-3.4,0.85]]){
  obj(root,'rock','#487c82',x,-0.05,z,s,s*0.6,s);
 }

 // Distant luminous cyan portal ring behind the divers
 const portal=obj(root,'ring','!#57ffe6',0,3.1,-12,4.4);
 const inner=obj(root,'ring','!#b46cff',0,3.1,-12,3.4);
 const glow=new T.PointLight(0x4ff6ff,10,22);
 glow.position.set(0,3.2,-9.5);
 root.add(glow);

 return function update(t,visible){
  root.visible=visible;
  if(!visible)return;
  portal.rotation.z=t*0.25;
  inner.rotation.z=-t*0.35;
  portal.scale.setScalar(1+0.03*Math.sin(t*1.8));
 };
}
