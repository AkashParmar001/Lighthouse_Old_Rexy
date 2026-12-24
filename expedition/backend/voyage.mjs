import {randomInt} from 'node:crypto';
// Shared bell expedition. Air units are game costs per leg, independent of diver tanks.
// Name, depth, neighbours, required tool, reward, scene, tool result, answers (first correct), discovery.
const route=[
['Moon Pier',0,[1,2,3,4,5],'Notebook','Compass','Rain needles the fish market awnings. Leela unfolds a chart on a crate. A red thread runs from her childhood home to an empty square offshore. Find the ferry children’s lost names.','The tide clerk wrote “I rise twice a day here, leave lace on stone and never climb the stairs.” Which mark starts the trail?',['Salt line','Weather vane','Clock hands'],'A compass slides from the tide gauge. Its lid carries two sets of initials.'],
['Gull Light',0,[0,3],'Compass','Prism','Wind pushes the lighthouse door against your shoulder. Through the broken lens, the harbour looks like a handful of coins.','Facing east, turn left a quarter turn, then reverse. Which shutter faces the missing light?',['South','North','West'],'A triangular lens falls into your palm. Its edges are blackened by fire.'],
['Salt Flats',0,[0,3],'Compass','Hydrophone','Flamingos lift from the pink pans. An overturned radio van casts a long shadow across the white crust.','The antenna shadow points west. The rescue launch sailed towards the rising sun. Which bearing?',['090°','270°','180°'],'Noor’s spare listening gear still works. A child whispers through the static.'],
['Ferry Yard',0,[0,1,2,6],'Prism','Line cutter','The burnt ferry sits high on wooden blocks. Tiny shoes hang from the rails, each holding a marigold.','A beam splits across three lockers. The note says “Open the colour between green and violet in the rainbow.”',['Blue','Red','Yellow'],'Inside is a rescue cutter. Someone scratched “Count the children twice” into its handle.'],
['Kelp Cathedral',12,[0,5,6,7],'Line cutter','Slate','A green turtle pulls against a drifting net. Each kick cinches a loop around the bell rail.','The net has a slack tail, a taut loop and a weighted anchor. Which cut releases tension without touching the turtle?',['Free the anchor line','Cut the tail','Cut beside the flipper'],'The turtle slips away. A slate caught in the net shows rows of ferry seats.'],
['Parrotfish Gardens',16,[0,4,7,8],'Prism','Camera','A school of silver fish parts around a giant clam. Red paint has vanished into the blue gloom.','The prism reveals only blue and green in the ambient light. What brings back red detail?',['White inspection lamp','Stronger blue filter','Longer blue exposure'],'A red arrow points to a sealed survey camera. The last frame shows a ferry underwater.'],
['The Second Ferry',28,[3,4,9],'Camera','Winch','A moray watches from the wheelhouse. The ship in the yard had a twin. This one went down with the evacuation register.','In the mirrored photograph the dial reads 2:00. Where is the real hour hand?',['10','2','8'],'The locker opens. A winch drum holds a strip of names instead of cable.'],
['Ink Caves',35,[4,5,8,10],'Slate','Beacon','An octopus carries a porcelain cup through an arch. Its suckers leave circles on the silt.','The slate pairs seats across the aisle. 1 faces 2, 3 faces 4. Which seat faces 17?',['18','16','19'],'Behind seat 18 a beacon blinks. Its call sign belongs to the child listed in both seats.'],
['Whale Canyon',48,[5,7,9,11],'Hydrophone','Acoustic key','A calf rolls beneath its mother. You stop the propellers. In the quiet, a third voice answers from the rock.','Calls arrive at 2, 5, 9, 14 seconds. The gaps grow by one. When does the stone answer next?',['20 seconds','19 seconds','21 seconds'],'The rock sings back a ferry boarding tune. The calf follows its mother into the dark.'],
['Black Chimneys',65,[6,8,10],'Winch','Heat shield','White crabs crowd a warm ledge. A metal plate hangs over the vent on two chains.','The drum winds two metres per turn but a pulley halves the rise. How many turns lift the plate four metres?',['4','2','8'],'The plate fits the bell hull. On its underside a child has drawn two boats and one long bridge.'],
['Lantern Trench',90,[7,9,11],'Heat shield','Seal','Lanternfish flicker like apartment windows. A hot current rattles the glass. A hatch carries three wheels.','The inscription reads “I double with every step.” The first wheels read 3 and 6. Set the third.',['12','9','18'],'A wax seal bears the harbour office stamp. The missing register was deliberately sunk.'],
['City of Names',110,[8,10],'Acoustic key','Register','The ancient city climbs the canyon wall in terraces. Every window holds a clay lamp. One by one they glow as the bell passes.','The beacon and seal reveal 24 tickets, two issued to the same child. How many distinct children sailed if all others had one each?',['23','24','22'],'Leela reads the duplicates. “Kabir. Dev. He went back aboard to carry the last little girl. That was me.” She opens the harbour radio and reads every child’s name once. Far below, twenty-three lamps stay lit.']
];
const cost=(a,b)=>route[b][1]===0?0:Math.ceil(6+route[b][1]/5+Math.abs(route[a][1]-route[b][1])/10);
const tools=v=>['Notebook',...v.done.map(i=>route[i][4])];
const anchors=[[0,21],[-20,60],[30,62],[70,40],[-55,55],[50,55],[68,5],[-65,-30],[35,-65],[-32,-65],[8,-48],[-55,-55]];
export function voyage(c,a,p){

 const v=c.voyage??={site:0,air:100,done:[],version:0};
 if(a.version!==v.version)return 'Crew chart updated. Check the new position.';
 const surface=p.lift>=4.65;
 if(p.emergency)return 'Recover your air first.';
 const i=v.site,[,,links,tool,reward]=route[i];
 if(a.move==='return'||links.includes(a.move)){
  if(!surface&&a.move!=='return')return 'Hold Space to surface before boarding.';
  const j=a.move==='return'?0:a.move;
  const remaining=v.air-cost(i,j);
  if(remaining<10&&route[j][1])return 'Reserve reached. Recall the bell to Moon Pier.';
  Object.assign(p,{x:anchors[j][0],z:anchors[j][1]+(j>=4?8:0),lift:5});
  v.site=j;v.air=route[j][1]?remaining:100;v.version++;delete v.inspect;
  return 'Moored at '+route[j][0];
 }
 if(i<4&&!surface)return 'Surface to inspect this stop.';
 if(i>=4&&Math.hypot(p.x-anchors[i][0],p.z-anchors[i][1],p.lift)>5)return 'Dive and swim within 5 m of the gold beacon.';
 if(v.done.includes(i))return 'Already charted.';
 const kit=tools(v);
 if(route[i][1]&&v.air<=10)return 'Reserve only. Recall the bell.';
 if(i===11&&(!kit.includes('Beacon')||!kit.includes('Seal')))return 'Recover the beacon and seal first.';
 if(!kit.includes(tool))return 'Missing '+tool;
 if(a.tool===tool&&!v.inspect){v.slot=randomInt(3);v.inspect=true;v.version++;return 'Instrument ready.'}
 if(!v.inspect||!Number.isInteger(a.answer)||a.answer<0||a.answer>2)return 'Check your equipment.';
 v.version++;
 if(a.answer!==v.slot){
  if(route[i][1])v.air=Math.max(10,v.air-5);
  delete v.inspect;
  return 'No match. Check the reading again.';
 }
 v.done.push(i);delete v.inspect;
 return 'Recovered '+reward;
}
function directions(site,done,kit){
 const queue=[[site]],seen=new Set([site]);
 for(const path of queue){
  const i=path.at(-1);
  if(!done.includes(i)&&kit.includes(route[i][3])&&(i!==11||[7,10].every(k=>done.includes(k))))
   return path.length===1?'Inspect this stop.':'Travel via '+path.slice(1).map(k=>route[k][0]).join(' → ')+'.';
  for(const j of route[i][2])if(!seen.has(j)){seen.add(j);queue.push([...path,j])}
 }
 return 'Open M for the station records.';
}
export function voyageView(c){
 const v=c.voyage??{site:0,air:100,done:[],version:0};
 const {site:i,air,version,done,inspect}=v;
 const [name,depth,links,tool,,scene,prompt,choices,discovery]=route[i];
 const kit=tools(v),need=i===11?['Beacon','Seal',tool]:[tool];
 const missing=need.filter(t=>!kit.includes(t)).map(t=>t+' at '+route.find(r=>r[4]===t)[0]);
 return {direction:directions(i,done,kit),anchor:anchors[i],site:i,air,version,name,depth,kit,count:done.length,scene,
  detail:done.includes(i)?discovery:missing.length?'Find '+missing.join(', '):inspect?prompt:'Select equipment to investigate.',
  choices:inspect?choices.map((_,j)=>choices[(j+3-v.slot)%3]):null,
  gear:!done.includes(i)&&!inspect&&!missing.length?[tool,...kit.filter(t=>t!==tool).slice(-2)].sort():[],
  links:links.map(j=>[j,route[j][0],cost(i,j),done.includes(j)])};
}
