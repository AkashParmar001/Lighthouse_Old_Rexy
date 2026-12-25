import assert from 'node:assert/strict';
import {test} from 'node:test';
import {checkData,checkGlb} from './assets.mjs';
import {encode,options,endpoint} from '../backend/serverpod.mjs';
import {places,divers} from '../lore.mjs';
import chapters from '../story/chapters.json' with {type:'json'};

test('reject content that changes game contracts',()=>{
 const map=structuredClone(places);
 map[1].x=map[0].x;map[1].z=map[0].z;
 assert.throws(()=>checkData(map));
 assert.throws(()=>checkData(undefined,divers.toReversed()));
 const script=structuredClone(chapters);
 script.bell.choices.pop();
 assert.throws(()=>checkData(undefined,undefined,script));
});
test('all 177147 expedition states use the agreed wire format',async()=>{
 for(let i=0;i<177147;i++){
  const state=i.toString(3).padStart(11,'0').replaceAll('2','-');
  const book=Array.from(state,(c,id)=>c==='-'?null:{id,choice:+c}).filter(Boolean);
  assert.equal(encode(book),state);
  const bridge=state[1]==='0'&&state[4]==='0'&&(state[0]==='0'||state[5]==='0');
  assert.equal(await options(book,''),state.includes('-')?0:bridge?3:2);
 }
 assert.equal(await options([0,1,2,3,4,5].map(id=>({id,choice:0})),''),0);
});
test('static GLB is valid only in a landmark slot',async()=>{
 const json={asset:{version:'2.0'},scene:0,scenes:[{nodes:[0]}],nodes:[{mesh:0,translation:[1,2,0]}],
 meshes:[{primitives:[{attributes:{POSITION:0,NORMAL:1}}]}],
 buffers:[{byteLength:72}],bufferViews:[{buffer:0,byteLength:36},{buffer:0,byteOffset:36,byteLength:36}],
 accessors:[{min:[0,0,0],max:[1,1,0]},{}].map((a,bufferView)=>({...a,bufferView,componentType:5126,count:3,type:'VEC3'}))};
 const str=JSON.stringify(json);
 const chunk=Buffer.from(str.padEnd(Math.ceil(str.length/4)*4));
 const words=(...values)=>Buffer.from(new Uint32Array(values).buffer);
 const data=Buffer.concat([words(0x46546c67,2,100+chunk.length,chunk.length,0x4e4f534a),chunk,words(72,0x004e4942),
 Buffer.from(new Float32Array([0,0,0,1,0,0,0,1,0,0,0,1,0,0,1,0,0,1]).buffer)]);
 await checkGlb(data,false);
 const {footprint}=await import('../engine/footprint.mjs');
 const cells=await footprint(data,60,60);
 assert(cells.length&&cells.every(c=>c.x>=61&&c.h===3));
 const {setFootprints,sweep}=await import('../engine/physics.mjs');
 setFootprints(cells);
 try{assert(sweep({x:61.25,z:58},61.25,64,0).z<60)}
 finally{setFootprints([])}
 await assert.rejects(checkGlb(data,true));
 await assert.rejects(checkGlb(data.subarray(0,24),false));
});
import {vacancies} from '../backend/roles.mjs';
test('every role selection order fills balanced groups of 1–12',()=>{
 for(let size=1;size<=12;size++){
  const seen=new Set();
  function walk(players,counts){
   const id=counts.join(',');
   if(seen.has(id))return;
   seen.add(id);
   const free=vacancies(size,players);
   assert.equal(free.some(Boolean),players.length<size);
   if(players.length===size)assert(Math.max(...counts)-Math.min(...counts)<=1);
   free.forEach((n,avatar)=>{
    if(n)walk([...players,{avatar}],counts.map((c,i)=>c+Number(i===avatar)));
   });
  }
  walk([],[0,0,0,0]);
 }
});

test('reject arbitrary remote origins and mixed host credentials',()=>{
 assert.equal(endpoint(null,'luma-expedition').origin,'https://luma-expedition.serverpod.space');
 assert.equal(endpoint('http://localhost:8082').port,'8082');
 for(const project of ['bad.example','user@host','x/path','a:443','Xxx'])assert.throws(()=>endpoint(null,project));
 assert.throws(()=>endpoint('http://localhost','luma-expedition'));
 assert.throws(()=>endpoint('http://cloud.example'));
});
