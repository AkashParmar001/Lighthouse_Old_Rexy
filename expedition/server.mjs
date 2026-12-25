import {brief,investigate,newCase,panel} from './backend/nereus.mjs';
import {activity,remember} from './ai/coach.mjs';
import {health} from './ai/local.mjs';
const budgets=new WeakMap();
function permit(p,now){
 const b=budgets.get(p)??{start:now,n:0};
 if(now-b.start>=10000){b.start=now;b.n=0}
 budgets.set(p,b);
 return ++b.n<=12;
}
import {footprint} from './engine/footprint.mjs';
import {simulate,perform,separate,initialVault,breathe} from './engine/vault.mjs';
import {places} from './lore.mjs';
import {setFootprints,sweep,interact,maxLift,devices} from './engine/physics.mjs';
import {digest,frame,loadRooms,live,syncPending} from './backend/live.mjs';
import {event,discover,direct,guide,useSkill,tune} from './ai/director.mjs';
import {callSign} from './lore.mjs';
import {vacancies,seatFor} from './backend/roles.mjs';
import {assets} from './tools/assets.mjs';
import {options} from './backend/serverpod.mjs';
import {answer} from './echo.mjs';
import http from 'node:http';
import {networkInterfaces} from 'node:os';
import {BlockList,isIPv4} from 'node:net';
import {randomUUID} from 'node:crypto';
import {readFileSync} from 'node:fs';
import {sites} from './lore.mjs';
const ip=process.argv[2]||'127.0.0.1';let port=Number(process.argv[3]||8810);
const iface=Object.values(networkInterfaces()).flat().find(v=>v.address===ip);
if(!iface||!isIPv4(ip)||!/^(127\.|10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)/.test(ip))throw Error('Choose a local private IPv4 address');
const lan=new BlockList();lan.addSubnet(ip,+iface.cidr.split('/')[1]);
const models=await assets();
const files=new Map([...models,'engine/effects.mjs','engine/surfaces.mjs','engine/reef-kit.glb','echo-guide.mp3','engine/vault.mjs','engine/deep.mjs','engine/physics.mjs','engine/reef.mjs','engine/ocean.mjs','engine/atlas.mjs','engine/districts.mjs','engine/models.mjs','node_modules/three/examples/jsm/loaders/GLTFLoader.js',
 'node_modules/three/examples/jsm/utils/BufferGeometryUtils.js','world/sites.json','avatars/crew.json',
 'story/chapters.json','story/endings.json','index.html','specialties.mjs','game.mjs','engine/performance.mjs','engine/cinematic.mjs','engine/harbour.mjs','lore.mjs','node_modules/three/build/three.module.js','node_modules/three/build/three.core.js'].map(f=>['/'+f,readFileSync(new URL(f,import.meta.url))]));
