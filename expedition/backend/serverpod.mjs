import {endings} from '../lore.mjs';

// Remote origins are derived from an explicit project ID, never from a client request.
export function endpoint(base,project){
 if(project){
  if(!/^[a-z][a-z0-9-]{1,61}[a-z0-9]$/.test(project))throw Error('Invalid Cloud project ID');
  if(base)throw Error('Choose one Serverpod environment');
  return new URL('https://'+project+'.serverpod.space');
 }
 const url=new URL(base);
 if(url.protocol!=='http:'||!['localhost','127.0.0.1','[::1]'].includes(url.hostname)||url.username||url.password)
  throw Error('Expected a loopback Serverpod URL');
 return url;
}
export function encode(book){
 const state=Array(11).fill('-');
 for(const b of book){
  if(Number.isInteger(b?.id)&&b.id>=0&&b.id<11&&(b.choice===0||b.choice===1))
   state[b.id]=String(b.choice);
 }
 return state.join('');
}
export async function options(book,base=process.env.EXPEDITION_SERVERPOD){
 const state=encode(book);
 const complete=state.length===11&&!state.includes('-');
 const local=complete?endings(book).length:0;
 const project=process.env.LUMA_CLOUD_PROJECT;
 if(!base&&!project)return local;

 const url=new URL('/expedition/v1/endings',endpoint(base,project));
 url.searchParams.set('state',state);
 const res=await fetch(url,{signal:AbortSignal.timeout(2500),redirect:'error'});
 if(!res.ok)throw Error('Serverpod HTTP '+res.status);
 const data=await res.json();
 if(data.version!==1||data.state!==state||data.options!==local)throw Error('Serverpod story rules disagree');
 return data.options;
}
