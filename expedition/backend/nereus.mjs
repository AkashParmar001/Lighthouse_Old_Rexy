import {voyage,voyageView} from './voyage.mjs';
import {charts,cleared,region,opened,terminals} from '../engine/atlas.mjs';
import story from '../story/nereus.json' with {type:'json'};
import {randomInt} from 'node:crypto';

// Location, horizontal coordinates, investigation prompt, supported inference and alternatives.
const files=[
 ['Reception',-3,24,'Which two records contradict each other?','The ID card and crew manifest','The rescue log and tide chart','The map and power bill'],
 ['Research library',56,-14,'Which sample would test what the device preserves?','A memory recorded before and recalled after transfer','Water pressure before a dive','The age of the station walls'],
 ['Medical bay',-60,-11,'What can the biometric mismatch establish?','The body fails the identity check','The survivor has no memories','An earthquake erased the manifest'],
 ['Power plant',20,48,'How would you distinguish recent use from standby power?','Compare room access times with power spikes','Count the station lamps','Check the original launch date'],
 ['Observation dome',-70,20,'Where did the photographer accidentally capture someone?','In a reflection','In a caption','In a fingerprint'],
 ['Radio tower',26,-59,'When were the missing messages erased?','Before the rescue team arrived','After the new crew landed','Before the expedition began'],
 ['Identity lab',-4,-71,'Which test could expose a copy that knows private memories?','Compare physical biometrics','Ask for a childhood nickname','Ask for a familiar song'],
 ['Crew quarters',57,20,'What record could identify the other attendee?','Door access on the night of the meeting','The following year’s dive log','A seismic chart'],
 ['Security wing',-38,-32,'Which detail does the footage fail to show?','How the figure left','Whether someone entered','Whether the room was locked'],
 ['Council hall',15,-23,'Who is definitely bound by the agreement?','Five registered researchers','Every rescuer','The new expedition'],
 ['Personnel archive',-24,49,'What would independently verify the earliest part of this life?','A record predating recruitment','Another station-issued pass','The expedition’s final report'],
 ['Emergency control',-44,0,'Which independent instrument challenges the official explanation?','A seismograph','An oxygen gauge','A biometric reader'],
 ['Director’s office',75,35,'What does Arjun ask the reader to trace?','Someone carrying his memories','His body on the seabed','The damaged rescue vessel'],
 ['Signal array',63,-50,'Which details could both be genuine?','An old expedition code and a recent transmission','A recent code and a decade-old timestamp','A missing timestamp and an unknown code'],
 ['Deep communications',-16,-28,'What does the authentication record prove?','The invitation came from inside the station','Arjun is alive','The survivor sent it from the surface']
];
const coords=files.map(([area,x,z])=>({area,x,z}));
const outcomes=story.outcomes;
// Each diver sees only their own final relay test.
const panels=[
 ['Which district links both branches to the chamber?','Storm Relay','Glass Gardens','Lantern Harbour'],
 ['A jammed contact is live. First step?','Isolate the supply','Pull the contact','Flood the circuit'],
 ['Which record contradicts the ID card?','The manifest','The tide table','The hull plan'],
 ['Which record proves the invitation came from inside?','Authentication log','Crew portrait','Boarding slip'],
 ['Where were replacement organs grown?','Glass Gardens','Tidal Library','Storm Relay'],
 ['Two parallel 6 ohm resistors give what resistance?','3 ohms','12 ohms','6 ohms'],
 ['How long was the station abandoned?','Ten years','Five months','Six weeks'],
 ['What could expose someone carrying copied memories?','Biometric mismatch','A familiar song','A nickname'],
 ['Where was the missing figure caught on camera?','A reflection','A caption','A tide chart'],
 ['How many registered researchers had signed?','Five','Six','Seven'],
 ['Which explains a recent signal with an old code?','Reused credentials','An empty channel','A dead transmitter'],
 ['Three flashes every four seconds. How many flashes in five full cycles?','15','12','20']
];
export function panel(r,p){
 const c=r.nereus;
 if(!panels[p.seat]||!c?.finished||c.choice!=null||c.repairs?.includes(p.seat))return;
 const [prompt,...options]=panels[p.seat];
 const index=(c.order[p.seat]+c.order[14])%3;
 return {prompt,options:options.map((_,j)=>options[(j+3-index)%3])};
}
const holds=new WeakMap();
export function newCase(){
 return {started:Date.now(),found:[],order:files.map(()=>randomInt(3)),scans:{}};
}
const near=(p,i)=>Math.hypot(p.x-files[i][1],p.z-files[i][2],p.lift||0)<=5;
export function investigate(room,p,action,now){
 const c=room.nereus;
 if(!c)return;
 if(action?.voyage){
  const notice=voyage(c,action.voyage,p);
  if(c.linked&&!c.finished&&c.found.length===files.length&&c.voyage.done.length===12)c.finished=now;
  room.dirty=true;return notice;
 }
 if(c.finished&&action?.salvage!==true&&action?.travel===undefined){
  c.repairs??=[];
  if(panel(room,p)&&Number.isInteger(action?.repair)){
   if(action.repair!==(c.order[p.seat]+c.order[14])%3)return 'Circuit rejected. Check the record and retry.';
   c.repairs.push(p.seat);room.dirty=true;
   return 'Relay contact restored';
  }
  if(c.repairs.length>=Math.min(2,room.size)&&c.choice==null&&Number.isInteger(action?.resolve)&&outcomes[action.resolve]){
   c.choice=action.resolve;room.dirty=true;
  }
  return;
 }
 if(action?.salvage===true){
  const k=terminals(p,coords,c.found);
  if(k<0||!charts[k].sites.every(i=>c.found.includes(i)))return 'Recover all three district records first.';
  c.relics??=[];
  if(c.relics.includes(k))return 'Artifact already aboard';
  c.relics.push(k);room.dirty=true;
  return 'Artifact recovered • '+c.relics.length+'/5';
 }
 if(action?.travel!==undefined){
  const from=terminals(p,coords,c.found),to=action.travel;
  if(from<0||!(charts[from].links.includes(to)||([1,2].includes(from)&&to===3-from&&[1,2].every(k=>c.relics?.includes(k))))||!opened(c.found,to))return 'Select an open link at a transit buoy or verified record.';
  if(p.emergency||room.vault?.core?.owner===p.seat&&p.seat!==undefined)return 'Surface or drop the core before travelling.';
  const dest=charts[to];
  Object.assign(p,{x:dest.x,z:dest.z,lift:0});
  for(const times of holds.get(c)?.values()||[])times.delete(p);room.dirty=true;
  return 'Arrived • '+dest.name;
 }
 const team=[...room.players.values()];
 const needed=room.size===1?1:2;
 if(!holds.has(c))holds.set(c,new Map());
 const timers=holds.get(c);
 for(let i=0;i<files.length;i++){
  if(!opened(c.found,region(i))||c.found.includes(i)||c.scans[i])continue;
  const lights=team.filter(d=>d.torch&&now-d.last<850&&near(d,i));
  let times=timers.get(i);
  if(!times)timers.set(i,times=new Map());
  for(const [d,t] of times)if(!lights.includes(d)||now-t.last>850)times.delete(d);
  for(const d of lights)times.set(d,{start:times.get(d)?.start??now,last:now});
  if([...times.values()].filter(t=>now-t.start>=3000).length>=needed){
   c.scans[i]=true;timers.delete(i);room.dirty=true;
  }
 }
 const i=action?.evidence;
 if(!Number.isInteger(i)||!files[i]||!opened(c.found,region(i))||!near(p,i)||!c.scans[i]||c.found.includes(i))return;
 if(!Number.isInteger(action.answer)||action.answer<0||action.answer>2)return;
 delete c.scans[i];
 if(action.answer!==c.order[i]){
  c.order[i]=randomInt(3);
  return 'That conclusion goes beyond the evidence. Scan again and compare the records.';
 }
 c.found.push(i);
 if(c.found.length===files.length&&(!c.linked||c.voyage?.done.length===12))c.finished=now;
 return 'Evidence verified • '+story.clues[i].title;
}
export function brief(room){
 const c=room.nereus;
 if(!c)return;
 return {linked:!!c.linked,voyage:voyageView(c),repairs:c.repairs||[],relics:c.relics||[],epilogue:c.finished?(outcomes[c.choice]??null):null,intro:story.intro,needed:room.size===1?1:2,found:c.found,ending:c.finished?((c.linked?'Leela lays the two ferry tickets beside the medical chart. “I remember his hand now. The scar ran all the way across it.” ':'')+story.ending):null,
  chapters:charts.map((_,k)=>cleared(c.found,k)?story.chapters[k]:null),
  seconds:c.finished?Math.floor((c.finished-c.started)/1000):null,
  markers:files.map(([area,x,z,prompt,...answers],i)=>{
   const point={area,x,z,locked:!opened(c.found,region(i))};
   if(c.found.includes(i))return {...point,...story.clues[i]};
   if(!c.scans[i])return point;
   const choices=answers.map((_,j)=>answers[(j-c.order[i]+3)%3]);
   return {...point,...story.clues[i],prompt,choices};
  })};
}
