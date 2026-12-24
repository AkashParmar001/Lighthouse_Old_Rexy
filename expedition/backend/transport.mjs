import {setTimeout as delay} from 'node:timers/promises';

// Each connection owns its pending replies. Late closes cannot tear down
// a replacement socket. Only restore and complete checkpoints are replayable.
export function transport(url,secret,{cloud=false,open=()=>new WebSocket(url),
 handshake=cloud?18000:6000,timeout=cloud?10000:4000,heartbeat=6000,backoff=300}={}){
 let current,sequence=0;
 function connect(){
  if(current)return current.ready;
  const ws=open(),pending=new Map();
  const link=current={ws,pending,closed:false};
  let accept,refuse;
  link.ready=new Promise((resolve,reject)=>{accept=resolve;refuse=reject});
  const timer=setTimeout(()=>fail('Serverpod handshake timed out'),handshake);
  function fail(reason){
   if(link.closed)return;
   link.closed=true;clearTimeout(timer);clearTimeout(link.probe);
   if(current===link)current=null;
   const error=Error(reason);
   refuse(error);
   for(const fn of pending.values())fn(error);
   try{ws.close()}catch{}
  }
  link.fail=fail;
  ws.onopen=()=>{try{ws.send(JSON.stringify({secret}))}catch{fail('Handshake interrupted')}};
  ws.onmessage=({data})=>{
   if(link.closed)return;
   try{
    const msg=JSON.parse(data);
    if(msg.ready){clearTimeout(timer);link.ping=msg.ping===true;accept(link);return}
    pending.get(msg.id)?.(null,msg.data);
   }catch{fail('Invalid Serverpod response')}
  };
  ws.onerror=()=>fail('Serverpod connection error');
  ws.onclose=()=>fail('Serverpod stream closed');
  return link.ready;
 }
 function send(link,message){
  if(link.closed)throw Error('Disconnected');
  const id=++sequence;
  return new Promise((resolve,reject)=>{
   const timer=setTimeout(()=>link.fail('Serverpod reply timed out'),timeout);
   link.pending.set(id,(err,data)=>{
    clearTimeout(timer);link.pending.delete(id);
    if(err)reject(err);else resolve(data);
   });
   try{link.ws.send(JSON.stringify({...message,id}))}catch{link.fail('Send interrupted')}
  });
 }
 async function exchange(message){
  const attempts=cloud&&['restore','save'].includes(message.op)?3:1;
  for(let i=0;i<attempts;i++){
   try{
    const link=await connect();
    clearTimeout(link.probe);
    const result=await send(link,message);
    if(cloud&&link.ping&&!link.closed){
     // A single check between active ten-second saves. No idle wakeups.
     clearTimeout(link.probe);
     link.probe=setTimeout(async()=>{
      if(link.closed||link.pending.size)return;
      try{await send(link,{op:'ping'})}catch{}
     },heartbeat);
     link.probe.unref();
    }
    return result;
   }catch(error){
    if(i===attempts-1)throw error;
    await delay(backoff*2**i);
   }
  }
 }
 return {connect,exchange};
}
