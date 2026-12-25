import {sites} from '../lore.mjs';
import {roles} from '../specialties.mjs';

const distance=(p,i)=>Math.hypot(p.x-sites[i][1],p.z-sites[i][2],p.lift||0);
const name=p=>roles[p.seat][0];
const nearest=(p,list)=>list.slice().sort((a,b)=>distance(p,a)-distance(p,b))[0];
export const idle=(p,now)=>now-(p.activeAt??p.last??now)>45000;
const voices=['Listen between the chimes.','Even here, a seed remembers.','I row by the tide.','Stone keeps a faithful record.','Count the missing seconds.','I kept the cylinder safe.','This is the crossing I remember.'];
const labels={past:'the flood',love:'Sol and Inez',bridge:'the orchard',route:'the route',team:'your team',skill:'your ability',air:'air supplies',bag:'your inventory',hint:'your next clue',memory:'your log',progress:'crew progress',vault:'the vault',puzzle:'the signal puzzle'};
export const validTopic=t=>Object.hasOwn(labels,t);
export function intent(q,previous){
 for(const [t,re] of [
  ['memory',/remember|last time|previous|recap/],['puzzle',/puzzle|challenge|triangulat/],
  ['air',/\bair\b|oxygen|breath|heal|medic/],['bag',/bag|inventory|carry|items?/],
  ['skill',/role|ability|skill|power|my job/],['team',/crew|partner|team|idle|help whom|pair/],
  ['progress',/progress|score|how many|performance/],['vault',/vault|crate|core|lock door/],
  ['bridge',/bridge|secret|hidden|third|orchard/],['hint',/stuck|hint|confused|help/],
  ['love',/love|inez|\bsol\b/],['past',/history|past|happened|sink|flood/],
  ['route',/where|route|next|clue|direction|swim/]
 ])if(re.test(q))return t;
 if(/tell me more|again|why|what else|and then/.test(q))return previous||'hint';
}
export function activity(r,p,now,moved){
 p.activeAt??=now;
 if(moved)p.activeAt=now;
 const all=[...r.players.values()];
 const crew=all.filter(a=>!idle(a,now)).sort((a,b)=>a.seat-b.seat);
 const a=r.ai??={};
 a.team={active:crew.length,idle:all.length-crew.length,memories:r.book.length,misses:r.relay?.misses||0,level:r.level||0};
 if(r.ending!==null||!crew.length||a.puzzle?.done)return;
 // A side puzzle scales to one, two or three active divers. Freeze completed
 // assignments, and replace absent divers before accepting another signal.
 const count=Math.min(crew.length,r.level>=2?2:3,Math.max(1,11-r.book.length));
 const old=a.puzzle;
 if(old&&old.tasks.length===count&&old.tasks.every(t=>crew.some(d=>d.seat===t.seat))&&old.stage===r.book.length)return;
 const pool=Array.from({length:11},(_,i)=>i).filter(i=>!r.book.some(b=>b.id===i));
 const tasks=[];
 for(const d of crew.slice().sort((u,v)=>((u.seat+r.book.length)%12)-((v.seat+r.book.length)%12)).slice(0,count)){
  const id=nearest(d,pool)??11;
  if(pool.includes(id))pool.splice(pool.indexOf(id),1);
  tasks.push({seat:d.seat,id,ready:!!old?.tasks.some(t=>t.seat===d.seat&&t.id===id&&t.ready)});
 }
 a.puzzle={stage:r.book.length,tasks};
}
export function coach(r,p,id,topic,reply){
 const all=[...r.players.values()],a=r.ai||{},m=a.puzzle;
 const [role,ability,description]=roles[p.seat];
 const task=r.relay?.tasks.find(t=>t.seat===p.seat);
 const partner=r.relay?.tasks.find(t=>t!==task);
 const other=all.filter(d=>d!==p).sort((u,v)=>Number(idle(u,Date.now()))-Number(idle(v,Date.now()))||
  Number(u.avatar===p.avatar)-Number(v.avatar===p.avatar)||Math.hypot(p.x-u.x,p.z-u.z)-Math.hypot(p.x-v.x,p.z-v.z))[0];
 const weak=all.slice().sort((a,b)=>a.air-b.air)[0];
 const pair=other?'Pair with '+name(other)+' ('+roles[other.seat][1]+').':'You can signal alone.';
 const log=p.recall||[];
 const next=nearest(p,[0,1,2,3,4,5].filter(i=>!r.book.some(b=>b.id===i)))??11;
 const target=task&&!r.relay.solved?task.id:next;
 switch(topic){
 case 'skill':return reply(role+' • '+ability+'. '+description+' '+(r.relay?.solved?'Relay complete.':task?'Use Mission at '+sites[task.id][0]+'.':r.book.length?'Support at a recovered beacon.':'Recover a memory to start a relay.'),target);
 case 'team':return reply((partner&&!r.relay.solved&&task?'Coordinate with '+roles[partner.seat][0]+' using '+roles[partner.seat][1]+'. ':pair+' ')+' '+(weak?.air<35?name(weak)+' needs air. Send the Medic or share air nearby. ':'')+(partner&&!r.relay.solved?roles[partner.seat][0]+' at '+sites[partner.id][0]+'. ':'')+(a.team?.idle||0)+' idle.',target);
 case 'air':return reply('Air '+Math.round(p.air??100)+'%. '+(p.air<35?'Ascend now to refill. ':'')+'Rise above 4.65 m or ask a nearby diver to share. '+(weak?.air<35?(all.some(d=>d.seat===7)?'Have the Medic use Rescue diver. ':all.some(d=>d.seat===9)?'Have the Quartermaster share supplies. ':'Use Share air within three metres. '):'')+(weak?'Lowest supply: '+name(weak)+' at '+Math.round(weak.air??100)+'%.':''));
 case 'bag':return reply('Inventory: '+(p.bag.join(', ')||'empty')+'. '+(p.bag.includes('Pearl of dawn')?'Play the recovered melody at the Observatory.':'Explore a beacon to recover an item.'),target);
 case 'vault':return reply(r.vault?.open?'The passage is open.':r.vault?.core.owner===p.seat?'Light your torch and take the core to the lock.':'Find the blue core and throw it at the crate. Then carry it to the lock.');
 case 'memory':return reply((log.length?'Recently discussed: '+log.slice(-3).map(t=>labels[t.topic]).join(', ')+'. ':'No previous questions yet. ')+(r.book.length?'Last choice: '+sites[r.book.at(-1).id][5+r.book.at(-1).choice]+'.':'No memories recovered yet.'));
 case 'progress':return reply(r.book.length+'/11 memories, '+(a.team?.active||0)+' active divers, '+(a.team?.misses||0)+' missed windows. '+(r.relay?.solved?'Relay restored.':pair),target);
 case 'hint':{
  const tier=Math.min(3,(r.level||0)+(p.hints||0));
  return reply(['Follow the beacon on your map.','Track '+sites[target][0]+'.',sites[target][0]+' is '+Math.round(distance(p,target))+' m away.',(task&&!r.relay.solved?'Use '+ability:'Select Explore')+' within six metres of '+sites[target][0]+'. '+pair][tier],target);
 }
 case 'puzzle':{
  if(!m||m.done)return reply(m?.done?'Signal complete. The crew received a refill.':'Move to rejoin the crew.');
  const t=m.tasks.find(t=>t.seat===p.seat);
  if(t&&distance(p,t.id)<=6)t.ready=true;
  if(m.tasks.every(t=>t.ready)){
   m.done=true;for(const d of all)d.air=100;
   return reply('Signals aligned. All tanks refilled.');
  }
  return reply('Ask for Signals at your beacon. '+m.tasks.map(t=>roles[t.seat][0]+' • '+sites[t.id][0]+(t.ready?' ✓':'')).join(' / '),t?.id??-1);
 }
 }
}
export function remember(r,p,id,result,now){
 const a=r.ai??={};
 p.recall=[...(p.recall||[]),{topic:result.topic,id,target:result.target}].slice(-8);
 if(result.topic==='hint')p.hints=Math.min(3,(p.hints||0)+1);
 if(id>=0)result.text=voices[id]+' '+result.text;
 a.events=[...(a.events||[]),{seat:p.seat,topic:result.topic,mode:result.mode,at:now}].slice(-32);
}
