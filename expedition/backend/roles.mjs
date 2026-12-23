export function vacancies(size,players){
 const counts=[0,0,0,0];
 for(const p of players)counts[p.avatar]++;
 const base=Math.floor(size/4);
 // Extra seats go to distinct roles, in the order players claim them.
 const extra=size%4-counts.filter(n=>n>base).length;
 return counts.map(n=>Math.max(0,base+(extra>0?1:0)-n));
}
export function seatFor(players,avatar){
 const occupied=new Set(players.map(p=>p.seat));
 let seat=avatar;
 while(occupied.has(seat))seat+=4;
 return seat;
}
