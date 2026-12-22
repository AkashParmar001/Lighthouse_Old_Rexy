import {landmark,outfit} from './engine/models.mjs';
import {places,divers as roster} from './lore.mjs';
import * as T from './node_modules/three/build/three.module.js';
import {crew,sites,endings} from './lore.mjs';
const $=id=>document.getElementById(id),{PI,sin,cos}=Math,tau=2*PI;
const scene=new T.Scene(),camera=new T.PerspectiveCamera(55,1,.1,210);
const renderer=new T.WebGLRenderer({canvas:$('world'),antialias:true});
function resize(){camera.aspect=innerWidth/innerHeight;camera.updateProjectionMatrix();renderer.setPixelRatio(Math.min(devicePixelRatio,1.6));renderer.setSize(innerWidth,innerHeight)}
resize();window.onresize=resize;
scene.background=new T.Color(0x146783);scene.fog=new T.FogExp2(0x136581,.021);
scene.add(new T.HemisphereLight(0xdfffff,0x6687ad,2));
const sun=new T.DirectionalLight(0xffe3bd,2.4);sun.position.set(-20,35,18);scene.add(sun);
function group(parent,x=0,y=0,z=0){let a=new T.Group();parent.add(a);a.position.set(x,y,z);return a}
const geo={ball:new T.SphereGeometry(1,20,12),cube:new T.BoxGeometry(),tube:new T.CylinderGeometry(1,1,1,16),spike:new T.ConeGeometry(1,1,7),rock:new T.DodecahedronGeometry(),ring:new T.TorusGeometry(1,.075,7,36)};
const mats=new Map();
function obj(parent,type,color,x,y,z,w,h=w,d=w){
 if(!mats.has(color))mats.set(color,color[0]==='!'?new T.MeshBasicMaterial({color:color.slice(1)}):new T.MeshStandardMaterial({color,flatShading:type==='rock'}));
 const m=new T.Mesh(geo[type],mats.get(color));parent.add(m);m.position.set(x,y,z);m.scale.set(w,h,d);return m;
}
const ink='#092238',metal='#31516a',brass='#d89946',bright='!#fff3bb';
function diver(i){
 const body=group(scene),k=crew[i][2],light='!'+k,limbs=[];
 const make=(...p)=>obj(body,...p);
 make('ball',ink,0,1.02,0,.36,.49,.28);
 make('ball',k,0,1.22,0,.41,.28,.295);
 make('tube',brass,0,.83,0,.36,.095,.29);
 make('cube',metal,0,1.21,-.34,.56,.68,.24);
 make('cube',light,0,1.24,-.478,.3,.09,.03);
 for(let s of [-1,1]){
  make('tube',i===1?brass:metal,s*.23,1.15,-.39,.108,.66,.11);
  const arm=group(body,s*.435,1.33,0),leg=group(body,s*.19,.76,0);
  limbs.push({s,arm,leg});
  obj(arm,'ball',k,0,-.08,0,i===1?.23:.16,.17,.18);
  obj(arm,'ball',ink,0,-.32,0,.123,.24,.13);
  obj(arm,'tube',light,0,-.43,0,.13,.068,.13);
  obj(arm,'ball',metal,0,-.58,.045,.14,.16,.15);
  obj(leg,'ball',ink,0,-.27,0,.143,.36,.16);
  obj(leg,'tube',k,0,-.44,0,.148,.115,.15);
  obj(leg,'cube',metal,0,-.62,.08,.28,.2,.35);
  obj(leg,'cube',k,0,-.68,.31,.29,.055,.34);
  if(s===1){obj(arm,'tube',brass,0,-.58,.22,.107,.38,.107).rotation.x=PI/2;obj(arm,'ball',bright,0,-.58,.42,.11,.11,.045)}
 }
 make('tube',brass,0,1.46,0,.45,.13,.4);
 make('ball',i===1?brass:k,0,1.94,0,.615,.59,.56);
 make('ball',ink,0,1.95,.23,.59,.48,.45);
 make('ball','#125277',0,1.97,.28,.53,.417,.443);
 for(let s of [-1,1]){
  make('ball',light,s*.165,1.96,.715,.046,.085,.023);
  make('ball',metal,s*.588,1.92,0,.104,.21,.21);
  make('ball',light,s*.664,1.92,0,.044,.13,.13)
 }
 make('ball','!#b8efff',-.23,2.23,.595,.135,.036,.023).rotation.z=.38;
 if(i===0){make('tube',ink,.38,2.54,0,.024,.55);make('ball',light,.38,2.84,0,.087);for(let j=0;j<3;j++)make('spike',k,0,2.55,-j*.18,.11,.41-j*.065,.17)}
 if(i===1){make('cube',metal,0,2.39,.32,.72,.16,.25);make('ball',bright,0,2.4,.49,.14,.14,.086);make('cube',brass,0,1.16,.32,.39,.22,.1)}
 if(i===2){for(let s of [-1,1]){make('ball','#99315f',s*.47,2.36,-.23,.25);make('ring',brass,s*.47,2.36,-.14,.232)}make('ring',light,0,1.47,0,.45).rotation.x=1.35;make('cube',k,.06,1.1,-.56,.29,1.1,.052).rotation.z=.21}
 if(i===3){for(let s of [-1,1])make('spike',brass,s*.42,2.53,0,.155,.68,.18).rotation.z=-s*.44;make('ring',k,0,2.82,0,.44).rotation.x=PI/2;make('rock',k,-.54,1.12,.18,.28,.42,.17)}
 const label=document.createElement('canvas');label.width=256;label.height=64;
 const pen=label.getContext('2d');pen.fillStyle='#001721e6';pen.beginPath();pen.roundRect(0,0,256,64,22);pen.fill();pen.fillStyle=k;pen.font='bold 42px Arial';pen.textAlign='center';pen.fillText(crew[i][0],128,48);
 const tex=new T.CanvasTexture(label);tex.colorSpace=T.SRGBColorSpace;
 const tag=new T.Sprite(new T.SpriteMaterial({map:tex,depthWrite:false}));tag.scale.set(2,.5,1);tag.position.y=3.26;tag.visible=false;body.add(tag);
 const halo=make('ring',light,0,-.23,0,.69);halo.rotation.x=PI/2;
 return {body,halo,tag,move(t,speed){for(const {arm,leg,s} of limbs){
 const phase=sin(t*8+i)*speed;
 arm.rotation.x=-.24+s*(phase*.52-.18);arm.rotation.z=s*(.17+.08*sin(t*2+i));leg.rotation.x=s*phase*.64+.14}
 body.rotation.x=.12*speed;}};
}
const divers=crew.map((_,i)=>diver(i));
roster.forEach(({model},i)=>{
 if(model)outfit(divers[i],model).catch(console.error);
});
let seed=719;const rand=()=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296);
const level=group(scene),ground=(x,z)=>.7*sin(x*.15)*cos(z*.11)+.32*sin((x+z)*.26);
const terrain=new T.PlaneGeometry(230,230,140,140);terrain.rotateX(-PI/2);
const pos=terrain.attributes.position,shades=[];
for(let i=0;i<pos.count;i++){const x=pos.getX(i),z=pos.getZ(i);pos.setY(i,ground(x,z));const col=new T.Color('#1c727c').lerp(new T.Color('#92c2aa'),.46+.23*sin(x*.31+z*.2)+.18*cos(z*.6)+.1*rand());shades.push(col.r,col.g,col.b)}
terrain.setAttribute('color',new T.Float32BufferAttribute(shades,3));terrain.computeVertexNormals();level.add(new T.Mesh(terrain,new T.MeshStandardMaterial({vertexColors:true})));
const scenery=group(level),stone='#50858a',stone2='#75aaa1';
function coral(parent,x,y,z,h,c){
 for(let j=-1;j<=1;j++){
 let stalk=obj(parent,'rock',c,x+j*h*.23,y+h*.42,z+j*.21,h*.135,h*(.4+.23*rand()),h*.13);stalk.rotation.z=-j*.46;
 obj(parent,'rock',c,x+j*h*.35,y+h*.73,z,h*.09,h*.32,h*.09)
 }}
