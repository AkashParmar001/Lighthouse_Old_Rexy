import {idle} from './coach.mjs';
import {roles} from '../specialties.mjs';
import {callSign,sites} from '../lore.mjs';

const relics=[['Chime','Felt'],['Living seed','Orange'],['Lantern','Silver ring'],['Stone hand','Sealed note'],['Gear pair','Gear tooth'],['Voiced wax','Cylinder'],['Bound rings','Black glass'],['Third ticket','Salt ledger'],['Thirteenth note','Silent score'],['Tidal chart','Broken gauge'],['Beacon log','Dark lens']];
export const abilities=roles.map(r=>r[1]);
const rewards=['Tide chart','Copper coupling','Decoded vow','Storm shield','Survey map','Rebreather','Music sheet','Rescue kit','Tracking compass','Supply pack','Amplifier','Light prism'];
const distance=(p,id)=>Math.hypot(p.x-sites[id][1],p.z-sites[id][2],p.lift||0);
export function event(r,text,now=Date.now()){
 r.log=[...(r.log||[]),{at:now,text}].slice(-16);
}
export function discover(r,p,id,choice,now){
 const item=relics[id][choice];
 p.bag.push(item);
 for(const member of r.players.values())member.hints=0;
 r.progress=now;
 event(r,callSign(p.avatar,p.seat)+' recovered '+item+' at '+sites[id][0],now);
}
export function direct(r,now){
 const crewNow=[...r.players.values()];
 if(!crewNow.length||r.ending!==null)return;
 r.progress??=now;
 const delay=Math.max(0,now-r.progress);
 const level=Math.max(Math.min(3,r.relay?.misses||0),delay>=120000?3:delay>=60000?2:delay>=30000?1:0);
 if(level!==(r.level||0)&&level)event(r,'ECHO increased guidance to level '+level,now);
 r.level=level;
 if(!r.book.length||r.relay?.solved)return;
 const last=r.book.at(-1);
 const active=crewNow.filter(p=>!idle(p,now));
 const players=(active.length?active:crewNow).sort((a,b)=>a.seat-b.seat);
 const needed=Math.min(2,players.length);
 const old=r.relay;
 if(old&&old.tasks.length===needed&&old.tasks.every(t=>players.some(p=>p.seat===t.seat))){
  if(old.until&&now>old.until){
   old.until=0;old.tasks.forEach(t=>t.ready=false);
   old.misses++;event(r,'Signal lost. ECHO extended the next window.',now);
  }
  return;
 }
 // The finder carries the first signal. Prefer a complementary skill for the second.
 const first=players.find(p=>p.seat===last.seat)||players[0];
 const other=players.find(p=>p.avatar!==first.avatar)||players.find(p=>p!==first);
 const remaining=sites.slice(0,11).map((_,i)=>i).filter(i=>i!==last.id);
 const candidates=remaining.filter(i=>!r.book.some(m=>m.id===i));
 const second=(candidates.length?candidates:remaining).sort((a,b)=>distance(other||first,a)-distance(other||first,b))[0];
 const tasks=[{seat:first.seat,id:last.id,ready:false}];
 if(other)tasks.push({seat:other.seat,id:second,ready:false});
 r.relay={tasks,misses:0,until:0,solved:false};
 event(r,'ECHO linked '+tasks.map(t=>sites[t.id][0]).join(' and ')+' using '+relics[last.id][last.choice],now);
}
export function useSkill(r,p,now){
 if(r.ending!==null)return 'This expedition has ended.';
 const m=r.relay,t=m?.tasks.find(t=>t.seat===p.seat);
 if(!m||m.solved)return 'No active relay.';
 if(t){
  if(distance(p,t.id)>(m.amplified?10:6))return (m.amplified?'Move within ten metres of ':'Move within six metres of ')+sites[t.id][0]+'.';
  if(t.ready)return 'Signal already armed.';
  t.ready=true;
  if(!m.until)m.until=now+Math.min(90,25+10*m.misses+10*r.level)*1000+(m.reserve||0);
  m.reserve=0;
 }else{
  if(!r.book.some(b=>distance(p,b.id)<=(m.amplified?10:6)))return 'Support your team from a recovered beacon.';
  m.support??=[];
  if(m.support.includes(p.seat))return 'Support already delivered.';
  m.support.push(p.seat);
 }
 const name=callSign(p.avatar,p.seat);
 if(!p.bag.includes(rewards[p.seat]))p.bag.push(rewards[p.seat]);
 switch(p.seat){
  case 0: m.chart=true;break;
  case 1:
  case 3:{
   const bonus=p.avatar===1?20000:45000;
   if(m.until)m.until+=bonus;
   else m.reserve=(m.reserve||0)+bonus;
   break;
  }
  case 2: m.decoded=true;break;
  case 4: m.survey=true;break;
  case 5: p.tank=true;break;
  case 6: m.melody=true;break;
  case 7:{
   const patient=[...r.players.values()].sort((a,b)=>(a.air??100)-(b.air??100))[0];
   patient.air=100;patient.emergency=false;break;
  }
  case 8: m.tracking=true;break;
  case 9: for(const a of r.players.values())a.air=Math.min(100,(a.air??100)+20);break;
  case 10: m.amplified=true;break;
  case 11: for(const a of r.players.values())a.torch=true;break;

 }
 event(r,name+' • '+abilities[p.seat],now);
 if(!t)return 'Support delivered. Your team can finish the relay.';
 if(m.tasks.every(a=>a.ready)){
  m.solved=true;m.until=0;
  for(const player of r.players.values())player.bag.push('Pearl of dawn');
  event(r,'Relay restored • The lost recording is available in the dive log.',now);
  return 'The relay sings. Open the dive log to play the lost recording.';
 }
 return 'Signal armed. Your partner must activate their relay before time runs out.';
}
export function guide(r,p,now){
 if(r.ending!==null)return {text:'Expedition complete',target:-1};
 const task=r.relay?.tasks.find(t=>t.seat===p.seat);
 const assigned=task&&!r.relay.solved;
 const nearby=sites.slice(0,11).map((_,i)=>i).filter(i=>!r.book.some(b=>b.id===i)).sort((a,b)=>distance(p,a)-distance(p,b));
 const target=assigned?task.id:nearby.length?nearby[0]:11;
 const label=sites[target][0];
 const timing=r.relay?.until?' • '+Math.max(0,Math.ceil((r.relay.until-now)/1000))+'s':'';
 let text=assigned?(task.ready?'Hold signal • Partner needed':abilities[p.seat]+' • '+label)+timing:
   target===11?'Observatory open':r.level?'Search '+label:'Find 11 memories';
 if(r.level>=2||r.relay?.chart)text+=' • '+Math.round(distance(p,target))+' m';
 if(r.level===3)text+=' • '+(assigned?'Use your role at the beacon':'Explore the beacon');
 if(r.relay?.survey&&nearby.length)text+=' • Nearest: '+sites[nearby[0]][0];
 if(r.relay?.melody)text+=' • Melody: '+r.book.slice(0,3).map(b=>sites[b.id][0]).join(' / ');
 if(r.relay?.tracking&&!r.relay.solved){
  const partner=[...r.players.values()].find(a=>a!==p&&r.relay.tasks.some(t=>t.seat===a.seat));
  if(partner)text+=' • '+callSign(partner.avatar,partner.seat)+' '+Math.round(Math.hypot(partner.x-p.x,partner.z-p.z))+' m';
 }
 return {target,text,assigned:!!assigned,ability:abilities[p.seat],role:roles[p.seat][0]};
}
export function tune(r,p,note,now){
 if(!r.relay?.solved||r.song||r.ending!==null||r.book.length<3||distance(p,11)>6)return 'Find three memories and restore the relay, then visit the Observatory.';
 const score=r.book.slice(0,3).map(b=>b.id);
 if(note!==score[r.notes||0]){r.notes=0;return 'The melody broke. Try the memories in discovery order.'}
 r.notes=(r.notes||0)+1;
 if(r.notes<3)return 'Note '+r.notes+' of 3 rings true.';
 r.song=true;
 for(const player of r.players.values())player.bag.push('Luma music box');
 event(r,'The crew restored the wedding melody.',now);
 return 'Sol and Inez hear their wedding song. A new epilogue awaits.';
}
