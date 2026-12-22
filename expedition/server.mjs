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
const files=new Map([...models,'engine/models.mjs','node_modules/three/examples/jsm/loaders/GLTFLoader.js',
 'node_modules/three/examples/jsm/utils/BufferGeometryUtils.js','world/sites.json','avatars/crew.json',
 'story/chapters.json','story/endings.json','index.html','game.mjs','lore.mjs','node_modules/three/build/three.module.js','node_modules/three/build/three.core.js'].map(f=>['/'+f,readFileSync(new URL(f,import.meta.url))]));
const rooms=new Map();
setInterval(()=>{for(const [code,r] of rooms)if(Date.now()-r.last>900000)rooms.delete(code)},30000).unref();
http.createServer(async(req,res)=>{
 res.setHeader('Cache-Control','no-store');
 const reply=(status,data)=>{res.writeHead(status,{'Content-Type':'application/json'});res.end(JSON.stringify(data))};
 if(!lan.check(req.socket.remoteAddress)||req.headers.host!==ip+':'+port||(req.headers.origin&&req.headers.origin!=='http://'+req.headers.host))return reply(403,'Private network only');
 const path=req.url.split('?')[0];
 if(req.method==='GET'){
  const file=files.get(path==='/'?'/index.html':path);
  if(!file)return reply(404,'Unknown path');
  res.setHeader('Content-Type',path.endsWith('.glb')?'model/gltf-binary':path.endsWith('.json')?'application/json':path==='/'||path.endsWith('html')?'text/html; charset=utf-8':'text/javascript; charset=utf-8');return res.end(file)
 }
 if((path!=='/sync'&&path!=='/echo')||req.method!=='POST'||req.headers['content-type']!=='application/json')return reply(400,'Invalid request');
 try{
 let raw='';for await(const chunk of req){raw+=chunk;if(raw.length>1024)return reply(413,'Too large')}
 const {code,key,avatar,x,z,yaw,action,ask}=JSON.parse(raw);
 if(typeof code!=='string'||!/^[A-Z0-9]{3,10}$/.test(code)||![x,z,yaw].every(Number.isFinite)||Math.max(Math.abs(x),Math.abs(z))>86)return reply(400,'Check room or position');
 const now=Date.now();
 if(!rooms.has(code)&&rooms.size>=64)return reply(429,'Room limit');
 const r=rooms.get(code)||{players:new Map(),book:[],ending:null};
 for(const [k,p] of r.players)if(now-p.last>30000)r.players.delete(k);
 let token=key,p=r.players.get(key);
 if(path==='/echo'){
  if(!p||!ask)return reply(400,'Join a dive first');
  const result=await answer(r,p,ask);
  return result?reply(200,result):reply(400,'Move closer to talk.');
 }
 if(!p){
 if(key)return reply(410,'Session expired. Reload to rejoin.');
 if(!Number.isInteger(avatar)||avatar<0||avatar>3)return reply(400,'Pick a diver');
 if([...r.players.values()].some(v=>v.avatar===avatar))return reply(409,'Taken in this room. Choose another diver.');
 token=randomUUID();p={avatar,x:(avatar-1.5)*3,z:21,yaw:Math.PI,last:now};r.players.set(token,p)
 }

 const d=Math.hypot(x-p.x,z-p.z);
 if(key && d<2+(now-p.last)*.019)Object.assign(p,{x,z,yaw});
 r.last=p.last=now;rooms.set(code,r);
 if(action&&r.ending===null){
 const {id,choice}=action,site=sites[id];
 if(Number.isInteger(id)&&Number.isInteger(choice)&&choice>=0&&site&&Math.hypot(p.x-site[1],p.z-site[2])<=6){
 if(id===6&&r.book.length>=3){
  const snapshot=r.book.slice();
  let count;
  try{count=await options(snapshot)}
  catch(error){
   console.warn(error.message);
   return reply(503,'Check the Serverpod host and retry at the Observatory. Your progress is saved in this room.');
  }
  if(r.ending===null && r.book.length===snapshot.length && choice<count)r.ending=choice;
 }
 if(id<6&&choice<2&&!r.book.some(v=>v.id===id))r.book.push({id,choice,by:p.avatar});
 }}
 reply(200,{key:token,players:[...r.players.values()],book:r.book,ending:r.ending})
 }catch{reply(400,'Invalid request')}
}).listen(port,ip,function(){
 port=this.address().port;
 console.log('Luma http://'+ip+':'+port+'/');
 process.send?.(port);
});
setTimeout(()=>process.exit(),7200000).unref();
