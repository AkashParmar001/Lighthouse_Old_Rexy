import {ground} from './physics.mjs';
import {kit,surface} from './surfaces.mjs';
import {environment} from './cinematic.mjs';
import * as T from 'three';
const {sin,cos,PI}=Math;

// Real geometry for the harbour flyover. It shares the existing WebGL context.
export function harbour(){
 const scene=new T.Scene(),camera=new T.PerspectiveCamera(48,1,.15,320);
 environment(scene,true);
 scene.fog=new T.FogExp2(0xf7b887,.014);
 scene.add(new T.HemisphereLight(0xffeac8,0x428698,1.6));
 const key=new T.DirectionalLight(0xffd48b,3);key.position.set(20,14,-35);scene.add(key);
 const time={value:0};
 const sky=new T.Mesh(new T.SphereGeometry(205,32,18),new T.ShaderMaterial({
  side:T.BackSide,depthWrite:false,uniforms:{time},
  vertexShader:`varying vec3 dir;void main(){dir=position;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}`,
  fragmentShader:`
   varying vec3 dir;uniform float time;
   void main(){
    vec3 d=normalize(dir);
    vec3 col=mix(vec3(1.,.45,.21),vec3(.025,.2,.39),smoothstep(-.04,.46,d.y));
    float sun=max(dot(d,normalize(vec3(.32,.16,-1.))),0.);
    vec2 p=d.xz/(.25+max(0.,d.y));
    float clouds=sin(p.x*6.+time*.05+sin(p.y*6.))+sin(p.y*26.+sin(p.x*4.))+.38*sin(p.y*64.);
    col=mix(col,vec3(1.,.63,.46),smoothstep(.42,2.4,clouds)*.58);
    col+=vec3(1.,.57,.18)*pow(sun,28.)+vec3(1.)*smoothstep(.9986,.999,sun);
    gl_FragColor=vec4(col,1.);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
   }`
 }));
 scene.add(sky);
 const sea=new T.PlaneGeometry(230,230,184,184);sea.rotateX(-PI/2);
 scene.add(new T.Mesh(sea,new T.ShaderMaterial({uniforms:{time},
  vertexShader:`
   uniform float time;varying vec3 wp;
   void main(){wp=position;
    wp.y=.18*sin(wp.x*.7+wp.z*.5+time)+.12*sin(wp.z*1.2-time*.87);
    gl_Position=projectionMatrix*modelViewMatrix*vec4(wp,1.);
   }`,
  fragmentShader:`
   uniform float time;varying vec3 wp;
   void main(){
    vec3 view=normalize(cameraPosition-wp);
    vec3 n=normalize(cross(dFdx(wp),dFdy(wp)));
    n.x+=.075*sin(wp.x*4.5+wp.z*3.+sin(wp.x*1.7+time)+time);
    n.z+=.095*sin(wp.z*7.+time*2.+sin(wp.x*6.));
    n=normalize(n);float f=pow(1.-max(dot(view,n),0.),3.);
    vec3 reflected=reflect(-view,n);
    float hot=max(dot(reflected,normalize(vec3(.32,.16,-1.))),0.);
    vec3 col=mix(vec3(.004,.113,.16),vec3(.34,.56,.64),f);
    col+=vec3(1.,.47,.12)*(pow(hot,52.)*.65+pow(hot,490.)*2.);
    vec3 sky=mix(vec3(1.1,.56,.32),vec3(.16,.44,.75),smoothstep(0.,.6,reflected.y));
    col=mix(col,sky,.12+.55*f);
    vec2 q=(wp.xz+vec2(11.,14.))/vec2(9.,7.);
    float shore=abs(length(q)-1.)*7.;
    vec2 pier=abs(wp.xz-vec2(-4.,5.38));
    float posts=length(vec2(pier.x-1.9,mod(pier.y+1.66,3.32)-1.66));
    float edge=min(shore,pier.y<13.?posts:50.);
    float spray=sin(11.*wp.x+time*2.)*sin(wp.z*9.-time)+sin(edge*13.-time*3.);
    col=mix(col,vec3(.83,1.,.95),.84*(1.-smoothstep(.15,1.35,edge))*smoothstep(-.85,.78,spray));
    col=mix(col,vec3(1.,.52,.26),smoothstep(36.,130.,distance(cameraPosition,wp)));
    gl_FragColor=vec4(col,1.);
    #include <tonemapping_fragment>
    #include <colorspace_fragment>
   }`
 })));
 const cube=new T.BoxGeometry(),rock=kit.basalt,mats=new Map();
 function put(root,geo,color,x,y,z,w=1,h=1,d=1){
  if(!mats.has(color))mats.set(color,new T.MeshStandardMaterial({color,roughness:.64,...(geo===rock?surface('rock'):[0x935730,0x593f33].includes(color)?surface('wood'):color===0x153848?surface('iron'):{})}));
  const o=new T.Mesh(geo,mats.get(color));o.position.set(x,y,z);o.scale.set(w,h,d);root.add(o);return o;
 }
 for(let i=0;i<32;i++){
  const a=i*2.4;
  put(scene,rock,0x344765,69*cos(a),-3,68*sin(a),12,6+7*sin(i)**2,13);
 }
 for(let i=0;i<16;i++)put(scene,rock,0x30444a,-11+6*cos(i*2.4),.2,-14+4*sin(i*2.4),3,1.8+sin(i)**2,3);
 for(let i=0;i<5;i++)put(scene,new T.CylinderGeometry(2.4-i*.25,2.65-i*.25,2.8,32),i%2?0xb63c29:0xffebbf,-11,3.2+2.8*i,-14);
 for(const [y,r,h] of [[15.8,2.4,.38],[18.3,2.1,.3]])put(scene,new T.CylinderGeometry(r,r,h,32),0x182934,-11,y,-14);
 put(scene,new T.ConeGeometry(2.25,1.7,24),0x8b3226,-11,19.2,-14);
 for(let i=0;i<10;i++)put(scene,cube,0x183341,-11+1.5*cos(i*PI/5),17,-14+1.5*sin(i*PI/5),.1,2.4,.1);
 const lantern=put(scene,new T.SphereGeometry(1,20,16),0xffcc42,-11,17,-14);
 lantern.material.emissive.set(0xffa530);
 const beacon=new T.Group();scene.add(beacon);beacon.position.set(-11,17,-14);
 const cone=new T.Mesh(new T.ConeGeometry(4.8,48,22,1,true),new T.MeshBasicMaterial({color:0xffedb0,transparent:true,opacity:.115,depthWrite:false,blending:T.AdditiveBlending}));
 cone.rotation.z=PI/2;cone.position.x=24;beacon.add(cone);
 for(let i=0;i<30;i++){
  put(scene,cube,0x935730,-4,1.15,17-i*.83,4,.26,.79);
  if(i%4===0)for(const side of [-1,1])put(scene,cube,0x593f33,-4+side*1.9,0,17-i*.83,.32,4.7,.32);
 }
 const boat=new T.Group();scene.add(boat);
 put(boat,cube,0x153848,0,.38,0,3.5,1.75,9);
 put(boat,cube,0xd15d27,0,1.1,0,3.55,.45,9.1);
 put(boat,cube,0xffead1,0,2.05,.6,2.9,1.7,4);
 put(boat,cube,0x143242,0,2.48,.6,3, .68,4.14);
 put(boat,cube,0x1b3844,0,3.15,.6,3.28,.21,4.3);
 put(boat,cube,0x302823,0,4.42,.6,.1,3,.1);
 const birds=[];
 for(let i=0;i<9;i++){
  const b=new T.Group();scene.add(b);birds.push(b);
  for(const side of [-1,1])put(b,cube,0x282233,side*.45,0,0,.94,.064,.26);
 }
 const ball=new T.SphereGeometry(1,16,10),pole=new T.CylinderGeometry(1,1,1,14),ring=new T.TorusGeometry(1,.105,8,32);
 function node(p,x=0,y=0,z=0){const g=new T.Group();p.add(g);g.position.set(x,y,z);return g}
 function glow(p,x,y,z,s,c=0xffbb42){
  const light=put(p,ball,c,x,y,z,s,s,s);
  light.material.emissive.setHex(c);return light;
 }
 // Tapered bow, handrails, windows, radar, life rings and running lights.
 const bow=new T.CylinderGeometry(1,1,1,3);
 put(boat,bow,0x153848,0,.41,-5.1,2.03,1.7,1.8).rotation.y=PI;
 put(boat,bow,0xd15d27,0,1.09,-5.1,2.07,.45,1.8).rotation.y=PI;
 for(const side of [-1,1]){
  for(let j=-3;j<=4;j++)put(boat,pole,0xd3dce0,side*1.59,1.57,j,.04,.76,.04);
  put(boat,cube,0xe6e3d5,side*1.59,1.94,.5,.07,.07,7.2);
  for(let j=-1;j<3;j++)put(boat,cube,0xe8dee0,side*1.51,2.45,j,.09,.78,.11);
  put(boat,ring,0xef5628,side*1.68,1.93,2.75,.48,.48,.48).rotation.y=PI/2;
  glow(boat,side*1.56,3.36,-1,.12,side>0?0xee3118:0x29ffc8);
 }
 put(boat,cube,0xedeee2,0,5.3,.6,1.88,.13,.13);
 glow(boat,0,6,.6,.14);
 const {locations,floor,animate}=landscapes(scene,put,cube,rock,ball,pole,ring,node,glow);
 const coast=scene.children.filter(o=>!o.isLight&&!locations.includes(o)&&o!==floor);
 const bell=node(scene);
 put(bell,ball,0xe9a12c,0,0,0,1.24,1.31,1.24);
 for(const s of [-1,1])put(bell,pole,0x18333d,0,s*.8,0,1.14,.17,1.14);
 put(bell,ring,0x633628,0,.13,1.06,.65,.65,.65);
 put(bell,ball,0x092e42,0,.13,1.06,.58,.58,.2);
 glow(bell,0,1.44,0,.2,0x74ffeb);
 return (renderer,t,aspect,site=0,helm={x:0,z:0,yaw:0})=>{
  const deep=site>=4;
  for(const obj of coast)obj.visible=!deep;
  for(const [i,g] of locations.entries())g.visible=i===site;
  floor.visible=bell.visible=deep;
  scene.background=deep?new T.Color(0x063455):null;
  scene.fog.color.setHex(deep?0x063455:0xf7b887);
  scene.fog.density=deep?.036:.014;
  animate(t,site);

  const bx=[3,1,6,6][site]??0,bz=[-3,1,3,4][site]??5;
  const hx=bx+helm.x,hz=bz+helm.z;
  bell.position.set(hx,3+.2*sin(t),hz);bell.rotation.y=helm.yaw;
  time.value=t;beacon.rotation.y=t*.65;
  boat.position.set(hx,.13*sin(t*1.4),hz);boat.rotation.set(.03*sin(t*.71),helm.yaw,.06*sin(t));
  birds.forEach((b,i)=>{
   const a=t*.15+i*2.4;
   b.position.set(17*sin(a),10+i*.55+sin(a*3),-18+7*cos(a));
   b.rotation.y=a; b.children.forEach((o,k)=>o.rotation.z=(k?1:-1)*.5*sin(t*4+i));
  });
  camera.aspect=aspect;camera.updateProjectionMatrix();
  const range=aspect<1?24:14;
  const a=helm.yaw+(site===0?.28:site===1?.56:site===2?-.44:0);
  camera.position.set(hx+range*sin(a),deep?6:site===1?9:6,hz+range*cos(a));
  camera.lookAt(hx-6*sin(a),deep?3.7:site===1?6:3.3,hz-6*cos(a));sky.position.copy(camera.position);
  renderer.render(scene,camera);
 };
}