for(let i=0;i<970;i++){
 const x=rand()*188-94,z=rand()*188-94,r=Math.hypot(x,z),y=ground(x,z);
 if(sites.some(([,u,v])=>Math.hypot(x-u,z-v)<8)||Math.abs(x)<4||Math.abs(z)<4)continue;
 if(i%3===0)coral(scenery,x,y,z,rand()*2+.45,['#ec5776','#ff9460','#006354','#8c69c9','#0cae9b'][i%5]);
 else obj(scenery,'rock',i%2?stone:stone2,x,y-.1,z,.3+rand()*1.6,rand()*.95,.3+rand()*1.65).rotation.y=i
}
for(let i=0;i<160;i++){let a=i*tau/160;obj(scenery,'rock',stone,98*cos(a),0,98*sin(a),6,5+rand()*21,6)}
function pillar(p,x,z,h){obj(p,'tube',stone2,x,h/2,z,.62,h,.62);for(let y of [.3,h-.26])obj(p,'cube',stone,x,y,z,1.78,.6,1.78);obj(p,'tube',brass,x,h-.72,z,.71,.15,.71)}
const beacons=[];
sites.forEach(([title,x,z],i)=>{
 const p=group(scenery,x,ground(x,z),z),accent=['#ffd67f','#4ff6c9','#ffac78','#ff819f','#bba1ff','#81eeff','#ffdb82'][i];
 if(places[i].model){
  const anchor=group(level,x,ground(x,z),z);
  landmark(anchor,places[i].model).catch(console.error);
 }else{
 for(let k=0;k<3;k++)obj(p,'tube',k===2?stone2:stone,0,k*.25,0,4.8-k*.48,.35,4.8-k*.48);
 obj(p,'ring',brass,0,.74,0,3.5).rotation.x=PI/2;
 if(i===0){for(let k of [-1,1])for(let j of [-1,1])pillar(p,2.6*k,j*2.6,13);obj(p,'spike',brass,0,15,0,6,5,6);obj(p,'spike',brass,0,10,0,2,4,2);obj(p,'ball',bright,0,8,0,.55)}
 if(i===1){for(let a=0;a<PI;a+=PI/7)obj(p,'ring',brass,0,1,0,6).rotation.y=a;for(let k=0;k<16;k++)coral(p,5*cos(k),0,5*sin(k),3,'#16dba3')}
 if(i===2){obj(p,'rock','#723c30',0,1,-4,10,2,3);obj(p,'tube',brass,0,6,-4,.21,13,.21).rotation.z=.3;for(let k=0;k<3;k++)obj(p,'cube','#f0c795',-1,6+k*2,-4,7-k,1.7,.14).rotation.z=.3}
 if(i===3)for(let k=0;k<15;k++)coral(p,6*cos(k),0,6*sin(k),2+rand()*5,'#fa5677');
 if(i===4){for(let k=0;k<3;k++)obj(p,'ring',k===1?'!'+accent:brass,0,6,-k,6-k*.43);pillar(p,-7,0,9);pillar(p,7,0,9)}
 if(i===5){for(let k=-2;k<=2;k++){pillar(p,k*3,-4,7);obj(p,'cube',stone,k*3,7.4,-4,3,.85,2)}for(let j=0;j<4;j++)obj(p,'cube',brass,0,1+j,-3,12,.22,.8)}
 if(i===6){for(let k=0;k<8;k++)pillar(p,6*cos(k*PI/4),6*sin(k*PI/4),8);for(let j=0;j<4;j++)obj(p,'ring',brass,0,8,0,5+j*.7).rotation.set(.35*j,j,.5);obj(p,'ball','!#ffe8a0',0,9,0,1.7)}
 }
 const gem=obj(level,'rock','!'+accent,x,p.position.y+2,z,.59,1,.59);
 beacons.push(gem);obj(p,'tube','!'+accent,0,15,0,.035,29,.035)
});
// Collapsed aqueducts, anemone beds and shoals around the routes.
for(const [cx,cz,turn] of [[-27,-12,.55],[21,-17,-.6],[18,28,.5],[-32,39,1.2],[52,4,.1],[-12,-51,-.2]]){
 const p=group(scenery,cx,ground(cx,cz),cz);p.rotation.y=turn;
 for(let j=-2;j<=2;j++){pillar(p,j*5,0,j===2?3:7);
 if(j<1)obj(p,'cube',stone2,j*5+2.5,7.4,0,5.25,.82,1.75);
 for(let n=0;n<6;n++)obj(p,'tube',stone,j*5+.66*cos(n*PI/3),3.4,.66*sin(n*PI/3),.08,j===2?1:5.6,.08)}
}
for(let n=0;n<180;n++){
 const a=rand()*tau,r=8+rand()*75,x=cos(a)*r,z=sin(a)*r;
 if(Math.abs(x)<4)continue;
 const y=ground(x,z);
 for(let j=0;j<5;j++){
 const h=.45+rand()*1.8;
 obj(scenery,'spike',j%2?'#049991':'#156361',x+j*.18,y+h*.4,z+rand()*.6,.17,h,.12).rotation.z=(2-j)*.22;
 }
 obj(scenery,'rock','!#7cf2ca',x,y+.4,z,.085)
}
const shoals=[];
for(let i=0;i<6;i++){
 const p=group(level);shoals.push(p);
 for(let j=0;j<8;j++){
 const x=rand()*7,y=rand()*3,z=rand()*3;
 obj(p,'rock',i%2?'#ffb540':'#83ecdc',x,y,z,.37,.16,.12);
 obj(p,'spike','#ffdf86',x-.37,y,z,.16,.23,.08).rotation.z=-PI/2;
 }
}
// Batch static scenery into one draw call per material and geometry.
scenery.updateMatrixWorld(true);
const batches=new Map();
scenery.traverse(m=>{if(!m.isMesh)return;const id=m.geometry.id+':'+m.material.id;if(!batches.has(id))batches.set(id,[]);batches.get(id).push(m)});
for(const items of batches.values()){let m=new T.InstancedMesh(items[0].geometry,items[0].material,items.length);items.forEach((o,i)=>m.setMatrixAt(i,o.matrixWorld));level.add(m)}level.remove(scenery);
const points=new T.BufferGeometry();points.setAttribute('position',new T.Float32BufferAttribute(Array.from({length:7200},(_,i)=>i%3===1?rand()*24:rand()*170-85),3));
const motes=new T.Points(points,new T.PointsMaterial({color:0xabfff9,size:.106,transparent:true,opacity:.76}));scene.add(motes);
let selected=0,key='',code='',book=[],ending=null,players=[],x=0,z=21,yaw=PI,heading=0,tilt=.39,near=-1,target=-1,online=true,playing=false,endingSeen=false;
const room=new URLSearchParams(location.search).get('room');
if(room&&/^[A-Z0-9]{3,10}$/.test(room))$('code').value=room;
function select(i){
 selected=i;
 $('quote').textContent=crew[i][3];
 [...$('cards').children].forEach((b,k)=>b.classList.toggle('chosen',i===k))
}
crew.forEach(([name,role,color],i)=>{
 const b=document.createElement('button');b.innerHTML=name+'<i>'+role+'</i>';b.style.color=color;b.onclick=()=>select(i);$('cards').append(b)
});select(0);
const keys=new Set();let joy=[0,0],pointer;
const spirits=sites.map(([,u,v],i)=>{
 const root=group(level,u+1.8,0,v+1.8),glow=['!#ffce86','!#91ffdb','!#8acfff'][i%3];
 obj(root,'spike',metal,0,.76,0,.52,1.45,.42);
 obj(root,'ball',ink,0,1.61,0,.38,.43,.36);
 obj(root,'ring',glow,0,1.64,-.13,.54);
 for(const side of [-1,1]){
  obj(root,'ball',glow,side*.13,1.65,.34,.05);
  obj(root,'ball',brass,side*.4,1,0,.13,.37,.15).rotation.z=side*.44;
 }
 obj(root,'rock',glow,0,2.53,0,.12,.23,.12);
 return root;
});
let narration=false,revision=0;
function voiceButton(node,text){
 const btn=node('button','');btn.className='voice';
 function update(){btn.textContent=narration?'■ Stop narration':'▷ Narrate aloud'}
 function speak(){
  const synth=window.speechSynthesis;
  const voice=synth?.getVoices().find(v=>v.localService&&/^en/i.test(v.lang));
  if(!voice){narration=false;btn.textContent='No local English voice • Retry';return}
  const line=new SpeechSynthesisUtterance(text);
  line.voice=voice;line.lang=voice.lang;line.rate=.93;
  line.onerror=()=>{if(btn.isConnected&&narration){narration=false;btn.textContent='Voice unavailable • Retry'}};
  synth.speak(line);
 }
 btn.onclick=()=>{narration=!narration;update();if(narration)speak();else window.speechSynthesis?.cancel()};
 window.speechSynthesis?.getVoices();update();if(narration)speak();
}
function talk(id,result){
 const options=[];
 if(result?.target>=0)options.push(['Track '+sites[result.target][0],()=>target=result.target]);
 for(const [label,topic] of [['Where next?','route'],['Tell me about Sol and Inez','love'],['What happened here?','past'],['Can we grow a bridge?','bridge']]){
  options.push([label,()=>ask({id,topic})]);
 }
 dialog(result?.name||'ECHO',result?.text||'I can trace the next signal or piece together the story of Luma. Ask about a route, the lovers, the flood or the hidden ending.',options);
 const form=document.createElement('form'),input=document.createElement('input'),send=document.createElement('button');
 input.maxLength=120;input.placeholder='Ask a question…';input.setAttribute('aria-label','Question');
 send.textContent='Ask'+(result?' again':' ECHO');send.style.width='100%';
 form.append(input,send);$('paper').append(form);
 if(result) $('paper').querySelector('small').textContent+='  /  '+result.mode;
 form.onsubmit=e=>{e.preventDefault();if(input.value.trim())ask({id,question:input.value.trim()})};
}
async function ask(request){
 dialog('Listening…','Tracing the signal.');
 const ticket=revision;
 try{
  const response=await fetch('/echo',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({code,key,x,z,yaw,ask:request})});
  const result=await response.json();
  if(ticket!==revision)return;
  if(response.ok)talk(request.id,result);else dialog('Signal lost',String(result));
 }catch{if(ticket===revision)dialog('Signal lost','Check the host connection and try again.')}
}
$('echo').onclick=()=>talk(-1);

