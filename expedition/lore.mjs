export const crew=[
 ['Mira','Navigator','#5affd0','The current carries voices. I know where to listen.'],
 ['Kael','Salvager','#ffad48','Every broken machine remembers its maker.'],
 ['Lyra','Archivist','#fc82ae','I can read the letters the sea erased.'],
 ['Orin','Sentinel','#90a9ff','No one gets left below the tide.']
];
export const sites=[
 ['Bell Tower',-42,-42,'A bell without a rope','At the thirteenth stroke, the water goes still. The bell is warm. On its lip Sol carved two initials, then crossed his own out. He meant to take her place.','Keep it ringing','Muffle the bell','ring'],
 ['Glass Garden',42,-36,'The orange tree','One tree still bears fruit beneath the glass. In the rind of an orange, Inez has scratched a message. “I remember the bakery. I remember your hands. I’m starting to forget my name.”','Plant a seed','Take the fruit','seed'],
 ['West Wreck',-52,20,'Passenger 414','The lifeboat manifest lists 413 survivors. A last line appears in salt. Inez paid with half a wedding ring, but the ferryman never came back. His lantern is still burning.','Raise the lantern','Pocket the ring','light'],
 ['Coral Court',37,39,'A sculptor’s secret','The statue looks like Sol at twenty-six. Inside its clasped hands is a note. “If I come home tomorrow and you are old, tell me everything twice.” Twelve winters have passed above.','Free the hands','Seal the note','hands'],
 ['Moon Gate',3,-70,'The missing minute','This is where Inez stopped time. The evacuation boats escaped, but the city keeps drowning in the same sixty seconds. The two gears can turn together if something living bridges them.','Bind the gears','Split the gears','bind'],
 ['The Archives',-20,61,'The second voice','A wax cylinder plays a vow. Then another voice, recorded yesterday. Sol has been rowing out every winter and dropping two oranges into the sea. Today one came back peeled.','Send his voice','Save the cylinder','voice'],
 ['Observatory',0,0,'The thirteenth hour','Inez is on the other side of the glass, one hand on a lever. Sol reaches for her. The two halves of the city are drifting apart. Which future will you give them?']
];
export function endings(book){
 const yes=id=>book.some(b=>b.id===id&&b.choice===0);
 const options=[['Bring Inez home','A second first date','The observatory folds into the sea. Inez breaks the surface beside Sol’s boat. She touches his silver hair. “Do you still take your coffee bitter?” He shakes his head. “Good,” she says. “I loved getting to know you.”'],
 ['Restore Luma','The last keeper','The city rises. Every kitchen fills with light. In the bell tower a young woman winds the clock by hand. Every Sunday Sol climbs the stairs with two oranges. Each time they have exactly one minute.']];
 if(yes(1)&&yes(4)&&(yes(0)||yes(5)))options.push(['Grow a bridge','The orchard between seconds','A seed slips between the turning gears. Roots cross the minute, carrying a familiar sound into the dark. Inez follows it home. Years later children run between the two cities on branches heavy with oranges.']);
 return options;
}
