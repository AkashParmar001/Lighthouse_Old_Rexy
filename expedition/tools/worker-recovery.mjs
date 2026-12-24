// Interrupt only the inference process spawned in this isolated test.
import assert from 'node:assert/strict';
import cp from 'node:child_process';
import {syncBuiltinESMExports} from 'node:module';
import {setTimeout as wait} from 'node:timers/promises';
let child;
const fork=cp.fork;
cp.fork=(...args)=>child=fork(...args);
syncBuiltinESMExports();
const {classify,health}=await import('../ai/local.mjs');
try{
 assert(health().verified,'Verified model required');
 const first=classify('How did the city disappear?');
 child.kill();
 assert.equal(await first,null);
 assert.equal(health().failures,1);
 assert.equal(await classify('What now?'),null);
 await wait(5200);
 assert.equal(await classify('What was this place like before?'),'past');
 assert.equal(health().starts,2);
 console.log('PASS: interrupted inference, fallback and successful worker restart');
}finally{child?.kill()}
