import {endings} from '../lore.mjs';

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
 if(!base)return local;
 const url=new URL('/expedition/v1/endings',base);
 url.searchParams.set('state',state);
 const res=await fetch(url,{signal:AbortSignal.timeout(2500),redirect:'error'});
 if(!res.ok)throw Error('Serverpod HTTP '+res.status);
 const data=await res.json();
 if(data.version!==1||data.state!==state||data.options!==local)throw Error('Serverpod story rules disagree');
 return data.options;
}
