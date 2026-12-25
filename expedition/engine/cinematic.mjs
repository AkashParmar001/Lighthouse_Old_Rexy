import * as T from 'three';
import {ground} from './physics.mjs';

// All detail is procedural. Build once, only after Cinematic is selected.
export function underwater(scene,sun,level,divers){
 const group=new T.Group();level.add(group);
 let seed=481;
 const random=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296);
 const clock={value:0};
 const kelp=new T.PlaneGeometry(1,1,2,10);kelp.translate(0,.5,0);
 const leaves=new T.InstancedMesh(kelp,new T.ShaderMaterial({
  side:T.DoubleSide,uniforms:{clock},
  vertexShader:`
   uniform float clock;
   varying vec2 leaf;
   varying float fade;
   varying float hue;
   void main(){
    leaf=uv;
    vec3 base=instanceMatrix[3].xyz;
    hue=fract(52.4*base.x+base.z);
    vec3 p=position;
    p.x*=.05+sin(uv.y*3.14159)*(.77+.17*sin(uv.y*31.));
    vec4 world=instanceMatrix*vec4(p,1.);
    float tide=clock*1.23+base.x*.34+base.z*.16+uv.y*3.;
    world.xz+=uv.y*uv.y*vec2(.55+.43*sin(tide),.41*cos(tide*.84));
    fade=1.-smoothstep(12.,52.,distance(cameraPosition,world.xyz));
    gl_Position=projectionMatrix*viewMatrix*world;
   }`,
  fragmentShader:`
   varying vec2 leaf;
   varying float fade;
   varying float hue;
   void main(){
    float rib=exp(-abs(leaf.x-.5)*30.);
    vec3 col=mix(vec3(.003,.04,.047),vec3(.06,.48,.26),leaf.y);
    col+=vec3(.24,.31,.025)*hue*leaf.y*leaf.y;
    col*=.7+.38*sin(leaf.x*3.14159)+.28*rib;
    gl_FragColor=vec4(mix(vec3(.006,.14,.21),col,fade),1.);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
   }`
 }),2400);
 const obj=new T.Object3D();
 for(let k=0;k<200;k++){
  const x=random()*160-80,z=random()*160-80;
  for(let j=0;j<12;j++){
   const u=x+random()*2,v=z+random()*2;
   obj.position.set(u,ground(u,v)-.15,v);obj.rotation.y=random()*6.28;
   obj.scale.set(.14+.27*random(),.68+random()*2.3,1);obj.updateMatrix();
   leaves.setMatrixAt(k*12+j,obj.matrix);
  }
 }
 group.add(leaves);
 // Luminous plankton scroll in a camera-centred volume.
 const points=new T.BufferGeometry();
 points.setAttribute('position',new T.Float32BufferAttribute(Array.from({length:5400},()=>random()*44-22),3));
 const dust=new T.Points(points,new T.ShaderMaterial({
  uniforms:{clock},transparent:true,blending:T.AdditiveBlending,depthWrite:false,
  vertexShader:`
   uniform float clock; varying float glow;
   void main(){
    vec3 p=position+vec3(.7*sin(clock*.5+position.z),clock*.22,.25*clock);
    vec3 q=mod(p-cameraPosition+22.,44.)-22.;
    vec4 mv=viewMatrix*vec4(cameraPosition+q,1.);
    glow=(1.-smoothstep(9.,21.,length(q)))*(.56+.44*sin(clock*2.+position.x*22.));
    gl_PointSize=clamp(46./max(.1,-mv.z),1.,13.);
    gl_Position=projectionMatrix*mv;
   }`,
  fragmentShader:`
   varying float glow;
   void main(){
    float r=distance(gl_PointCoord,vec2(.5));
    gl_FragColor=vec4(.22,1.,.87,glow*exp(-r*r*19.));
   }`
 }));
 dust.frustumCulled=false;group.add(dust);
 const shaft=new T.ShaderMaterial({
  transparent:true,depthWrite:false,blending:T.AdditiveBlending,uniforms:{clock},
  vertexShader:`
   varying vec2 beam; varying float fade;
   void main(){
    beam=uv;
    vec4 p=instanceMatrix*vec4(position,1.);
    fade=1.-smoothstep(15.,72.,distance(cameraPosition,p.xyz));
    gl_Position=projectionMatrix*viewMatrix*p;
   }`,
  fragmentShader:`
   varying vec2 beam;varying float fade;uniform float clock;
   void main(){
    float a=beam.x*6.283185;
    float pulse=.7+.18*sin(12.*a+clock*.55)+.12*sin(33.*a-clock*.28);
    gl_FragColor=vec4(.39,.91,1.,.12*pulse*fade*smoothstep(.02,.85,beam.y));
   }`
 });
 const rays=new T.InstancedMesh(new T.CylinderGeometry(.75,5,36,18,1,true),shaft,65);
 for(let i=0;i<65;i++){
  obj.position.set(random()*155-77,14,random()*155-77);
  obj.rotation.set(-.32,0,.34);obj.scale.setScalar(1);obj.updateMatrix();rays.setMatrixAt(i,obj.matrix);
 }
 group.add(rays);
 sun.shadow.mapSize.set(1024,1024);
 sun.shadow.normalBias=.035;
 Object.assign(sun.shadow.camera,{left:-22,right:22,top:22,bottom:-22,near:1,far:100});
 sun.shadow.camera.updateProjectionMatrix();sun.shadow.bias=-.0003;
 scene.add(sun.target);
 level.traverse(o=>{if(o.isMesh&&!o.material.transparent&&!o.material.isShaderMaterial){
  o.receiveShadow=true;o.castShadow=o.geometry.type!=='PlaneGeometry';
 }});
 const known=new WeakSet();
 return (on,t,x,z)=>{
  group.visible=on;sun.castShadow=on;
  if(!on){sun.target.position.set(0,0,0);sun.position.set(-20,35,18);return}
  clock.value=t;
  for(const d of divers)if(d&&!known.has(d.body)){
   d.body.traverse(o=>{if(o.isMesh&&!o.material.transparent)o.castShadow=true});known.add(d.body);
  }
  const u=Math.round(x*16)/16,v=Math.round(z*16)/16;
  sun.target.position.set(u,0,v);sun.position.set(u-20,35,v+18);
 };
}

