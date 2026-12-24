// Each chart uses a local origin at its transit buoy. Coordinates are in metres.
export const charts=[
 {name:'Lantern Harbour',color:'#ffd080',x:-3,z:24,sites:[0,10,3],needs:[],links:[1,2],
  log:'A rescue bell sounds below your boat. The buoy prints five boarding slips and a sixth with the name cut out. Find the missing passenger.',
  report:'The printer wakes again. Two tickets slide out, one to the clinic and one to the library. Both bear the same thumbprint.'},
 {name:'Glass Gardens',color:'#ff8cac',x:-44,z:0,sites:[11,2,4],needs:[0],links:[0,3],
  log:'The clinic grew replacement organs in glass. A patient is still listed as recovering. His bed has been dry for ten years.',
  report:'A nurse recorded two heartbeats under one patient number. The second begins forty seconds after the first stops.'},
 {name:'Tidal Library',color:'#58efd4',x:57,z:20,sites:[7,1,12],needs:[0],links:[0,3],
  log:'The stacks are full of sealed cylinders. Touch one and you remember a kitchen, a rainstorm and a mother you have never met.',
  report:'Inside the last cylinder Arjun whispers, “If you hear me on the radio, ask me what I forgot.” The receiver above the shelf starts ringing.'},
 {name:'Storm Relay',color:'#96baff',x:26,z:-59,sites:[5,6,13],needs:[1,2],links:[1,2,4],
  log:'Two channels share a frequency. One plays a heartbeat from the clinic. The other plays the library recording, a breath ahead of it.',
  report:'You ask what Arjun forgot. “How to die,” says the receiver. A sealed council chamber surfaces on the chart.'},
 {name:'The Sixth Chamber',color:'#ce9aff',x:-16,z:-28,sites:[14,9,8],needs:[3],links:[3],
  log:'Five seats face a door. A sixth faces the wall. Behind it you find a live picture of your own descent, dated ten years ago.',
  report:'The screen shows the crew returning to shore. One more shadow climbs out of the water. The transmitter offers a single use before it floods.'}
];
export const region=i=>charts.findIndex(c=>c.sites.includes(i));
export const cleared=(found,k)=>charts[k].sites.every(i=>found.includes(i));
export const opened=(found,k)=>charts[k].needs.every(j=>cleared(found,j)&&opened(found,j));
export const terminals=(p,markers,found)=>charts.findIndex((c,k)=>opened(found,k)&&c.sites.some((i,j)=>{
 const m=markers[i];return (!j||found.includes(i))&&Math.hypot(p.x-m.x,p.z-m.z,p.lift||0)<=5;
}));