// A swimming humpback with tapered tail, swept flukes and articulated flippers.
export function wildlife(level,group,obj,nested=false){
 const sites=nested?null:worldSites(level);
 const whale=group(level),tail=group(whale,0,0,-2.65);
 const back='#16314a',belly='#80acb7';
 obj(whale,'ball',back,0,0,.7,1.58,1.43,4.35);
 obj(whale,'ball',belly,0,-.48,1.05,1.45,1,3.88);
 obj(whale,'spike',back,0,1.05,-1.15,.28,1.3,.7).rotation.x=-.52;
 obj(tail,'ball',back,0,0,-.9,.82,.72,2.85);
 const fins=[];
 for(const side of [-1,1]){
  obj(whale,'ball','!#60e0df',side*1.14,-.1,3.18,.12);
  const fin=group(whale,side*1.05,-.5,1.1);fins.push(fin);
  obj(fin,'ball',belly,side*1.59,0,-.94,2.44,.15,.51).rotation.y=side*.57;
  obj(tail,'ball',back,side*1.15,0,-3.55,1.69,.14,.64).rotation.y=side*.32;
  for(let i=0;i<6;i++)obj(whale,'ball',belly,side*(.35+i*.1),.5,4.33-i*.085,.088);
 }
 return (t,x,z,site)=>{
  sites?.(t,site);
  const a=t*.089;
  const canyon=site===8;
  whale.position.set((canyon?x:0)+23*sin(a),(canyon?9:14)+sin(a*3)*2,(canyon?z-22:-13)+12*cos(a));
  whale.rotation.set(.1*cos(a*3),Math.atan2(23*cos(a),-12*sin(a)),.08*sin(a*2));
  tail.rotation.x=.35*sin(t*1.65);
  fins.forEach((fin,i)=>fin.rotation.z=(i?1:-1)*(.1+.22*cos(t*1.65)));
 };
}

