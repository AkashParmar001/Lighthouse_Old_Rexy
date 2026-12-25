import * as T from 'three';
import {GLTFLoader} from '../node_modules/three/examples/jsm/loaders/GLTFLoader.js';

const {scene}=await new GLTFLoader().loadAsync('./engine/reef-kit.glb');
export const kit=Object.fromEntries(scene.children[0].children.map(m=>[m.name,m.geometry]));
export const current={value:0};
const cache=new Map();
const {sin,cos,PI}=Math;
function texture(data,repeat,color=false){
 const t=new T.DataTexture(data,256,256);
 if(color)t.colorSpace=T.SRGBColorSpace;
 t.wrapS=t.wrapT=T.RepeatWrapping;
 t.repeat.setScalar(repeat);
 t.generateMipmaps=true;t.minFilter=T.LinearMipmapLinearFilter;t.magFilter=T.LinearFilter;
 t.needsUpdate=true;return t;
}
// Periodic, seeded height fields. G and B carry roughness and metalness.
export function surface(kind){
 if(cache.has(kind))return cache.get(kind);
 const h=new Float32Array(65536),albedo=new Uint8Array(262144),normal=albedo.slice(),orm=albedo.slice();
 let seed=723;
 for(let i=0;i<h.length;i++){
  const x=(i%256)*PI/128,y=(i>>8)*PI/128;
  const grit=(seed=Math.imul(seed,16807)>>>0)/4294967296-.5;
  const vein=sin(x*4+2*sin(y*3))+cos(y*5+sin(x*6))+.4*sin(13*x+17*y);
  h[i]=kind==='wood'?sin(26*y+sin(x*3)+vein)+.38*sin(72*y+vein)+grit:
   kind==='sand'?.5*sin(x*9+sin(y*2))+.65*grit:vein+.5*sin(22*y+9*x)+grit;
 }
 for(let i=0;i<h.length;i++){
  const j=i*4,v=h[i],rust=kind==='iron'&&v>-.36;
  const c=Math.min(255,209+v*22);
  albedo.set(rust?[c,108,55,255]:[c,c,c,255],j);
  orm.set([255,kind==='wood'?68+v*14:kind==='iron'&&!rust?95:214+v*9,kind==='iron'?(rust?20:230):0,255],j);
  const dx=v-h[(i&65280)|((i+1)&255)],dy=v-h[(i+256)&65535];
  const k=127/Math.hypot(dx,dy,2);
  normal.set([128+k*dx,128+k*dy,128+k*2,255],j);
 }
 const r=kind==='sand'?52:kind==='wood'?2:1,packed=texture(orm,r);
 const params={map:texture(albedo,r,true),normalMap:texture(normal,r),roughnessMap:packed,metalnessMap:packed,roughness:1,metalness:1};
 cache.set(kind,params);return params;
}
export function sway(shader){
 shader.uniforms.flow=current;
 shader.vertexShader='uniform float flow;\n'+shader.vertexShader.replace('#include <begin_vertex>',`
 #include <begin_vertex>
 #ifdef USE_INSTANCING
  transformed.x+=.68*uv.y*uv.y*sin(flow*1.35+instanceMatrix[3].x+uv.y);
 #endif`);
}

