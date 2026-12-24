import test from 'node:test';
import assert from 'node:assert/strict';
import {setTimeout as delay} from 'node:timers/promises';
import {transport} from '../backend/transport.mjs';

function mock(onRequest,options={}){
 const peers=[],requests=[];
 const open=()=>{
  const ws={
   close(){this.closed=true},
   emit(data){this.onmessage({data:JSON.stringify(data)})},
   send(raw){
    const msg=JSON.parse(raw);
    if(msg.secret){this.emit({ready:true,ping:true});return}
    requests.push(msg);onRequest(this,msg,peers);
   }
  };
  peers.push(ws);queueMicrotask(()=>ws.onopen());return ws;
 };
 return {peers,requests,...transport('ws://localhost','test',{open,cloud:true,backoff:1,timeout:100,heartbeat:5000,...options})};
}

test('lost save acknowledgement reconnects and a late close cannot cancel the new socket',async()=>{
 const client=mock((ws,m,peers)=>{
  if(peers.length===1)return ws.onclose();
  peers[0].onclose();
  ws.emit({id:m.id,data:true});
 });
 assert.equal(await client.exchange({op:'save',code:'QA1',snapshot:{n:3}}),true);
 assert.equal(client.peers.length,2);
 assert.deepEqual(client.requests.map(m=>m.snapshot.n),[3,3]);
 assert.notEqual(client.requests[0].id,client.requests[1].id);
});
test('a silent socket times out even if no close event follows',async()=>{
 const client=mock((ws,m,peers)=>{
  if(peers.length===2)ws.emit({id:m.id,data:[]});
 },{timeout:20});
 assert.deepEqual(await client.exchange({op:'restore',code:'ALL'}),[]);
 assert(client.peers[0].closed);
});
test('retries are bounded and movement frames are never replayed',async()=>{
 const client=mock(ws=>ws.onerror());
 await assert.rejects(client.exchange({op:'restore'}));
 assert.equal(client.requests.length,3);
 await assert.rejects(client.exchange({op:'frame'}));
 assert.equal(client.requests.length,4);
});
test('negotiated heartbeat checks a quiet stream once and stops when idle',async()=>{
 const client=mock((ws,m)=>ws.emit({id:m.id,data:true}),{heartbeat:10});
 await client.exchange({op:'save'});
 await delay(50);
 assert.deepEqual(client.requests.map(r=>r.op),['save','ping']);
});
test('concurrent saves reconnect through one replacement connection',async()=>{
 const client=mock((ws,m,peers)=>{
  if(peers.length===1)return setImmediate(()=>ws.onclose());
  ws.emit({id:m.id,data:m.code});
 });
 assert.deepEqual(await Promise.all(['AAA','BBB'].map(code=>client.exchange({op:'save',code}))),['AAA','BBB']);
 assert.equal(client.peers.length,2);
});
