import {execFile} from 'node:child_process';
import {existsSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {callSign,sites,endings} from './lore.mjs';

let running=false, next=0;
const topics=['route','love','bridge','past'];
async function classify(question){
 if(running||Date.now()<next||!existsSync(new URL('./echo.gguf',import.meta.url)))return null;
 running=true;
 try{
  return await new Promise(resolve=>{
   const child=execFile(process.execPath,[fileURLToPath(new URL('./infer.mjs',import.meta.url))],
    {windowsHide:true,timeout:8000,maxBuffer:4096},(err,out)=>{
     if(err)console.warn('ECHO using offline dialogue:',err.message.slice(0,120));
     resolve(!err&&topics.includes(out.trim())?out.trim():null);
    });
   child.stdin.on('error',()=>{});
   child.stdin.end(question);
  });
 }finally{running=false;next=Date.now()+1500}
}

import {witnesses,signals} from './lore.mjs';
export async function answer(room,p,{id,question,topic}){
 if(!Number.isInteger(id)||id< -1||id>11)return null;
 if(id>=0&&Math.hypot(p.x-sites[id][1],p.z-sites[id][2],p.lift||0)>6)return null;
 let ai=null;
 if(question!==undefined){
  if(typeof question!=='string'||!question.trim()||question.length>120)return null;
  ai=await classify(question.replace(/\s+/g,' '));
  topic=/bridge|secret|hidden|third|orchard/i.test(question)?'bridge':
   /where|route|next|clue|direction/i.test(question)?'route':
   /love|inez|\bsol\b/i.test(question)?'love':
   /history|past|happened|sink/i.test(question)?'past':ai||'route';
 }
 if(!topics.includes(topic))return null;
 const [name,love,past]=witnesses[id]||['ECHO','Sol rows back every winter. Two oranges go down. One comes back peeled.','Inez trapped Luma in the last minute before the flood. Eleven memories will wake the Observatory.'];
 const {book,ending}=room;
 const choice=i=>book.find(b=>b.id===i)?.choice;
 const reply=(text,target=-1)=>({name,text,target,topic,mode:ai===topic?'Local AI':question?'Field guide':'Dialogue'});
 if(ending!==null)return reply(endings(book)[ending][2]);
 const memory=book.find(b=>b.id===id);
 const recall=memory?' '+callSign(memory.by,memory.seat)+' chose “'+sites[id][5+memory.choice]+'”.':'';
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
