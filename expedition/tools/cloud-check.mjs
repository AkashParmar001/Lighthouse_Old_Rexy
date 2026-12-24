// One disposable solo room. Read the host credential from a private stdin pipe.
import {readFileSync} from 'node:fs';
import {randomUUID} from 'node:crypto';
import {fork} from 'node:child_process';
import {once} from 'node:events';
import {setTimeout as wait} from 'node:timers/promises';
import assert from 'node:assert/strict';

const secret=readFileSync(0,'utf8').trim();
assert(/^[a-f0-9]{64}$/.test(secret),'Invalid host credential');
const env={...process.env,LUMA_CLOUD_KEY:secret,LUMA_CLOUD_PROJECT:'luma-expedition',
 LUMA_LOCAL_KEY:'',EXPEDITION_SERVERPOD:'',LUMA_SAVE_DIR:'',ECHO_DISABLE_MODEL:'1'};
let host,url,interrupted=false,restored=false;
const testRetry=process.argv.includes('--drop-stream');
async function start(){
 host=fork(new URL('../server.mjs',import.meta.url),['127.0.0.1','0'],{
  env:{...env,LUMA_QA_ROOM:p.code},execArgv:testRetry?['--import',new URL('./drop-stream.mjs',import.meta.url).href]:[]
 });
 host.on('message',value=>{if(value==='disconnect-test')interrupted=true;if(value==='restored-echo')restored=true});
 let port;
 do{[port]=await once(host,'message',{signal:AbortSignal.timeout(70000)})}while(typeof port!=='number');
 url='http://127.0.0.1:'+port+'/sync';
}
async function stop(){
 if(!host||host.exitCode!==null||host.signalCode!==null)return;
 const finished=once(host,'exit');host.kill();await finished;
}
const p={code:'QA'+randomUUID().slice(0,8).toUpperCase(),avatar:0,size:1,investigation:true,x:-4.5,z:21,lift:0,yaw:0};
async function sync(action){
 const res=await fetch(url,{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({...p,action}),signal:AbortSignal.timeout(16000)});
 assert.equal(res.status,200);
 const data=await res.json();assert.equal(data.live,true);
 if(p.key)assert(data.key===p.key,'Unexpected session change');
 p.key=data.key;
 return data.investigation;
}
try{
 await start();await sync();await sync({gear:'torch'});
 let c;
 for(let i=0;i<32;i++){
  await wait(150);c=await sync();
  if(c.markers[0].choices)break;
 }
 const answer=c.markers[0].choices.indexOf('The ID card and crew manifest');
 assert.deepEqual((await sync({evidence:0,answer})).found,[0]);
 if(testRetry){
  const response=await fetch(url.replace('/sync','/echo'),{method:'POST',headers:{'content-type':'application/json'},
   body:JSON.stringify({...p,ask:{id:-1,topic:'hint'}}),signal:AbortSignal.timeout(12000)});
  assert.equal(response.status,200);
  assert.equal((await response.json()).name,'ECHO');
  assert(interrupted,'The stream interruption was not exercised');
 }
 for(let n=0;n<100;n++){
  const res=await fetch(url,{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify(p),signal:AbortSignal.timeout(12000)});
  assert.equal(res.status,200);
  const state=await res.json();
  if(!state.cloudPending)break;
  assert(n<99,'Cloud checkpoint remained pending');
  await wait(300);
 }
 await stop();await start();
 assert.deepEqual((await sync()).found,[0]);
 if(testRetry)assert(restored,'ECHO conversation missing or duplicated after restart');
 if(testRetry)console.log('PASS ECHO request survived dropped checkpoint connection');
 console.log('PASS authenticated WSS, Reception scan and PostgreSQL restore after host restart',p.code);
}finally{await stop()}
