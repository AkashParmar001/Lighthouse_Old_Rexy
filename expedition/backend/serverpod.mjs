import {endings} from '../lore.mjs';

export function encode(book){
 const state=Array(6).fill('-');
 for(const b of book)state[b.id]=String(b.choice);
 return state.join('');
}
export async function options(book,base=process.env.EXPEDITION_SERVERPOD){
 const local=book.length>=3?endings(book).length:0;
 if(!base)return local;
 const state=encode(book);
 const url=new URL('/expedition/v1/endings',base);
 url.searchParams.set('state',state);
 const res=await fetch(url,{signal:AbortSignal.timeout(2500),redirect:'error'});
 if(!res.ok)throw Error('Serverpod HTTP '+res.status);
 const data=await res.json();
 if(data.version!==1||data.state!==state||data.options!==local)throw Error('Serverpod story rules disagree');
 return data.options;
}