function landscapes(scene,put,cube,rock,ball,pole,ring,node,glow){
 const locations=Array.from({length:12},()=>node(scene));
 const sphere=0x154a55;
 for(let i=0;i<4;i++){
  const x=-8-i*2,z=7-i*3;
  put(locations[0],cube,0x754328,x,1,z,5,1.8,2.6);
  for(let j=0;j<8;j++)put(locations[0],cube,j%2?0xad3934:0xffe2ae,x-2.16+j*.62,3.8,z,.63,.15,3.5).rotation.x=.25;
  for(const dx of [-2,2])put(locations[0],pole,0x50271e,x+dx,2.2,z,.08,4,.08);
 }
 for(let i=0;i<8;i++){
  const a=i*.785;
  put(locations[1],cube,0x543f37,-11+2.45*cos(a),16.52,-14+2.45*sin(a),.095,1.6,.095);
 }
 put(locations[1],ring,0x49392d,-11,17.2,-14,2.5,2.5,2.5).rotation.x=PI/2;
 for(let j=0;j<6;j++){
  put(locations[2],cube,0xffd6b6,10+j*6,.07,-10,5.99,.7,32);
  put(locations[2],cube,j%2?0xe9879b:0xebafac,10+j*6,.43,-10,5.42,.09,31);
 }
 for(let i=0;i<12;i++){
  const g=node(locations[2],12+sin(i*4.2)*3,.45,-8+cos(i*3)*5);
  put(g,ball,0xff7893,0,1,0,.27,.26,.49);
  put(g,pole,0xdb5573,0,1.38,.32,.045,.82,.045).rotation.x=.23;
  put(g,ball,0xff7698,0,1.82,.48,.15,.13,.17);
  put(g,pole,0x472439,0,.47,0,.028,.91,.028);
 }
 function ferry(p,x,y,z){
  const g=node(p,x,y,z);
  put(g,cube,0x582e29,0,1,0,13,2.3,4);
  put(g,cube,0xa87448,0,3,0,10,2,3.6);
  for(let j=-4;j<=4;j++)put(g,cube,0x142535,j,3,1.83,.73,.87,.09);
  for(const s of [-1,1])put(g,pole,0x332527,s*2.7,4.8,0,.71,2.2,.71);
  return g;
 }
 ferry(locations[3],6,1,-17);
 for(let j=0;j<4;j++){
  put(locations[3],cube,0x4d3533,j*3+1,0,-17,1,3,7);
  put(locations[3],cube,0xbf8229,j*5,4,-24,.38,11,.48);
  put(locations[3],cube,0xdc9b35,j*5,10,-22,.33,.44,9).rotation.x=-.28;
 }
 const floor=node(scene);
 put(floor,cube,0x1d5860,0,-1,0,190,1.9,190);
 for(let i=0;i<75;i++)put(floor,rock,0x215962,sin(i*2.4)*(11+i%30),-.35,cos(i*2.4)*(11+i%30)-14,2+i%4,1+i%3,3);
 const animals=[];
 function fish(site,x,y,z,c,size){
  const g=node(locations[site],x,y,z);g.scale.setScalar(size);
  put(g,ball,c,0,0,0,1,.52,.38);
  put(g,rock,c,-1,0,0,.39,.58,.1);
  for(const s of [-1,1])glow(g,.57,.13,.31*s,.07,0x8affef);
  animals.push({g,x,y,z});return g;
 }
 for(let i=0;i<48;i++){
  const x=sin(i*3.8)*13,z=-10+cos(i*2.4)*8;
  const stem=put(locations[4],pole,i%2?0x348658:0x5e963b,x,3,z,.13,6,.17);
  stem.rotation.z=.25*sin(i);
  put(locations[4],ball,0x6dc255,x+.5,5,z,.41,2.47,.12).rotation.z=-.35;
  put(locations[5],rock,[0xff6268,0xff9544,0xce5091,0x18c3a6][i%4],x,1,z,1.5,1+i%4*.6,.7);
 }
 const turtle=fish(4,0,5,-2,0x457544,1.4);
 put(turtle,ball,0x97bd57,1.1,0,0,.35,.31,.34);
 for(const s of [-1,1])put(turtle,ball,0x64a77a,.3,0,s*.7,.32,.14,.69);
 for(let i=0;i<13;i++)fish(5,sin(i*2)*7,2+i%5,-4-i*.6,i%2?0x1ac0ae:0xffab38,.73);
 ferry(locations[6],-1,.1,-9).rotation.z=-.21;
 for(let i=0;i<8;i++)put(locations[6],cube,0x804832,i*1.7-7,.25,-2+sin(i)*2,2.3,.25,.5).rotation.y=i;
 for(let i=0;i<3;i++){
  const arch=node(locations[7],0,0,-5-i*7);
  for(let n=0;n<13;n++)put(arch,rock,0x423565,8*cos(n*PI/12),8*sin(n*PI/12),0,2.1,2.3,3);
  for(let j=0;j<5;j++)glow(arch,j-2,6+sin(j),2,.12,0xb670ff);
 }
 const oct=node(locations[7],0,2,-3);
 put(oct,ball,0xd94670,0,0,0,1,1.35,1);
 for(let i=0;i<8;i++)put(oct,ball,0xd94670,1.2*cos(i*PI/4),-.97,1.2*sin(i*PI/4),.23,.22,1.42).rotation.y=PI/2-i*PI/4;
 for(const s of [-1,1])glow(oct,s*.43,0,.88,.14);
 for(const k of [8,10])for(let n=0;n<24;n++)put(locations[k],rock,0x0e3548,(n%2?1:-1)*(12+sin(n)),0,5-n*1.8,6,9+n%7,5);
 const pod=wildlife(locations[8],node,(root,type,color,...args)=>put(root,type==='spike'?rock:ball,Number('0x'+color.replace(/^!?#/,'')),...args),true);
 fish(8,-2,5,-5,0x406a85,2.7);
 for(let n=0;n<7;n++){
  const h=3+n%4*1.4,x=cos(n*2.4)*8,z=sin(n*2.4)*6-10;
  put(locations[9],rock,0x19242b,x,0,z,1.9,h,2);
  glow(locations[9],x,h*.8,z,.84,0xff5020);
  for(let j=0;j<6;j++)glow(locations[9],x+sin(j)*.45,h+j*.63,z,.13,0xff9955);
 }
 for(let i=0;i<20;i++)fish(10,cos(i)*5,2+i%7,-3-i*.68,0x125d71,.63);
 put(locations[10],ring,0xd2af59,0,2,-8,2.3,2.3,2.3);
 for(let i=0;i<23;i++){
  const x=i%8*3.2-11,y=Math.floor(i/8)*3.6,z=-8-y;
  put(locations[11],cube,0x936345,x,y/2+1.8,z,3,y+3.6,4.5);
  put(locations[11],cube,0x193048,x,y+1.4,z+2.28,1.3,2.8,.15);
  put(locations[11],ball,0xb57c45,x,y+3.54,z,1.5,1.1,1.5);
  glow(locations[11],x,y+1.65,z+2.55,.26);
 }

 function animate(t,site){
  for(const {g,x,y,z} of animals){
   if(!g.parent.visible)continue;
   const a=t*.43+x+z;
   g.position.set(x+2.7*sin(a),y+.38*cos(a*1.4),z+cos(a));
   g.rotation.y=Math.atan2(sin(a),2.7*cos(a));g.rotation.z=.11*cos(t*2.2+x);
  }
  if(site===8)pod(t,0,0,8);
 }
 return {locations,floor,animate};
}
function worldSites(level){
 const cube=new T.BoxGeometry(),rock=new T.DodecahedronGeometry(),mats=new Map();
 function put(root,geo,color,x,y,z,w=1,h=1,d=1){
  if(!mats.has(color))mats.set(color,new T.MeshStandardMaterial({color,roughness:.64}));
  const o=new T.Mesh(geo,mats.get(color));o.position.set(x,y,z);o.scale.set(w,h,d);root.add(o);return o;
 }
 const ball=new T.SphereGeometry(1,16,10),pole=new T.CylinderGeometry(1,1,1,14),ring=new T.TorusGeometry(1,.105,8,32);
 function node(p,x=0,y=0,z=0){const g=new T.Group();p.add(g);g.position.set(x,y,z);return g}
 function glow(p,x,y,z,s,c=0xffbb42){
  const light=put(p,ball,c,x,y,z,s,s,s);
  light.material.emissive.setHex(c);return light;
 }

 const set=landscapes(new T.Group(),put,cube,rock,ball,pole,ring,node,glow);
 const anchors=[[-55,55],[50,55],[68,5],[-65,-30],[35,-65],[-32,-65],[8,-48],[-55,-55]];
 anchors.forEach(([x,z],i)=>{
  // Keep the approach and chase camera clear of the kelp, wreck and terraces.
  const offset=[1,4,0,8,8,4,8,-2][i];
  const g=set.locations[i+4];g.position.set(x,ground(x,z),z+offset);level.add(g);
 });
 return (t,site)=>{
  set.locations.forEach((g,i)=>g.visible=i>=4&&i===site);
  set.animate(t,site);
 };
}
