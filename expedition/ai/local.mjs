import {fork} from 'node:child_process';
import {readFileSync,statSync} from 'node:fs';
import {createHash} from 'node:crypto';

const model=new URL('../echo.gguf',import.meta.url);
const expected='2e8040ceae7815abe0dcb3540b9995eaa1fa0d2ca9e797d0a635ae4433c68c2d';
const hash=s=>createHash('sha256').update(s).digest('hex');
const enabled=()=>{try{return process.env.ECHO_DISABLE_MODEL!=='1'&&statSync(model).size===105454432&&hash(readFileSync(model))===expected}catch{return false}};
const stats={verified:enabled(),starts:0,hits:0,completed:0,failures:0,fallbacks:0};
const cache=new Map(),pending=new Map(),queue=[];
let worker,active,timer,retry=0;
export const health=()=>({...stats,queued:queue.length,busy:!!active,online:!!worker,cache:cache.size});
function finish(label){
 clearTimeout(timer);
 const job=active;
 active=null;
 if(!job)return;
 if(label){
  if(cache.size>=128)cache.delete(cache.keys().next().value);
  cache.set(job.id,label);stats.completed++;
 }else stats.fallbacks++;
 pending.delete(job.id);job.resolve(label);
}
function lost(w){
 if(worker!==w)return;
 worker=null;retry=Date.now()+5000;stats.failures++;
 w?.kill();
 finish(null);
 while(queue.length){active=queue.shift();finish(null)}
}
function pump(){
 if(active)return;
 while(queue.length){
  active=queue.shift();
  const left=active.deadline-Date.now();
  if(left<=0){finish(null);continue}
  try{
   const starting=!worker;
   if(starting){
    const w=worker=fork(new URL('../infer.mjs',import.meta.url),[],{
     windowsHide:true,stdio:['ignore','ignore','ignore','ipc'],execArgv:[],
     env:Object.fromEntries(Object.entries(process.env).filter(([k])=>
      /^(path|systemroot|windir|temp|tmp|home|userprofile|appdata|localappdata|node_options|comspec|pathext|programfiles|os|processor_architecture)$/i.test(k)))
    });
    stats.starts++;
    for(const event of ['exit','error','disconnect'])w.once(event,()=>lost(w));
    w.on('message',label=>{
     if(w!==worker)return;
     if(!['past','love','bridge','route'].includes(label))return lost(w);
     finish(label);pump();
    });
   }
   const w=worker;
   timer=setTimeout(()=>lost(w),Math.min(starting?16000:8000,left));
   w.send(active.q,err=>{if(err)lost(w)});
  }catch{lost(worker)}
  return;
 }
}
export function classify(q){
 const id=hash(q.toLowerCase());
 if(cache.has(id)){stats.hits++;return cache.get(id)}
 if(pending.has(id)){stats.hits++;return pending.get(id)}
 if(!stats.verified||Date.now()<retry||pending.size>=24){stats.fallbacks++;return null}
 let resolve;
 const promise=new Promise(done=>{resolve=done});
 pending.set(id,promise);
 queue.push({q,id,resolve,deadline:Date.now()+(stats.completed?14000:24000)});
 pump();
 return promise;
}