// Sample depth along the viewing ray so that architecture interrupts the light.
// A mip pyramid provides low-cost soft halation around emissive surfaces.
export function film(renderer){
 const target=new T.WebGLRenderTarget(1,1,{type:renderer.extensions.has("EXT_color_buffer_float")?T.HalfFloatType:T.UnsignedByteType,generateMipmaps:true,minFilter:T.LinearMipmapLinearFilter});
 target.depthTexture=new T.DepthTexture(1,1);
 const pass=new T.Scene(),ortho=new T.OrthographicCamera(-1,1,1,-1,0,1);
 const uniforms={frame:{value:target.texture},depthMap:{value:target.depthTexture},
  inverse:{value:new T.Matrix4()},eye:{value:new T.Vector3()},clock:{value:0}};
 const material=new T.ShaderMaterial({uniforms,depthWrite:false,depthTest:false,
  vertexShader:`
   varying vec2 v;
   void main(){v=uv;gl_Position=vec4(position.xy,0.,1.);}
  `,
  fragmentShader:`
   varying vec2 v;
   uniform sampler2D frame,depthMap;
   uniform mat4 inverse;
   uniform vec3 eye;
   uniform float clock;
   vec3 positionAt(vec2 uv){
    vec4 p=inverse*vec4(uv*2.-1.,texture2D(depthMap,uv).x*2.-1.,1.);
    return p.xyz/p.w;
   }
   // Reconstruct the tangent plane to avoid shading flat, sloping floors.
   float occlusion(vec3 p,float dist){
    vec3 normal=normalize(cross(dFdx(p),dFdy(p)));
    vec2 offset=vec2(.866,.5);
    float total=0.;
    for(int j=0;j<6;j++){
     vec3 d=positionAt(v+offset*vec2(.57,1.)*(.05+.028*float(j))/max(dist,3.))-p;
     float r=length(d);
     total+=max(0.,dot(normal,d)/max(.001,r)-.14)*(1.-smoothstep(.12,1.1,r));
     offset=mat2(-.737,.676,-.676,-.737)*offset;
    }
    return 1.-.115*total;
   }
   float shafts(vec2 q){
    float a=sin(q.x*.6+sin(q.y*.4+clock*.24))+.47*cos(q.y*.91-clock*.19);
    float b=sin(q.y*1.54+q.x*.38+clock*.16);
    return smoothstep(.65,1.4,a+.3*b);
   }
   void main(){
    float z=texture2D(depthMap,v).x;
    vec4 world=inverse*vec4(v*2.-1.,z*2.-1.,1.);
    vec3 delta=world.xyz/world.w-eye;
    float d=length(delta);
    vec3 dir=delta/max(.001,d);
    float blur=1.36*smoothstep(14.,52.,d)+.85*(1.-smoothstep(.4,2.4,d));
    vec3 col=textureLod(frame,v,blur).rgb*occlusion(eye+delta,d);
    vec3 bloom=textureLod(frame,v,3.).rgb*.58+textureLod(frame,v,5.).rgb*.42;
    vec3 beam=vec3(0.);
    float stepSize=min(48.,d)/12.;
    for(int i=0;i<12;i++){
     float t=(float(i)+.5)*stepSize;
     vec3 p=eye+dir*t;
     beam+=vec3(.038,.23,.27)*shafts(p.xz+p.y*vec2(.57,-.51))*stepSize*.043*exp(-.036*t);
    }
    float haze=1.-exp(-.023*d);
    col*=mix(vec3(.84,.93,.99),vec3(.15,.56,.76),haze);
    col=mix(col,mix(vec3(.002,.038,.092),vec3(.009,.153,.162),smoothstep(-3.,10.,eye.y+delta.y)),haze*.54)+beam;
    col+=bloom*smoothstep(.31,.84,max(bloom.r,max(bloom.g,bloom.b)))*.39;
    col*=1.-.4*smoothstep(.12,.55,dot(v-.5,v-.5));
    gl_FragColor=vec4(col,1.);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
   }`
 });
 pass.add(new T.Mesh(new T.PlaneGeometry(2,2),material));
 return (scene,camera,t)=>{
  target.setSize(renderer.domElement.width,renderer.domElement.height);
  renderer.setRenderTarget(target);
  renderer.render(scene,camera);
  renderer.setRenderTarget(null);
  uniforms.inverse.value.multiplyMatrices(camera.matrixWorld,camera.projectionMatrixInverse);
  uniforms.eye.value.copy(camera.position);uniforms.clock.value=t;
  renderer.render(pass,ortho);
 };
}

