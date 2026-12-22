import {execFile} from 'node:child_process';
import {existsSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {crew,sites,endings} from './lore.mjs';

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

const witnesses=[
 ['Pell • Bell keeper','Sol asked for a hammer. I gave him mine. By morning only her initials remained.','Each toll buys a breath for the people below. Silence lets them sleep.'],
 ['Anya • Gardener','He taught her to peel an orange in a single curl. I find those curls here every winter.','A seed can outlive a minute. A picked fruit can only feed you once.'],
 ['Ren • Ferryman','I took her ring as fare. When I turned the boat around, she was already under the glass.','I rowed until my palms split. The lighthouse passed me thirteen times.'],
 ['Tavi • Sculptor','She made me measure his smile with a thread. I still have it.','We carved our dead from memory. Sol was the only living man in the court.'],
 ['Orr • Clockmaker','They built the gears as a pair. Each carried half a promise.','The sea stopped for sixty seconds. We have spent twelve years inside them.'],
 ['Nell • Archivist','On the first recording he sings. On the last he just says her name.','Wax remembers the air. Hold it close and you can hear the last boats leave.'],
 ['Sol • Boatman','I promised her a second date. Tomorrow, I said. I should have said tonight.','She held back the flood so our boats could escape. I came back for her.']
];
const signals=['a bell tolling without a rope','orange blossom under glass','a lantern on an empty boat','a statue with a secret in its hands','two gears fighting the tide','a voice pressed into wax','a pulse beneath the glass'];
export async function answer(room,p,{id,question,topic}){
 if(!Number.isInteger(id)||id< -1||id>6)return null;
 if(id>=0&&Math.hypot(p.x-sites[id][1],p.z-sites[id][2])>6)return null;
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
 const [name,love,past]=witnesses[id]||['ECHO','Sol rows back every winter. Two oranges go down. One comes back peeled.','Inez trapped Luma in the last minute before the flood. Three memories will wake the Observatory.'];
 const {book,ending}=room;
 const choice=i=>book.find(b=>b.id===i)?.choice;
 const reply=(text,target=-1)=>({name,text,target,mode:ai===topic?'Local AI':question?'Field guide':'Dialogue'});
 if(ending!==null)return reply(endings(book)[ending][2]);
 const memory=book.find(b=>b.id===id);
 const recall=memory?' '+crew[memory.by][0]+' chose “'+sites[id][5+memory.choice]+'”.':'';
 if(topic==='love'||topic==='past')return reply((topic==='love'?love:past)+recall);
 const distance=i=>Math.hypot(p.x-sites[i][1],p.z-sites[i][2]);
 let candidates=[0,1,2,3,4,5].filter(i=>choice(i)===undefined);
 let prefix=book.length+' of six memories recovered. ';
 if(topic==='bridge'){
  if(choice(1)===1||choice(4)===1||(choice(0)===1&&choice(5)===1))
   return reply('The orchard cannot take root in this timeline. Two futures remain. '+(book.length>=3?'Return to the Observatory.':'Find three memories in total.'),book.length>=3?6:-1);
  candidates=[1,4,...(choice(0)===0||choice(5)===0?[]:[0,5])].filter(i=>choice(i)===undefined);
  prefix=candidates.length?'A living bridge needs a planted seed, bound gears and either a ringing bell or a voice sent through time. ':'The orchard is ready. Choose Grow a bridge. ';
 }else if(book.length>=3)candidates=[6];
 const target=candidates.sort((a,b)=>distance(a)-distance(b))[0]??6;
 const [place,u,v]=sites[target];
 const direction=['north','northeast','east','southeast','south','southwest','west','northwest'][(8+Math.round(Math.atan2(u-p.x,p.z-v)*4/Math.PI))%8];
 return reply(prefix+'I sense '+signals[target]+'. '+(distance(target)<5.8?'Explore '+place+' here.':place+' lies '+Math.round(distance(target))+' metres '+direction+'.'),target);
}
