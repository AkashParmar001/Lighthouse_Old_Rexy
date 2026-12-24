import {charts,region} from './engine/atlas.mjs';
import {brief} from './backend/nereus.mjs';
import {coach,intent,validTopic} from './ai/coach.mjs';
import {callSign,sites,endings} from './lore.mjs';
import {classify} from './ai/local.mjs';

import {witnesses,signals} from './lore.mjs';
export async function answer(room,p,{id,question,topic}){
 if(!Number.isInteger(id)||id< -1||id>11)return null;
 if(id>=0&&Math.hypot(p.x-sites[id][1],p.z-sites[id][2],p.lift||0)>6)return null;
 let ai=null,follow=false;
 if(question!==undefined){
  if(typeof question!=='string'||!question.trim()||question.length>120)return null;
  const q=question.trim().toLowerCase().replace(/\s+/g,' ');
  follow=/^(why|again|tell me more|what else|and then)\b/.test(q);
  topic=room.nereus&&id===-1&&/boat|voyage|ferry|beacon|equipment|riddle|pier/.test(q)?'puzzle':intent(q,p.lastTopic?.[id]);
  if(!topic){ai=await classify(q);topic=ai||'route'}
 }
 if(typeof topic!=='string'||!validTopic(topic))return null;
 const [name,love,past]=witnesses[id]||['ECHO','Sol rows back every winter. Two oranges go down. One comes back peeled.','Inez trapped Luma in the last minute before the flood. Eleven memories will wake the Observatory.'];
 const {book,ending}=room;
 const choice=i=>book.find(b=>b.id===i)?.choice;
 const reply=(text,target=-1)=>({name,text,target,topic,mode:ai===topic?'Local AI':question?'Field guide':'Dialogue'});
 if(ending!==null&&!room.nereus)return reply(endings(book)[ending][2]);
 if(room.nereus&&id===-1&&['hint','route','progress','puzzle','bridge'].includes(topic)){
  const c=brief(room);
  if(c.ending)return reply(c.epilogue?'Case closed. Review the case file.':'Open Final transmission in Atlas. Repair '+c.needed+' distinct role contacts before choosing the fate of the archive.');
  const v=c.voyage;
  if(v.count<12&&(topic==='puzzle'||c.found.length===15||(c.linked&&topic==='route'&&v.count<4))){
   const prefix=v.name+' · '+v.count+'/12 stops, '+c.found.length+'/15 records. ';
   if(v.air<=20&&v.depth)return reply(prefix+'Recall the bell to Moon Pier to restore the reserve.');
   if(!v.depth&&p.lift<4.65)return reply(prefix+'Hold Space to reach the boat. Press V on deck to open the chart. Start with the notebook at Moon Pier.');
   if(v.depth&&!v.kit.includes('Register')&&(v.gear.length||v.choices)&&Math.hypot(p.x-v.anchor[0],p.z-v.anchor[1],p.lift)>5)return reply(prefix+'Swim to the gold beacon. Hold C to descend within five metres, then press V.');
   if(v.choices)return reply(prefix+'Compare the options with this reading. '+v.detail);
   if(v.gear.length)return reply(prefix+'Press V. Inspect with '+v.gear.join(' or ')+'. Each solved stop adds a tool to the shared kit.');
   return reply(prefix+v.detail+' '+v.direction);
  }
  const next=c.markers.map((m,i)=>({...m,i,d:Math.hypot(m.x-p.x,m.z-p.z)})).filter(m=>!m.locked&&!c.found.includes(m.i)).sort((a,b)=>a.d-b.d)[0];
  return {...reply(charts[region(next.i)].name+' • '+charts[region(next.i)].log+' '+c.found.length+'/15 verified. '+next.area+' is '+Math.round(next.d)+' m away. '+(next.prompt?'Read the record and choose a conclusion.':'Hold '+c.needed+' lit torch'+(c.needed===1?'':'es')+' within 5 m for three seconds.')),evidenceTarget:next.i};
 }
 const guidance=coach(room,p,id,topic,reply);
 if(guidance)return guidance;
 const memory=book.find(b=>b.id===id);
 const recall=memory?' '+callSign(memory.by,memory.seat)+' chose “'+sites[id][5+memory.choice]+'”.':'';
 if(follow&&(topic==='love'||topic==='past')){
  const next=Array.from({length:11},(_,i)=>i).every(i=>choice(i)===0||choice(i)===1)?11:Array.from({length:11},(_,i)=>i).find(i=>choice(i)===undefined);
  return reply((topic==='love'?past:love)+recall+' Follow '+signals[next]+' at '+sites[next][0]+'.',next);
 }
 if(topic==='love'||topic==='past')return reply((topic==='love'?love:past)+recall);
 const task=room.relay?.tasks.find(t=>t.seat===p.seat);
 if(topic==='route'&&task&&!room.relay.solved){
  const partner=room.relay.tasks.find(t=>t!==task);
  const link=partner?' Your partner is assigned to '+sites[partner.id][0]+'.':' You can activate this signal alone.';
  return reply((task.ready?'Signal armed.':'Swim to '+sites[task.id][0]+' and use your ability under Mission.')+link,task.id);
 }
 const distance=i=>Math.hypot(p.x-sites[i][1],p.z-sites[i][2]);
 const storyIds=Array.from({length:11},(_,i)=>i);
 const allRecovered=storyIds.every(i=>choice(i)===0||choice(i)===1);
 let candidates=storyIds.filter(i=>choice(i)===undefined);
 let prefix=book.length+' of 11 memories recovered. ';
 if(topic==='bridge'){
  if(choice(1)===1||choice(4)===1||(choice(0)===1&&choice(5)===1))
   return reply('The orchard cannot take root in this timeline. Two futures remain. '+(allRecovered?'Return to the Observatory.':'Find all 11 memories in total.'),allRecovered?11:-1);
  candidates=[1,4,...(choice(0)===0||choice(5)===0?[]:[0,5])].filter(i=>choice(i)===undefined);
  if(candidates.length)prefix='A living bridge needs a planted seed, bound gears and either a ringing bell or a voice sent through time. ';
  else if(allRecovered)prefix='The orchard is ready. Choose Grow a bridge. ';
  else{
   prefix='The orchard is ready. Recover the remaining memories to reach the Observatory. ';
   candidates=storyIds.filter(i=>choice(i)===undefined);
  }
 }else if(allRecovered)candidates=[11];
 const target=candidates.sort((a,b)=>distance(a)-distance(b))[0]??11;
 const [place,u,v]=sites[target];
 const direction=['north','northeast','east','southeast','south','southwest','west','northwest'][(8+Math.round(Math.atan2(u-p.x,p.z-v)*4/Math.PI))%8];
 return reply(prefix+'I sense '+signals[target]+'. '+(distance(target)<5.8?'Explore '+place+' here.':place+' lies '+Math.round(distance(target))+' metres '+direction+'.'),target);
}
