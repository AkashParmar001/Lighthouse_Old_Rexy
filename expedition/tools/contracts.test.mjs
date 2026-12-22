import assert from 'node:assert/strict';
import {test} from 'node:test';
import {checkData,checkGlb} from './assets.mjs';
import {encode,options} from '../backend/serverpod.mjs';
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
test('all 729 expedition states use the agreed wire format',async()=>{
 for(let i=0;i<729;i++){
  const state=i.toString(3).padStart(6,'0').replaceAll('2','-');
  const book=Array.from(state,(c,id)=>c==='-'?null:{id,choice:+c}).filter(Boolean);
  assert.equal(encode(book),state);
  const bridge=state[1]==='0'&&state[4]==='0'&&(state[0]==='0'||state[5]==='0');
  assert.equal(await options(book,''),book.length<3?0:bridge?3:2);
 }
});
test('static GLB is valid only in a landmark slot',async()=>{
 const json={asset:{version:'2.0'},scene:0,scenes:[{nodes:[0]}],nodes:[{mesh:0}],
 meshes:[{primitives:[{attributes:{POSITION:0,NORMAL:1}}]}],
 buffers:[{byteLength:72}],bufferViews:[{buffer:0,byteLength:36},{buffer:0,byteOffset:36,byteLength:36}],
 accessors:[{min:[0,0,0],max:[1,1,0]},{}].map((a,bufferView)=>({...a,bufferView,componentType:5126,count:3,type:'VEC3'}))};
 const str=JSON.stringify(json);
 const chunk=Buffer.from(str.padEnd(Math.ceil(str.length/4)*4));
 const words=(...values)=>Buffer.from(new Uint32Array(values).buffer);
 const data=Buffer.concat([words(0x46546c67,2,100+chunk.length,chunk.length,0x4e4f534a),chunk,words(72,0x004e4942),
 Buffer.from(new Float32Array([0,0,0,1,0,0,0,1,0,0,0,1,0,0,1,0,0,1]).buffer)]);
 await checkGlb(data,false);
 await assert.rejects(checkGlb(data,true));
 await assert.rejects(checkGlb(data.subarray(0,24),false));
});
