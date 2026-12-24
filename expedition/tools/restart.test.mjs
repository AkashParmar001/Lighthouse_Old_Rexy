import {test} from 'node:test';
import assert from 'node:assert/strict';
import {fork} from 'node:child_process';
import {once} from 'node:events';
import {mkdtempSync,rmSync,readFileSync,writeFileSync} from 'node:fs';
import {join} from 'node:path';
import {tmpdir} from 'node:os';
import {setTimeout as delay} from 'node:timers/promises';

test('standalone server restores a real torch scan and private seat after restart',async()=>{
 const dir=mkdtempSync(join(tmpdir(),'luma-test-'));
 let host,url;
 async function start(){
  host=fork(new URL('../server.mjs',import.meta.url),['127.0.0.1','0'],{env:{...process.env,LUMA_SAVE_DIR:dir,LUMA_LOCAL_KEY:''}});
  const [port]=await once(host,'message',{signal:AbortSignal.timeout(15000)});
  url='http://127.0.0.1:'+port+'/sync';
 }
 const data={code:'DIVE01',avatar:0,investigation:true,size:1,x:-4.5,z:21,lift:0,yaw:0};
 async function send(action){
  const res=await fetch(url,{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({...data,action})});
  assert.equal(res.status,200);
  const frame=await res.json();data.key=frame.key;return frame.investigation;
 }
 try{
  await start();await send();await send({gear:'torch'});
  let c;
  for(let i=0;i<23;i++){await delay(150);c=await send()}
  const answer=c.markers[0].choices.indexOf('The ID card and crew manifest');
  assert.deepEqual((await send({evidence:0,answer})).found,[0]);
  host.kill();await once(host,'exit');
  const file=join(dir,'DIVE01.json'),saved=JSON.parse(readFileSync(file,'utf8'));
  saved.players[0][1].last-=60000;
  writeFileSync(file,JSON.stringify(saved));
  await start();
  const lobby=await (await fetch(new URL('/roles?code=DIVE01&size=12',url))).json();
  assert.equal(lobby.used,0);
  assert.equal(lobby.capacity,1);
  assert.deepEqual((await send()).found,[0]);
 }finally{host?.kill();rmSync(dir,{recursive:true,force:true})}
});

test('captain creates lobby, guest joins, only captain starts linked campaign',async()=>{
 const host=fork(new URL('../server.mjs',import.meta.url),['127.0.0.1','0'],{env:{...process.env,LUMA_SAVE_DIR:'',LUMA_LOCAL_KEY:'',LUMA_CLOUD_PROJECT:''}});
 try{
  const [port]=await once(host,'message',{signal:AbortSignal.timeout(20000)});
  const send=async(body,status=200)=>{
   const res=await fetch('http://127.0.0.1:'+port+'/sync',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({code:'NEW',avatar:0,size:2,investigation:true,x:0,z:21,yaw:0,...body})});
   assert.equal(res.status,status);return res.json();
  };
  await send({lobby:'join'},404);
  const a=await send({lobby:'create'});
  assert(a.host&&a.waiting);const code=a.code;
  await send({code,key:a.key,action:{depart:true}},409);
  const b=await send({lobby:'join',code,avatar:1});
  assert(!b.host&&b.waiting);assert.equal(b.crew.length,2);
  assert((await send({code,key:b.key,action:{depart:true}})).waiting);
  const game=await send({code,key:a.key,action:{depart:true}});
  assert(game.investigation.linked);
  assert.equal(game.players.length,2);
  assert.equal((await send({code,key:b.key})).seat,b.crew[1]);
 }finally{host.kill()}
});
