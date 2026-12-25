// Test-only preload for a disposable host. Simulate a missing acknowledgement
// on the first ECHO conversation save, without changing the remote service.
let interrupted=false;
globalThis.WebSocket=class extends WebSocket{
 constructor(...args){
  super(...args);
  this.addEventListener('message',event=>{
   const {data}=JSON.parse(event.data);
   if(Array.isArray(data)&&data.some(row=>row[0]===process.env.LUMA_QA_ROOM&&row[1]?.players?.[0]?.[1]?.talks?.[-1]===1)){
    process.send?.('restored-echo');
   }
  });
 }
 send(text){
  const request=JSON.parse(text);
  const player=request.snapshot?.players?.[0]?.[1];
  if(!interrupted&&request.op==='save'&&player?.talks?.[-1]){
   interrupted=true;
   process.send?.('disconnect-test');
   this.close();
   return;
  }
  super.send(text);
 }
};