// Restrict optional music to the named local Sound export.
try{
 const wav=readFileSync(new URL('./music-50s-9333185f61b3.wav',import.meta.url));
 if(wav.length===9600044&&wav.toString('ascii',0,4)==='RIFF'&&wav.toString('ascii',8,12)==='WAVE'){
  files.set('/score.wav',wav);
  files.set('/index.html',Buffer.from(files.get('/index.html').toString().replace('<title>','<meta name=luma-score content=local><title>')));
 }
}catch(e){if(e.code!=='ENOENT')throw e}
const shapes=[];
for(const place of places)if(place.model)shapes.push(...await footprint(files.get('/world/'+place.model),place.x,place.z));
setFootprints(shapes);
files.set('/collision.json',Buffer.from(JSON.stringify(shapes)));
const rooms=await loadRooms();
const listeners=new Map(),feeds=new Map();
function expire(r,now){
 for(const [k,p] of r.players){
  if(now-p.last<=30000)continue;
  if(r.vault?.core.owner===p.seat)r.vault.core.owner=null;
  r.players.delete(k);
  r.away??=[];
  r.away=[...r.away.filter(([old])=>old!==k),[k,p]].slice(-12);
 }
}
function publish(code,state){
 for(const response of listeners.get(code)||[]){
  if(response.writableLength>131072)continue;
  response.write('data: '+JSON.stringify(state)+'\n\n');
 }
}
setInterval(()=>{for(const [code,r] of rooms)if(Date.now()-r.last>(r.waiting?120000:(live||process.env.LUMA_SAVE_DIR)?86400000:900000))rooms.delete(code)},30000).unref();
http.createServer(async(req,res)=>{
 res.setHeader('Cache-Control','no-store');
 const reply=(status,data)=>{res.writeHead(status,{'Content-Type':'application/json'});res.end(JSON.stringify(data))};
 if(!lan.check(req.socket.remoteAddress)||req.headers.host!==ip+':'+port||(req.headers.origin&&req.headers.origin!=='http://'+req.headers.host))return reply(403,'Private network only');
 const path=req.url.split('?')[0];
 if(req.method==='GET'&&path==='/echo-health'&&req.socket.remoteAddress===ip)return reply(200,health());
 if(req.method==='GET'&&path==='/producer')return reply(200,req.socket.remoteAddress===ip);
 if(req.method==='GET'&&path==='/watch'){
  const room=new URL(req.url,'http://localhost').searchParams.get('code');
  if(!room||!/^[A-Z0-9]{3,10}$/.test(room))return reply(400,'Invalid room');
  const clients=listeners.get(room)||new Set();
  if(clients.size>=20||(!clients.size&&listeners.size>=64))return reply(429,'Broadcast full');
  listeners.set(room,clients);clients.add(res);
  res.writeHead(200,{'Content-Type':'text/event-stream','Cache-Control':'no-store'});
  res.write('retry: 1500\n\n');
  const beat=setInterval(()=>res.write(': ping\n\n'),10000);
  res.on('close',()=>{clearInterval(beat);clients.delete(res);if(!clients.size)listeners.delete(room)});
  return;
 }
 if(req.method==='GET'&&path==='/roles'){
  const query=new URL(req.url,'http://localhost').searchParams;
  const code=query.get('code'),size=Number(query.get('size'));
  if(!code||!/^[A-Z0-9]{3,10}$/.test(code)||!Number.isInteger(size)||size<1||size>12)return reply(400,'Invalid lobby');
  const room=rooms.get(code);
  const active=room?[...room.players.values()].filter(p=>Date.now()-p.last<=30000):[];
  const capacity=active.length||room?.nereus?room.size:size;
  return reply(200,{investigation:!!room?.nereus,capacity,used:active.length,taken:active.map(p=>p.seat),free:vacancies(capacity,active)});
 }
 if(req.method==='GET'){
  const file=files.get(path==='/'?'/index.html':path);
  if(!file)return reply(404,'Unknown path');
  res.setHeader('Content-Type',path==='/echo-guide.mp3'?'audio/mpeg':path==='/score.wav'?'audio/wav':path.endsWith('.glb')?'model/gltf-binary':path.endsWith('.json')?'application/json':path==='/'||path.endsWith('html')?'text/html; charset=utf-8':'text/javascript; charset=utf-8');return res.end(file)
 }
 if((path!=='/sync'&&path!=='/echo'&&path!=='/camera')||req.method!=='POST'||req.headers['content-type']!=='application/json')return reply(400,'Invalid request');
 try{
 let raw='';for await(const chunk of req){raw+=chunk;if(raw.length>1024)return reply(413,'Too large')}
 let {code,lobby,key,avatar,specialty,investigation,size=12,x,z,yaw,action,ask,wide,tilt,resume,lift=0}=JSON.parse(raw);
 if(typeof code!=='string'||!/^[A-Z0-9]{3,10}$/.test(code)||lift<0||lift>maxLift||![x,z,yaw,lift].every(Number.isFinite)||Math.max(Math.abs(x),Math.abs(z))>86)return reply(400,'Check room or position');
 const now=Date.now();
 if(path==='/sync'&&!key){
  if(lobby==='create'){
   do{code=randomUUID().slice(0,7).toUpperCase()}while(rooms.has(code));
  }else if(lobby==='join'&&!rooms.has(code))return reply(404,'Lobby not found. Check the code with your host.');
 }
 if(path==='/camera'){
  if(req.socket.remoteAddress!==ip)return reply(403,'Only the host can direct');
  if(!rooms.has(code)||!Number.isFinite(tilt))return reply(400,'No live room');
  feeds.set(code,{x,z,yaw,lift,wide:wide===true,tilt,at:now});
  return reply(200,true);
 }
 if(!rooms.has(code)&&rooms.size>=64)return reply(429,'Room limit');
 const r=rooms.get(code)||{players:new Map(),book:[],ending:null};
 expire(r,now);
 if(key&&typeof key!=='string')return reply(400,'Invalid session');
 let token=key,p=key&&r.players.get(digest(key));
 const joining=!p;
 let message='';
 if(!p&&key&&path==='/sync'){
  const away=r.away?.find(([hash])=>hash===digest(key));
  if(away&&now-away[1].last<86400000){
   const old=away[1],active=[...r.players.values()];
   if(active.length<r.size&&!active.some(a=>a.seat===old.seat)){
    const seat=old.seat;
    p={...old,seat,last:now};
    r.players.set(digest(key),p);
    r.away=r.away.filter(a=>a!==away);
   }
  }
 }
 if(path==='/echo'&&r.waiting)return reply(409,'Wait for departure.');
 if(path==='/echo'){
  if(!p||!ask||typeof ask!=='object'||Array.isArray(ask))return reply(400,'Join a dive first');
  if(!permit(p,now))return reply(429,'ECHO needs a moment. Retry in ten seconds.');
  activity(r,p,now,true);
  const result=await answer(r,p,ask);
  if(r.players.get(digest(key))!==p)return reply(410,'Rejoin the expedition.');
  if(result&&(!Number.isInteger(result.target)||result.target< -1||result.target>=sites.length||typeof result.text!=='string'||result.text.length>1600))return reply(503,'Please retry.');
  if(result){
   p.talks??={};
   const repeats=p.talks[ask.id]||0;
   p.talks[ask.id]=repeats+1;
   p.lastTopic??={};
   const previous=p.lastTopic[ask.id];
   if(repeats&&ask.id>=0){
    const subject={love:'Sol and Inez',route:'your journey',past:'the flood',bridge:'the orchard'}[previous];
    result.text='Welcome back, '+callSign(p.avatar,p.seat)+'. '+(subject?'We spoke about '+subject+'. ':'')+result.text;
   }
   p.lastTopic[ask.id]=result.topic;
   if(ask.id>=0&&r.relay?.decoded)result.text+=' The cipher reads: play the first three memories in order.';
   if(ask.id>=0&&!repeats)event(r,callSign(p.avatar,p.seat)+' spoke with '+result.name);
   remember(r,p,ask.id,result,Date.now());
   r.dirty=true;
   if(live){
    try{await frame(code,r,p,true)}
    catch{return reply(503,'Local checkpoint unavailable. Retry shortly.')}
   }
  }
  return result?reply(200,result):reply(400,'Move closer to talk.');
 }
 if(!p){
 if(key)return reply(410,'Session expired. Reload to rejoin.');
 if(!Number.isInteger(avatar)||avatar<0||avatar>3)return reply(400,'Pick a diver');
 if(!Number.isInteger(size)||size<1||size>12)return reply(400,'Choose 1–12 players.');
 if(!r.players.size&&!r.nereus)r.size=size;
 const active=[...r.players.values()];
 if(active.length>=r.size)return reply(409,'Room full. Try a different room.');
 // Older clients request a diver only. Preserve their balanced assignment.
 if(specialty!==undefined&&(!Number.isInteger(specialty)||specialty<0||specialty>=12||specialty%4!==avatar))return reply(400,'Invalid specialty.');
 const seat=specialty??seatFor(active,avatar);
 if(active.some(a=>a.seat===seat)||seat>=12||(specialty===undefined&&!vacancies(r.size,active)[avatar]))return reply(409,'Role full. Pick an available role.');

 if(!r.waiting&&!active.length&&!r.away?.length&&!r.book.length&&investigation===true)r.nereus??=newCase();
 token=randomUUID();p={avatar,seat,lift:0,bag:[],talks:{},x:(avatar-1.5)*3,z:21+Math.floor(seat/4)*3,yaw:Math.PI,last:now};r.players.set(digest(token),p)
 }

 if(!key&&joining&&lobby==='create'){
  r.waiting=true;r.captain=digest(token);
  if(r.nereus)r.nereus.linked=true;
 }
 if(r.waiting){
  r.last=p.last=now;rooms.set(code,r);
  if(!r.players.has(r.captain))r.captain=r.players.keys().next().value;
  if(action?.leaveLobby){
   r.players.delete(digest(token));
   if(!r.players.size)rooms.delete(code);
   return reply(200,{left:true});
  }
  const host=digest(token)===r.captain;
  if(action?.depart&&host){
   if(r.nereus&&r.size>1&&r.players.size<2)return reply(409,'Two divers are needed for shared torch scans. Invite another player.');
   r.waiting=false;delete r.captain;
   if(r.nereus)r.nereus.started=now;
   action=undefined;r.dirty=true;
  }else{
   return reply(200,{waiting:true,host,code,key:token,size:r.size,investigation:!!r.nereus,crew:[...r.players.values()].map(d=>d.seat)});
  }
 }
 const vault=r.vault??=initialVault();
 const crewNow=[...r.players.values()];
 const before=[p.x,p.z];
 const dt=Math.min(1,Math.max(0,(now-p.last)/1000));
 const d=Math.hypot(x-p.x,z-p.z);
 if(key&&!resume&&!joining&&d<2+(now-p.last)*.019&&Math.abs(lift-(p.lift||0))<.6+(now-p.last)*.006){
  const height=p.emergency?Math.min(5,(p.lift||0)+dt*4):lift;
  Object.assign(p,sweep(p,x,z,height,null,vault),{yaw});
 }
 separate(p,crewNow,vault);
 breathe(p,dt,Math.hypot(p.x-before[0],p.z-before[1]));
 simulate(vault,crewNow,now);
 let notice='';
 if(action?.gear&&r.ending===null){
  notice=perform(vault,p,crewNow,action.gear,now);
  if(['Secret passage open','Crate shattered','Core secured'].includes(notice))event(r,callSign(p.avatar,p.seat)+' • '+notice,now);
 }
 r.last=p.last=now;rooms.set(code,r);
 if(joining)event(r,callSign(p.avatar,p.seat)+' joined',now);
 activity(r,p,now,!!action||joining||Math.hypot(p.x-before[0],p.z-before[1])>.04);
 direct(r,now);
 if(action?.device!==undefined){
  const before=r.devices?.length||0;
  message=interact(r,p,action.device);
  if((r.devices?.length||0)>before)event(r,callSign(p.avatar,p.seat)+' • '+devices[action.device].name,now);
 }
 if(r.nereus){
  const result=investigate(r,p,action,now);
  if(result)notice=result;
 }
 if(action?.skill)message=useSkill(r,p,now);
 if(Number.isInteger(action?.note))message=tune(r,p,action.note,now);
 if(action&&r.ending===null){
 const {id,choice}=action,site=sites[id];
 if(Number.isInteger(id)&&Number.isInteger(choice)&&choice>=0&&site&&Math.hypot(p.x-site[1],p.z-site[2],p.lift||0)<=6){
 const complete=r.book.length===11&&Array.from({length:11},(_,i)=>i).every(n=>r.book.some(v=>v.id===n&&(v.choice===0||v.choice===1)));
 if(id===11&&complete&&!r.nereus){
  const snapshot=r.book.slice();
  let count;
  try{count=await options(snapshot)}
  catch(error){
   console.warn(error.message);
   return reply(503,'Check the Serverpod host and retry at the Observatory. Your progress is saved in this room.');
  }
  if(r.ending===null && r.book.length===snapshot.length && choice<count){
    r.ending=choice;event(r,'The crew chose ending '+(choice+1),now);
   }
 }
 if(!r.nereus&&id>=0&&id<11&&(choice===0||choice===1)&&!r.book.some(v=>v.id===id)){
   r.book.push({id,choice,by:p.avatar,seat:p.seat});
   discover(r,p,id,choice,now);direct(r,now);
  }
 }}
 let players;
 const save=joining||!!action||!!r.dirty;
 r.dirty=false;
 try{players=await frame(code,r,p,save)}
 catch(error){
  console.error(error.message);
  r.dirty=true;
  if(joining&&!key)r.players.delete(digest(token));
  return reply(503,'Local Serverpod interrupted. Reconnect the host.');
 }
 const publicPlayers=players.map(({recall,talks,lastTopic,hints,activeAt,...rest})=>rest);
 const state={cloudPending:syncPending(r),investigation:brief(r),players:publicPlayers,vault,devices:r.devices||[],book:r.book,ending:r.ending,relay:r.relay,log:r.log,notes:r.notes||0,song:!!r.song,live,level:r.level};
 if(now-(r.cast||0)>100||save){r.cast=now;
  const view=feeds.get(code);
  publish(code,{...state,view:view&&now-view.at<2500?view:null})}
 reply(200,{...state,repair:panel(r,p),notice,key:token,seat:p.seat,mission:guide(r,p,now),message})
 }catch{reply(400,'Invalid request')}
}).listen(port,ip,function(){
 port=this.address().port;
 console.log('Luma http://'+ip+':'+port+'/');
 process.send?.(port);
});
