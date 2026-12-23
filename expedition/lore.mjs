import places from './world/sites.json' with {type:'json'};
import divers from './avatars/crew.json' with {type:'json'};
import chapters from './story/chapters.json' with {type:'json'};
import outcomes from './story/endings.json' with {type:'json'};

export {places,divers};
export const crew=divers.map(d=>[d.name,d.role,d.color,d.quote]);
const ordered=places.map(p=>chapters[p.id]);
export const signals=ordered.map(c=>c.signal);
export const witnesses=ordered.map(c=>[c.speaker,c.love,c.past]);
export const sites=places.map(({name,x,z},i)=>{
 const c=ordered[i];
 return [name,x,z,c.title,c.body,...c.choices];
});
export function endings(book){
 const yes=id=>book.some(b=>b.id===id&&b.choice===0);
 const bridge=yes(1)&&yes(4)&&(yes(0)||yes(5));
 return outcomes.slice(0,bridge?3:2).map(e=>[e.choice,e.title,e.body]);
}
export function callSign(avatar,seat){
 return crew[avatar][0]+(seat>=4?' '+(1+Math.floor(seat/4)):'');
}