function close(){revision++;window.speechSynthesis?.cancel(); $('panel').hidden=true }
function dialog(title,text,options=[]){
 revision++;window.speechSynthesis?.cancel();keys.clear();joy=[0,0];$('nub').style.transform='';
 const el=$('paper');el.replaceChildren();el.scrollTop=0;
 function node(tag,v){const o=document.createElement(tag);o.textContent=v;el.append(o);return o}
 node('small','LUMA   /   '+code);node('h2',title);node('p',text);if(title!=='Listening…')voiceButton(node,text);
 for(const [label,fn] of options){let b=node('button',label);b.onclick=()=>{close();fn()};b.className='go'}
 node('button','Back to the sea').onclick=close;$('panel').hidden=false;
}
function finale(){
 const [,title,body]=endings(book)[ending];dialog(title,body,[['New expedition',()=>location.href='/?room='+Math.random().toString(36).slice(2,8).toUpperCase()]])
}
function inspect(){
 if(near<0||!playing||!$('panel').hidden)return;
 const id=near,site=sites[id],past=book.find(b=>b.id===id);
 if(id===6&&ending!==null)return finale();
 if(id===6&&book.length<3)return dialog('The lock sleeps','Recover three memories anywhere in Luma. Look for the vertical beams. The garden, gate and a familiar sound can open a third path.',[['Speak with Sol',()=>ask({id,topic:'past'})],['Plot a course',journal]]);
 let choices=id===6?endings(book).map(o=>o[0]):site.slice(5,7);
 dialog(site[3],site[4]+(past?'  •  '+crew[past.by][0]+' chose “'+site[5+past.choice]+'”.':id===6?' Your choice ends the story for everyone in this room.':' Your decision binds the whole crew.'),[['Speak with the witness',()=>ask({id,topic:'past'})],...(past?[]:choices.map((label,choice)=>[label,()=>{target=-1;sync({id,choice})}]))])
}
function journal(){
 if(!$('panel').hidden)return close();
 const options=sites.map(([name,u,v],i)=>[(book.some(b=>b.id===i)?'✓ ':'')+name+'   ·   '+Math.round(Math.hypot(x-u,z-v))+' m',()=>target=i]);
 if(ending!==null)options.unshift(['Read ending',finale]);
 dialog('Dive log','Choose a beacon to track. Three memories wake the Observatory. For another future, listen to the bell, tend the garden and mend the gate. '+book.map(b=>crew[b.by][0]+' chose '+sites[b.id][5+b.choice]+'.').join(' '),options)
}
$('action').onclick=inspect;$('journal').onclick=$('map').onclick=journal;
let busy=false,pending=null;
async function sync(action){
 if(action)pending=action;
 if(busy)return;
 busy=true;const send=pending;pending=null;
 const controller=new AbortController(),timer=setTimeout(()=>controller.abort(),4500);
 try{
 const res=await fetch('/sync',{method:'POST',headers:{'Content-Type':'application/json'},signal:controller.signal,body:JSON.stringify({code,key,avatar:selected,x,z,yaw,action:send})});
 const data=await res.json();if(res.status===410){key='';location.reload();return}if(res.status===503){dialog('Decision paused',String(data));return}if(!res.ok)throw Error(data);
 key=data.key;book=data.book;players=data.players;ending=data.ending;online=true;
 if(!playing){x=data.players.find(v=>v.avatar===selected).x;playing=true;$('pick').hidden=true;$('hud').hidden=false;history.replaceState(null,'','/?room='+code)}
 if(ending!==null&&!endingSeen){endingSeen=true;finale()}
 }catch(e){online=false;$('notice').textContent=e.message;if(playing&&!key)location.reload()}
 finally{busy=false;clearTimeout(timer)}
}
$('enter').onclick=async()=>{
 if(busy)return;code=$('code').value.trim().toUpperCase();
 if(!/^[A-Z0-9]{3,10}$/.test(code)){$('notice').textContent='Use 3–10 letters or numbers for the room.';return}
 $('enter').disabled=true;$('cards').inert=true;await sync();$('enter').disabled=false;$('cards').inert=false
};
setInterval(()=>{if(playing)sync()},110);
onkeydown=e=>{if(!playing||e.target.tagName==='INPUT')return;if(!e.repeat){if(e.code==='KeyM')journal();if(e.code==='KeyE')inspect();if(e.code==='Escape')close()}keys.add(e.code)};
onkeyup=e=>keys.delete(e.code);onblur=()=>{keys.clear();joy=[0,0]};
const stick=$('stick'),world=$('world');
function steer(e){const r=stick.getBoundingClientRect(),a=e.clientX-r.left-56,b=e.clientY-r.top-56,l=Math.max(35,Math.hypot(a,b));joy=[a/l,b/l];$('nub').style.transform='translate('+joy[0]*35+'px,'+joy[1]*35+'px)'}
stick.onpointerdown=e=>{stick.setPointerCapture(e.pointerId);steer(e)};
stick.onpointermove=e=>{if(stick.hasPointerCapture(e.pointerId))steer(e)};
stick.onlostpointercapture=()=>{joy=[0,0];$('nub').style.transform=''};
world.onpointerdown=e=>{if(!playing)return;world.setPointerCapture(e.pointerId);pointer=[e.clientX,e.clientY]};
world.onpointermove=e=>{if(!pointer)return;heading-=(e.clientX-pointer[0])*.007;tilt=Math.max(.1,Math.min(1.15,tilt+(e.clientY-pointer[1])*.005));pointer=[e.clientX,e.clientY]};
world.onlostpointercapture=()=>pointer=null;
const map=$('map').getContext('2d');
function radar(){
 map.clearRect(0,0,300,300);map.save();map.translate(150,150);
 function circle(x,z,r,c){map.fillStyle=c;map.beginPath();map.arc(x,z,r,0,tau);map.fill()}
 circle(0,0,145,'#031824de');map.strokeStyle='#aadacf66';map.lineWidth=2;map.stroke();map.font='bold 14px system-ui';map.textAlign='center';
 sites.forEach(([name,u,v],i)=>{let a=u*1.42,b=v*1.4;circle(a,b,6,i===target?'#ff9b34':book.some(o=>o.id===i)?'#649f98':'#ffe4a7');map.fillStyle='#fff';map.fillText(name,a,b+20)});
 for(const p of players)circle(p.x*1.42,p.z*1.4,7,crew[p.avatar][2]);
 map.translate(x*1.42,z*1.4);map.rotate(-heading);map.fillStyle='white';map.beginPath();map.moveTo(0,-17);map.lineTo(-6,-6);map.lineTo(6,-6);map.fill();map.restore();
}
let last=0,lastHud=-1;
function tick(ms){
 requestAnimationFrame(tick);let t=ms/1000,dt=Math.min(.08,t-last);last=t;level.visible=playing;
 motes.position.y=sin(t*.5)*2;
 if(!playing){
 const w=Math.min(1,camera.aspect/.9),dist=Math.max(7.65,6.5/camera.aspect);
 camera.position.set(0,2.1,dist);camera.lookAt(0, .96,0);
 divers.forEach(({body,move,halo},i)=>{body.visible=true;let active=i===selected;body.position.set((i-1.5)*1.77,.06+.06*sin(t*2+i),active?.55:0);body.rotation.y=sin(t*.8+i)*.35;body.scale.setScalar((active?1:.83)*Math.max(.82,w));halo.visible=active;move(t,0)});
 }else{
 let a=0,b=0;
 if($('panel').hidden){
  a=joy[0]+Number(keys.has('KeyD')||keys.has('ArrowRight'))-Number(keys.has('KeyA')||keys.has('ArrowLeft'));
  b=joy[1]+Number(keys.has('KeyS')||keys.has('ArrowDown'))-Number(keys.has('KeyW')||keys.has('ArrowUp'));
 }
 const l=Math.max(1,Math.hypot(a,b)),dx=(a*cos(heading)+b*sin(heading))/l,dz=(b*cos(heading)-a*sin(heading))/l;
 if(a||b)yaw=Math.atan2(dx,dz);
 x=Math.min(86,Math.max(-86,x+dx*dt*9));z=Math.min(86,Math.max(-86,z+dz*dt*9));
 shoals.forEach((p,i)=>{const a=t*.18+i*2;p.position.set(22*cos(i*1.25)+sin(a)*13,5+sin(t+i)*.55,25*sin(i*1.25)+cos(a)*13);p.rotation.y=a});
 const y=ground(x,z)+1.55;
 camera.position.set(x+9*sin(heading)*cos(tilt),y+1.6+9*sin(tilt),z+9*cos(heading)*cos(tilt));camera.lookAt(x,y+1,z);
 divers.forEach(({body,move,halo,tag},i)=>{
 tag.visible=i!==selected;const p=players.find(o=>o.avatar===i);body.visible=!!p;if(!p)return;
 const local=i===selected,u=local?x:p.x,v=local?z:p.z;
 const speed=local?Math.hypot(dx,dz):Math.min(1,Math.hypot(body.position.x-u,body.position.z-v)*2);
 body.scale.setScalar(1);halo.visible=local;body.position.lerp(new T.Vector3(u,ground(u,v)+1.25+.11*sin(t*2+i),v),local?1:1-Math.exp(-dt*13));body.rotation.y=local?yaw:p.yaw;move(t,speed)
 });
 spirits.forEach((s,i)=>{s.position.y=ground(s.position.x,s.position.z)+1+.2*sin(t+i);s.lookAt(x,s.position.y,z)});
 beacons.forEach((m,i)=>{m.rotation.y=t;m.position.y=ground(m.position.x,m.position.z)+2.5+sin(t*2+i)*.34;m.visible=!book.some(o=>o.id===i)});
 if(t-lastHud>.08){
 lastHud=t;radar();near=sites.findIndex(([,u,v])=>Math.hypot(x-u,z-v)<5.8);
 $('action').hidden=near<0;if(near>=0)$('action').textContent='Explore '+sites[near][0];
 $('identity').textContent=crew[selected][0].toUpperCase()+'  /  '+code+'  •  '+players.length+' online';
 let note=book.length>=3?'Observatory open • Explore or decide':'Follow a beacon • Find 3 memories';
 if(target>=0){const [name,u,v]=sites[target],angle=Math.atan2(u-x,z-v)+heading;note=['↑','↗','→','↘','↓','↙','←','↖'][(8+Math.round(angle*4/PI))%8]+' '+name+' • '+Math.round(Math.hypot(x-u,z-v))+' m'}
 $('mission').textContent=online?book.length+'/6   '+note:'Connection lost • Reconnecting';
 }}
 renderer.render(scene,camera)
}
requestAnimationFrame(tick);