// Linear sky radiance for Three's automatic roughness-prefiltered reflections.
export function environment(scene,shore){
 const w=128,h=64,data=new Uint16Array(w*h*4);
 const sky=shore?[.52,.72,1]:[.06,.55,.82];
 const horizon=shore?[1.5,.78,.38]:[.04,.21,.31];
 const sun=shore?new T.Vector3(20,14,-35):new T.Vector3(-20,35,18);
 sun.normalize();
 const dir=new T.Vector3();
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
  const lat=Math.PI*((y+.5)/h-.5),lon=Math.PI*(2*(x+.5)/w-1);
  dir.set(Math.cos(lat)*Math.cos(lon),Math.sin(lat),Math.cos(lat)*Math.sin(lon));
  const glow=8*Math.pow(Math.max(0,dir.dot(sun)),96);
  const i=4*(y*w+x);
  for(let c=0;c<3;c++){
   const light=sky[c]*Math.max(0,dir.y)+horizon[c]*(Math.exp(-4*Math.abs(dir.y))+.08+glow);
   data[i+c]=T.DataUtils.toHalfFloat(light);
  }
  data[i+3]=T.DataUtils.toHalfFloat(1);
 }
 const map=new T.DataTexture(data,w,h,T.RGBAFormat,T.HalfFloatType);
 map.mapping=T.EquirectangularReflectionMapping;
 map.colorSpace=T.LinearSRGBColorSpace;
 map.needsUpdate=true;
 scene.environment=map;
 scene.environmentIntensity=shore ? .55 : .45;
}
