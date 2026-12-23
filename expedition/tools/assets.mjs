import assert from 'node:assert/strict';
import {readFileSync,readdirSync,lstatSync} from 'node:fs';
import {validateBytes} from 'gltf-validator';
import world from '../world/sites.json' with {type:'json'};
import crew from '../avatars/crew.json' with {type:'json'};
import story from '../story/chapters.json' with {type:'json'};
import endings from '../story/endings.json' with {type:'json'};

const root=new URL('../',import.meta.url);
const fields=(obj,list)=>assert.deepEqual(Object.keys(obj).sort(),list.split(' ').sort());
function text(value,max){
 assert(typeof value==='string' && value.trim()===value && value.length>0 &&
  value.length<=max && !/[<>\x00-\x1f]/.test(value),'Invalid text, limit '+max+': '+String(value).slice(0,60));
}
export function checkData(map=world,avatars=crew,chapters=story,finals=endings){
 const ids='bell garden wreck court gate archives chapel market theatre station bridge lanterns nursery shipyard lighthouse observatory';
 const memoryCount=15;
 const observatoryId='observatory';
 assert.deepEqual(map.map(p=>p.id),ids.split(' '));
 fields(chapters,ids);
 assert.deepEqual(avatars.map(d=>d.id),['mira','kael','lyra','orin']);
 for(const [i,p] of map.entries()){
  fields(p,'id name x z model');text(p.name,18);
  assert([p.x,p.z].every(n=>Number.isInteger(n)&&Math.abs(n)<=76),p.id+' outside map');
  if(p.id===observatoryId)assert.deepEqual([p.x,p.z],[0,0]);
  for(const q of map.slice(0,i))assert(Math.hypot(p.x-q.x,p.z-q.z)>=20,'Landmarks overlap');
  for(const x of [-4.5,-1.5,1.5,4.5])assert(Math.hypot(x-p.x,21-p.z)>=12,'Spawn blocked');
  const c=chapters[p.id];
  fields(c,'title body choices signal speaker love past');
  text(c.title,60);text(c.body,750);text(c.signal,100);text(c.speaker,40);
  text(c.love,400);text(c.past,400);
  const isObservatory=p.id===observatoryId;
  assert(Array.isArray(c.choices)&&c.choices.length===(isObservatory?0:2));
  assert.equal(new Set(c.choices).size,c.choices.length);
  c.choices.forEach(s=>text(s,40));
 }
 assert.equal(map.length,memoryCount+1);
 for(const d of avatars){
  fields(d,'id name role color quote model');
  text(d.name,12);assert.equal(d.name.toLowerCase(),d.id);
  text(d.role,14);text(d.quote,120);assert(typeof d.color==="string" && /^#[0-9a-f]{6}$/i.test(d.color));
 }
 assert.equal(new Set(avatars.map(a=>a.color.toLowerCase())).size,4);
 assert.equal(finals.length,3);
 for(const e of finals){fields(e,'choice title body');text(e.choice,40);text(e.title,60);text(e.body,1000)}
 assert.equal(new Set(finals.map(e=>e.choice)).size,3);
}
export async function checkGlb(bytes,avatar){
 assert(bytes.length<=(avatar?3:4)*1024*1024,'GLB too large');
 const report=await validateBytes(bytes,{maxIssues:50});
 assert.equal(report.issues.numErrors,0,JSON.stringify(report.issues.messages.slice(0,4)));
 assert.equal(bytes.toString('ascii',0,4),'glTF');
 const g=JSON.parse(bytes.toString('utf8',20,20+bytes.readUInt32LE(12)));
 assert.equal(g.asset.version,'2.0');
 assert(!g.extensionsUsed?.length && !g.cameras?.length,'Remove extensions and cameras');
 assert(g.scenes.length===1 && g.scenes[0].nodes.length===1,'Export one root');
 assert(g.buffers.length===1 && !g.buffers[0].uri);
 assert((g.images?.length??0)<=4);
 for(const img of g.images??[]){
  assert(!img.uri && Number.isInteger(img.bufferView) && ['image/png','image/jpeg'].includes(img.mimeType),'Embed PNG/JPEG');
 }
 const textures=report.info.resources.filter(r=>r.image).map(r=>r.image);
 assert.equal(textures.length,g.images?.length??0,'Unreadable image');
 for(const img of textures){
  assert(img.width<=1024 && img.height<=1024,'Texture exceeds 1024');
 }
 let triangles=0,draws=0;
 for(const n of g.nodes){
  if(n.mesh===undefined)continue;
  for(const p of g.meshes[n.mesh].primitives){
   assert((p.mode??4)===4 && !p.targets && p.attributes.NORMAL!==undefined,'Use triangles with normals, no morphs');
   triangles+=g.accessors[p.indices??p.attributes.POSITION].count/3;draws++;
  }
 }
 assert(triangles>0 && triangles<=(avatar?12000:20000) && draws<=(avatar?6:10),'Mesh budget exceeded');
 const clips=g.animations??[];
 if(avatar){
  assert(g.skins?.length===1 && g.skins[0].joints.length<=64,'Use one rig, max 64 joints');
  assert.deepEqual(clips.map(c=>c.name).sort(),['Idle','Swim']);
 }else assert(!clips.length && !g.skins?.length,'Map must be static');
}
export async function assets(){
 checkData();
 const files=[];
 for(const [dir,items] of [['world',world],['avatars',crew],['story',[]]]){
  const allowed=new Set(['README.md','CREDITS.md',...({world:['sites.json'],avatars:['crew.json'],story:['chapters.json','endings.json']})[dir]]);
  for(const item of items){
   if(item.model===null)continue;
   assert.equal(item.model,item.id+'.glb');
   allowed.add(item.model);
   const path=dir+'/'+item.model,url=new URL(path,root);
   assert(lstatSync(url).isFile());
   await checkGlb(readFileSync(url),dir==='avatars');
   files.push(path);
  }
  const entries=readdirSync(new URL(dir+'/',root));
  for(const entry of entries)assert(allowed.has(entry),'Unlisted file: '+dir+'/'+entry);
  for(const path of files.filter(p=>p.startsWith(dir+'/')))assert(entries.includes(path.split('/')[1]),'Check filename case');
 }
 return files;
}
