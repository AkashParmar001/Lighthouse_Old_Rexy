import {setTimeout as wait} from 'node:timers/promises';
import {live,loadRooms} from '../backend/live.mjs';
if(!live)throw Error('Local session key missing');
for(let i=0;i<30;i++){
 try{
  await loadRooms();
  process.exit(0);
 }catch(err){
  if(i===29)throw err;
  if(i===0)console.log('Waiting for the local database and WebSocket…');
  await wait(1000);
 }
}
