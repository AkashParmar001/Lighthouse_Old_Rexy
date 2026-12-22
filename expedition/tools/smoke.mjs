import {fork} from 'node:child_process';
import {once} from 'node:events';
import assert from 'node:assert/strict';
const host=fork(new URL('../server.mjs',import.meta.url),['127.0.0.1','0']);
try{
 const [port]=await once(host,'message',{signal:AbortSignal.timeout(10000)});
 const url='http://127.0.0.1:'+port;
 const clients=fork(new URL('../test.mjs',import.meta.url),[url]);
 const [status]=await once(clients,'exit');
 assert.equal(status,0);
}finally{host.kill()}
