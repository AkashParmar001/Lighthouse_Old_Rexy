import {FrameClock,mode,rendererType} from './engine/performance.mjs';
import {charts,region,opened,cleared,terminals} from './engine/atlas.mjs';
import {districts} from './engine/districts.mjs';
import {ocean,recorder} from './engine/ocean.mjs';
import {roles} from './specialties.mjs';
import {chamber,sound} from './engine/deep.mjs';
import {available,labels,separate,distance,vaultX} from './engine/vault.mjs';
import {setFootprints,swim,motion,ground,arches,devices,cameraArm} from './engine/physics.mjs';
import {reef} from './engine/reef.mjs';
import {landmark,outfit} from './engine/models.mjs';
import {callSign,places,divers as roster} from './lore.mjs';
import * as T from './node_modules/three/build/three.module.js';
import {crew,sites,endings} from './lore.mjs';
const $=id=>document.getElementById(id),{PI,sin,cos}=Math,tau=2*PI;
const scene=new T.Scene(),camera=new T.PerspectiveCamera(55,1,.1,210);
const params=new URLSearchParams(location.search);
const laptop=params.get('laptop')==='1'||params.get('cpu')==='1';
const canvas=$('world');
const gl=canvas.getContext('webgl2',{antialias:false,powerPreference:'default',alpha:false});
if(!gl){
 document.body.textContent='WebGL 2 is unavailable. Enable hardware acceleration or run node tools/laptop.mjs --cpu.';
 throw Error('WebGL 2 unavailable');
}
const device=rendererType(gl);
const renderer=new T.WebGLRenderer({canvas,context:gl});
const clock=new FrameClock(mode(localStorage.getItem('lumaFPS')));
let high=(localStorage.getItem('lumaDetail')??(device==='CPU'?'light':'high'))==='high';
const selector=$('performanceMode');
selector.value=String(clock.target);$('metrics').textContent=device;
selector.onchange=()=>{
 const target=mode(selector.value);
 localStorage.setItem('lumaFPS',String(target));
 clock.reset(target);resize();
};
function quality(){
 $('detail').textContent=high?'Graphics · High':'Graphics · Light';
 $('detail').setAttribute('aria-pressed',String(high));
}
quality();
$('detail').onclick=()=>{high=!high;localStorage.setItem('lumaDetail',high?'high':'light');quality();clock.reset();resize()};
function resize(){
 camera.aspect=innerWidth/innerHeight;camera.updateProjectionMatrix();
 const limit=device==='CPU'?Math.min(high?1:.8,1080/innerWidth,720/innerHeight):high?(innerWidth<700?1.25:1.65):.85;
 const ratio=Math.min(devicePixelRatio,limit)*clock.scale;
 renderer.setDrawingBufferSize(innerWidth,innerHeight,ratio);
 canvas.style.width=innerWidth+'px';canvas.style.height=innerHeight+'px';
}
function resetTiming(){clock.reset(clock.target,clock.scale)}
document.addEventListener('visibilitychange',resetTiming);
canvas.addEventListener('webglcontextrestored',()=>{resetTiming();resize()});
resize();window.onresize=()=>{clock.reset();resize()};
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
function diver(i,seat=i){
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
 const pen=label.getContext('2d');pen.fillStyle='#001721e6';pen.beginPath();pen.roundRect(0,0,256,64,22);pen.fill();pen.fillStyle=k;pen.font='bold 42px Arial';pen.textAlign='center';pen.fillText(callSign(i,seat),128,48);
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
const level=group(scene);
setFootprints(await (await fetch('/collision.json')).json());
const deep=chamber(level,group,obj);
const terrain=new T.PlaneGeometry(230,230,140,140);terrain.rotateX(-PI/2);
const pos=terrain.attributes.position,shades=[];
for(let i=0;i<pos.count;i++){const x=pos.getX(i),z=pos.getZ(i);pos.setY(i,ground(x,z));const col=new T.Color('#1c727c').lerp(new T.Color('#92c2aa'),.46+.23*sin(x*.31+z*.2)+.18*cos(z*.6)+.1*rand());shades.push(col.r,col.g,col.b)}
terrain.setAttribute('color',new T.Float32BufferAttribute(shades,3));terrain.computeVertexNormals();const sand=new T.MeshStandardMaterial({vertexColors:true});
level.add(new T.Mesh(terrain,sand));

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
for(const [cx,cz,turn] of arches){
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
const animateReef=reef(level,scenery,group,obj);
const bodyMotion=motion();
let arm=1,nearDevice=-1,vertical=0;
// Batch static scenery into one draw call per material and geometry.
scenery.updateMatrixWorld(true);
const water=ocean(scene,level,sand,group,obj,scenery,divers);
const batches=new Map();
scenery.traverse(m=>{if(!m.isMesh)return;const id=m.geometry.id+':'+m.material.id;if(!batches.has(id))batches.set(id,[]);batches.get(id).push(m)});
for(const items of batches.values()){let m=new T.InstancedMesh(items[0].geometry,items[0].material,items.length);items.forEach((o,i)=>m.setMatrixAt(i,o.matrixWorld));level.add(m)}level.remove(scenery);
const points=new T.BufferGeometry();points.setAttribute('position',new T.Float32BufferAttribute(Array.from({length:7200},(_,i)=>i%3===1?rand()*24:rand()*170-85),3));
const motes=new T.Points(points,new T.PointsMaterial({color:0xabfff9,size:.106,transparent:true,opacity:.76}));scene.add(motes);
let mySeat=-1,selected=0,key='',code='',book=[],ending=null,players=[],x=0,z=21,yaw=PI,heading=0,tilt=.39,near=-1,target=-1,online=true,playing=false,endingSeen=false;
function storyTitle(){
 const mystery=$('story').value==='case';
 $('heading').querySelector('h1').textContent=mystery?'The Last Expedition':'The Thirteenth Hour';
 $('heading').querySelector('p').textContent=mystery?'Fifteen clues. One survivor. Who returned from Nereus? Select size 1 for a solo investigation.':'Inez vanished when the city sank. Twelve years later, her signal has returned. Choose your diver and follow it into the deep.';
}
$('story').onchange=storyTitle;
if(new URLSearchParams(location.search).get('case')==='1'){
 $('story').value='case';$('code').value=laptop?'SOLO':'NEREUS';storyTitle();
}
const room=new URLSearchParams(location.search).get('room');
if(room&&/^[A-Z0-9]{3,10}$/.test(room))$('code').value=room;
let specialty=0,taken=[],full=false;
function optionsFor(i){return [i,i+4,i+8].filter(id=>!taken.includes(id))}
function showSkill(){
 $('quote').textContent=full?'Room full. Try another code.':taken.includes(specialty)?'Choose another available role.':roles[specialty][2];
 $('enter').disabled=full||taken.includes(specialty);
}
function select(i,manual=true){
 selected=i;
 const picker=$('specialty');
 const available=optionsFor(i);
 if(manual&&!available.includes(specialty))specialty=available[0]??i;
 picker.replaceChildren();
 for(const id of [i,i+4,i+8]){
  const [role,ability]=roles[id];
  const option=new Option(role+' • '+(taken.includes(id)?'Taken':ability),String(id));
  option.disabled=taken.includes(id);
  picker.add(option);
 }
 picker.value=String(specialty);
 picker.disabled=full||!available.length;
 [...$('cards').children].forEach((b,k)=>{
  const open=full?0:optionsFor(k).length;
  b.disabled=!open;b.classList.toggle('chosen',i===k);
  b.querySelector('span').textContent=open?open+' available':'Full';
 });
 showSkill();
}
$('specialty').onchange=()=>{specialty=Number($('specialty').value);showSkill()};
crew.forEach(([name,,color],i)=>{
 const b=document.createElement('button');b.innerHTML=name+'<i>'+roles[i][0]+' + 2</i><span>…</span>';b.style.color=color;
 b.onclick=()=>{$('notice').textContent='';select(i)};$('cards').append(b);
});select(0);
const initialCapacity=laptop?1:12;
for(let n=1;n<=12;n++)$('size').add(new Option(String(n),String(n),n===initialCapacity,n===initialCapacity));
let poll=0;
async function refreshRoles(){
 if(playing||busy)return;
 const ticket=++poll,roomCode=$('code').value.trim().toUpperCase();
 if(!/^[A-Z0-9]{3,10}$/.test(roomCode))return;
 try{
  const response=await fetch('/roles?code='+roomCode+'&size='+$('size').value);
  if(!response.ok)throw Error();
  const {capacity,used,investigation,taken:occupied}=await response.json();
  if(ticket!==poll||playing||busy)return;
  $('size').value=capacity;
  $('size').disabled=used>0||investigation;
  $('story').disabled=used>0||investigation;
  if(used||investigation){$('story').value=investigation?'case':'classic';storyTitle()}
  taken=occupied;full=used>=capacity;
  $('count').textContent=full?'Room full':used+' / '+capacity+' joined';
  if(document.activeElement!==$('specialty')||taken.includes(specialty)||full)select(selected,false);
  else showSkill();
 }catch{if(ticket===poll)$('count').textContent='Reconnecting…'}
}
$('size').onchange=refreshRoles;
$('code').oninput=()=>{$('notice').textContent='';$('size').disabled=false;refreshRoles()};
setInterval(refreshRoles,1500);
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
 if(Number.isInteger(result?.evidenceTarget))options.push(['Track evidence',()=>track(result.evidenceTarget)]);
 if(result?.target>=0)options.push(['Track '+sites[result.target][0],()=>target=result.target]);
 for(const [label,topic] of [['Where next?','route'],['My role','skill'],['Crew','team'],['Hint','hint'],['Signals','puzzle'],['Supplies','air'],['Recall','memory'],['Tell me about Sol and Inez','love'],['What happened here?','past'],['Can we grow a bridge?','bridge']]){
  options.push([label,()=>ask({id,topic})]);
 }
 dialog(result?.name||'ECHO',result?.text||'Ask about your role, crew, gear, vault, history or the hidden ending. Choose Signals for a team puzzle.',options);
 const form=document.createElement('form'),input=document.createElement('input'),send=document.createElement('button');
 input.maxLength=120;input.placeholder='Ask a question…';input.setAttribute('aria-label','Question');
 send.textContent='Ask'+(result?' again':' ECHO');send.style.width='100%';
 form.append(input,send);$('paper').insertBefore(form,$('paper').querySelector('.go'));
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
let state={},watching=false,cam='auto',lastFrame=0,following=null,transmitting=false;
const overhead=new T.OrthographicCamera(-110,110,110,-110,.1,230);
overhead.position.set(0,170,0);overhead.up.set(0,0,-1);overhead.lookAt(0,0,0);
const markers=Array.from({length:12},(_,i)=>{
 const pin=obj(level,'ball','!'+crew[i%4][2],0,25,0,2);
 pin.visible=false;
 return pin;
});
let toastUntil=0,routeVault=false;
function tip(text){
 $('tip').textContent=text;$('tip').hidden=false;toastUntil=performance.now()+2600;
}
function gear(op){if(!watching&&playing&&$('panel').hidden)sync({gear:op})}
$('lamp').onclick=()=>gear('torch');
// Optional offline score. No network request for audio on hosts without the WAV.
let score=null,trackIndex=-1;
function updateScore(index){
 if(!score||!Number.isFinite(score.duration)||score.duration<49.9)return;
 if(index!==trackIndex||score.currentTime>=(index+1)*10-.08){
  trackIndex=index;score.currentTime=index*10;
 }
}
function playScore(){
 if(!document.querySelector('meta[name=luma-score]')||$('story').value!=='case')return;
 if(!score){
  score=new Audio('/score.wav');score.volume=.2;score.loop=true;
  score.ontimeupdate=()=>updateScore(localChart);
 }
 score.play().catch(()=>{});
}
$('audio').onclick=()=>{
 const enabled=sound(true);
 $('audio').textContent=enabled?'Sound':'Muted';
 if(enabled)playScore();else score?.pause();
};
$('vault').onclick=()=>{
 routeVault=!routeVault;
 $('vault').classList.toggle('go',routeVault);
 if(routeVault)aim();
};
function aim(){
 const v=state.vault;
 if(!v)return;
 const held=v.core.owner===mySeat;
 const tx=held||v.open?vaultX:v.core.x,tz=v.open?43:held?v.broken?37:32:v.core.z;
 heading=Math.atan2(x-tx,z-tz);tilt=.28;yaw=Math.atan2(tx-x,tz-z);
}
function equipment(ms){
 const me=players.find(a=>a.seat===mySeat);
 if(!me||!state.vault)return;
 const v=state.vault;
 const ops=available(v,me);
 if(players.some(a=>a.seat!==mySeat&&distance(me,a.x,a.z,a.lift)<3))ops.push('air');
 if($('gear').dataset.ops!==ops.join()){
  $('gear').dataset.ops=ops.join();$('gear').replaceChildren();
  for(const op of ops){
   const button=document.createElement('button');button.textContent=labels[op];
   button.id='use-'+op;button.onclick=()=>gear(op);
   if(op!=='drop'&&op!=='air')button.className='go';
   $('gear').append(button);
  }
 }
 $('lamp').classList.toggle('go',!!me.torch);
 $('air').textContent='O₂ '+Math.ceil(me.air??100)+'%'+(me.tank?' • Rebreather':'')+(me.air<25?' • Rise to refill':'');
 $('air').style.color=me.air<25?'#ff9460':'#9af2da';
 if(ms>toastUntil)$('tip').hidden=true;
 if(routeVault){
  const carrying=v.core.owner===mySeat;
  $('mission').textContent=me.tank?'Vault complete':v.open?'Follow the ray • Fit air tank':!carrying?'Recover the blue core':!v.broken?'Throw at the crate':!me.torch?'Light your torch':'Take the core to the door';
 }
}
function mission(){
 const m=state.mission,relay=state.relay,me=players.find(p=>p.seat===mySeat);
 const buttons=[['Track '+sites[m.target]?.[0],()=>target=m.target]];
 if(ending!==null)return finale();
 const detail=(relay?.tasks||[]).map(task=>{
  const a=players.find(p=>p.seat===task.seat);
  return (a?callSign(a.avatar,a.seat):'Away')+' at '+sites[task.id][0]+(task.ready?' ✓':'');
 }).join(' • ');
 const nextDevice=devices.findIndex((_,i)=>!state.devices?.includes(i));
 if(nextDevice>=0)buttons.push(['Locate '+devices[nextDevice].name,()=>target=sites.length+nextDevice]);
 if(relay&&!relay.solved)buttons.unshift([(m.assigned?'':'Support • ')+m.ability,()=>sync({skill:true})]);
 if(relay?.solved&&book.length>=3&&!state.song){
  for(const b of book.slice(0,3).sort((a,b)=>a.id-b.id))
   buttons.push(['Play '+sites[b.id][0],()=>sync({note:b.id})]);
 }
 const hint=relay?.solved?'The recording whispers, “Our first three memories are the notes. Play them at the Observatory in the order we found them.” '+(state.song?'Wedding melody recovered.':state.notes+'/3 notes.'):
  relay?'Activate your ability at the assigned landmark. Paired divers must signal before time runs out. Other crew can support from any recovered beacon.':'Recover a memory to wake a relay.';
 dialog(m.role+' • '+m.ability,m.text+'. '+detail+' '+hint+' Inventory · '+(me.bag.join(', ')||'Empty'),buttons);
}
$('quest').onclick=mission;
function finale(){
 const [,title,body]=endings(book)[ending];dialog(title,body+(state.song?' As the last note fades, the music box opens. Inside, two rings turn together for the first time in twelve years.':''),[['New expedition',()=>location.href='/?room='+Math.random().toString(36).slice(2,8).toUpperCase()]])
}
let tracking=-1,caseNear=-1;
const lights=[];
let animateDistricts,localChart=0;
const portHere=c=>terminals({x,z,lift:bodyMotion.lift},c.markers,c.found);
const artifacts=['Brass ticket','Glass heartbeat','Rain cylinder','Split antenna','Seat six key'];
function sideRoutes(c,k,options){
 if(watching||k<0)return;
 if(cleared(c.found,k)&&!c.relics.includes(k))options.push(['Salvage '+artifacts[k],()=>sync({salvage:true})]);
 if([1,2].includes(k)&&[1,2].every(i=>c.relics.includes(i)))options.push(['Hidden conduit to '+charts[3-k].name,()=>sync({travel:3-k})]);
}
function chart(k){
 const c=state.investigation,h=charts[k],done=cleared(c.found,k);
 if(!opened(c.found,k))return atlas();
 const options=h.sites.map((i,j)=>{
  const m=c.markers[i];
  return [(c.found.includes(i)?'✓ ':m.prompt?'? ':'')+(i+1)+' • '+m.area+(j?'':' • Transit')+' · '+Math.round(Math.hypot(x-m.x,z-m.z))+' m',()=>m.title?evidence(i):track(i)];
 });
 if(!watching&&portHere(c)===k)for(const j of h.links)if(opened(c.found,j))options.push(['Ride to '+charts[j].name,()=>sync({travel:j})]);
 sideRoutes(c,k,options);
 options.push(['All districts',atlas]);
 dialog(h.name,done?h.report:h.log,options);
 drawChart(k);
}
function drawChart(k){
 const c=state.investigation,el=document.createElement('canvas');
 el.width=900;el.height=440;el.style.cssText='width:100%;border-radius:14px;margin:8px auto';
 $('paper').querySelector('p').after(el);
 const g=el.getContext('2d');
 g.fillStyle='#031a2a';g.fillRect(0,0,900,440);
 g.strokeStyle='#133749';g.lineWidth=1;
 for(let i=0;i<900;i+=40){g.beginPath();g.moveTo(i,0);g.lineTo(i,440);g.moveTo(0,i);g.lineTo(900,i);g.stroke()}
 const point=(a,b,r,color,label)=>{
  g.fillStyle=color;g.beginPath();g.arc(a,b,r,0,tau);g.fill();
  g.font='bold 23px system-ui';g.textAlign='center';g.fillText(label,Math.max(126,Math.min(774,a)),b+38);
 };
 const line=(a,b,u,v,color)=>{g.strokeStyle=color;g.lineWidth=4;g.beginPath();g.moveTo(a,b);g.lineTo(u,v);g.stroke()};
 if(k<0){
  const xy=[[450,350],[155,231],[745,231],[450,148],[450,39]];
  charts.forEach((h,i)=>h.links.forEach(j=>{if(j>i)line(...xy[i],...xy[j],opened(c.found,j)?'#579791':'#294254')}));
  charts.forEach((h,i)=>point(...xy[i],14,opened(c.found,i)?h.color:'#8095aa',(cleared(c.found,i)?'✓ ':'')+h.name));
 }else{
  const h=charts[k],ms=h.sites.map(i=>c.markers[i]);
  const bounds=key=>[Math.min(...ms.map(m=>m[key])),Math.max(...ms.map(m=>m[key]))];
  const [a,b]=bounds('x'),[u,v]=bounds('z'),scale=Math.min(600/(b-a),280/(v-u));
  const loc=m=>[450+(m.x-(a+b)/2)*scale,200+(m.z-(u+v)/2)*scale];
  for(const m of ms.slice(1))line(...loc(ms[0]),...loc(m),'#326271');
  ms.forEach((m,j)=>point(...loc(m),12,h.color,(h.sites[j]+1)+' '+m.area));
  const [px,pz]=loc({x,z});
  if(!watching&&px>0&&px<900&&pz>0&&pz<440)point(px,pz,9,'white','');
 }
}
function atlas(){
 const c=state.investigation,from=portHere(c);
 const options=[];
 if(c.ending)options.push(['Final transmission',transmission]);
 sideRoutes(c,from,options);
 options.push(['Artifacts • '+c.relics.length+'/5',()=>dialog('Lost property',artifacts.map((name,i)=>c.relics.includes(i)?'✓ '+name:'Search '+charts[i].name).join(' • ')+'. Salvage at verified sites after clearing a district. Collect both branch artifacts to open the hidden conduit. '+(c.relics.length===5?'Achievement • Deep collector':''),[['Atlas',atlas]])]);
 if(!watching&&from>=0)for(const j of charts[from].links)if(opened(c.found,j))options.push(['Ride to '+charts[j].name,()=>sync({travel:j})]);
 charts.forEach((h,k)=>{
  const open=opened(c.found,k);
  const needs=h.needs.filter(j=>!cleared(c.found,j)).map(j=>charts[j].name);
  options.push([h.name+' • '+(open?h.sites.filter(i=>c.found.includes(i)).length+'/3':'Requires '+needs.join(' + ')),()=>open?chart(k):chart(needs.length?charts.findIndex(a=>a.name===needs[0]):0)]);
 });
 dialog('Nereus • '+c.found.length+'/15',from>=0?'Transit buoy online at '+charts[from].name+'. Complete all three records to power the next links.':'Swim to a transit buoy or any verified record to ride an open link. White dots show your position on local charts.',options);
 drawChart(-1);
}
function dossier(){atlas()}
function track(i){tracking=i;target=-1;routeVault=false;tip('Tracking '+state.investigation.markers[i].area)}
function transmission(){
 const c=state.investigation;
 const options=[];
 if(!c.epilogue&&c.repairs.length<c.needed){
  if(state.repair&&!watching)options.push(['Repair as '+roles[mySeat][0],()=>{
   const r=state.repair;
   dialog('Transmission relay',r.prompt,r.options.map((label,repair)=>[label,()=>sync({repair})]));
  }]);
  options.push(['Inspect evidence',atlas]);
  return dialog('Relay offline • '+c.repairs.length+'/'+c.needed,charts[4].report+' Restore '+c.needed+' different role contacts. '+(c.repairs.includes(mySeat)?'Your contact is live. Another diver must restore the second.':''),options);
 }
 if(!c.epilogue&&!watching)for(const [i,label] of ['Broadcast the evidence','Flood the archive'].entries()){
  options.push([label,()=>dialog(label,'The first confirmed choice ends the case for everyone in this room.',[['Confirm for the crew',()=>sync({resolve:i})],['Reconsider',transmission]])]);
 }
 options.push(['Review evidence',atlas]);
 if(c.epilogue)options.push(['New case',()=>location.href='/?case=1&room='+Math.random().toString(36).slice(2,8).toUpperCase()]);
 dialog(c.epilogue?'Expedition complete':'Final transmission',c.epilogue?c.epilogue+' • 15 records recovered in '+Math.floor(c.seconds/60)+'m '+c.seconds%60+'s':charts[4].report+' '+c.ending,options);
}
function evidence(i){
 const c=state.investigation,m=c.markers[i];
 const nearby=Math.hypot(x-m.x,z-m.z,bodyMotion.lift)<=5;
 const answers=m.prompt&&!watching&&nearby?m.choices.map((label,answer)=>[label,()=>sync({evidence:i,answer})]):[];
 if(!nearby&&!watching)answers.push(['Track site',()=>track(i)]);
 answers.push(['Local chart',()=>chart(region(i))],['All districts',atlas]);
 dialog(m.title||m.area,m.title?m.text+' '+(m.prompt||m.question):'Switch on your torch. Keep '+c.needed+' light(s) within five metres for three seconds.',answers);
}
$('casebook').onclick=dossier;
function inspect(){
 if(caseNear>=0&&playing&&!watching&&$('panel').hidden)return evidence(caseNear);
 if(nearDevice>=0&&playing&&$('panel').hidden&&!watching){
  const device=nearDevice;
  if(state.devices?.includes(device))return dialog(devices[device].name,device?'The current is flowing. Follow the bubbles.':'Your crew already carries the tide key.');
  return dialog(devices[device].name,device?'Fit the tide key to direct a current through the reef.':'A brass key stamped with two spirals sits beneath the clasp. It fits both turbines east and west of the arrival point.',[[device?'Start turbine':'Recover tide key',()=>sync({device})]]);
 }
 if(near<0||!playing||!$('panel').hidden)return;
 const id=near,site=sites[id],past=book.find(b=>b.id===id);
 if(id===6&&state.investigation)return state.investigation.ending?transmission():dossier();
 if(id===6&&ending!==null)return finale();
 if(id===6&&book.length<3)return dialog('The lock sleeps','Recover three memories anywhere in Luma. Look for the vertical beams. The garden, gate and a familiar sound can open a third path.',[['Speak with Sol',()=>ask({id,topic:'past'})],['Plot a course',journal]]);
 let choices=id===6?endings(book).map(o=>o[0]):site.slice(5,7);
 dialog(site[3],site[4]+(past?'  •  '+callSign(past.by,past.seat)+' chose “'+site[5+past.choice]+'”.':id===6?' Your choice ends the story for everyone in this room.':' Your decision binds the whole crew.'),[['Speak with the witness',()=>ask({id,topic:'past'})],...(past?[]:choices.map((label,choice)=>[label,()=>{target=-1;sync({id,choice})}]))])
}
function journal(){
 if(state.investigation)return atlas();
 tracking=-1;
 if(!$('panel').hidden)return close();
 const options=sites.map(([name,u,v],i)=>[(book.some(b=>b.id===i)?'✓ ':'')+name+'   ·   '+Math.round(Math.hypot(x-u,z-v))+' m',()=>target=i]);
 if(state.investigation)options.unshift(['Nereus case file',dossier]);
 if(ending!==null)options.unshift(['Read ending',finale]);
 if(!watching)options.push(['Inventory and relay',mission]);
 dialog('Dive log','Choose a beacon to track. Three memories wake the Observatory. For another future, listen to the bell, tend the garden and mend the gate. '+book.map(b=>callSign(b.by,b.seat)+' chose '+sites[b.id][5+b.choice]+'.').join(' '),options)
}
$('action').onclick=inspect;$('journal').onclick=$('map').onclick=journal;
function receive(data){
 const previous=state.investigation;
 state=data;book=data.book;players=data.players;ending=data.ending;online=true;
 const c=data.investigation;
 if(c){
  $('casebook').hidden=false;
  $('casebook').textContent='Case '+c.found.length+'/15';
  if(!previous){
   animateDistricts=districts(level,group,obj);
   $('journal').textContent='Atlas · M';
   c.markers.forEach((m,i)=>{
    const root=group(level,m.x,ground(m.x,m.z),m.z);
    obj(root,'ring','!#55ffe3',0,.45,0,3.8).rotation.x=PI/2;
    obj(root,'tube','!#ffe19d',0,2,0,.045,1.12,.045);
    recorder(root,i,obj);
    lights.push(root);
   });
   if(!c.ending&&!watching){
    if(!laptop)$('world').animate([{opacity:.12,transform:'scale(1.09)'},{opacity:1,transform:'scale(1)'}],{duration:1700});
    dialog('The Last Expedition',roles[data.seat]?.[0]+' • '+['You charted the rescue boat’s last course. It crossed its own wake twice.','Your father brought back a brass ticket from this wreck. It was still warm.','You keep the original crew log. Its last page was cut out.','You guarded the sealed pier. Someone walked off the boat after it was empty.'][data.seat%4]+' '+c.intro+' Light '+c.needed+' torch(es) within 5 m of the first marker for three seconds.',[['Start at Lantern Harbour',()=>chart(0)],['All districts',atlas]]);}
  }
  for(const [i,m] of c.markers.entries())lights[i].visible=!m.locked;
  if(c.ending&&(!previous?.ending||c.epilogue!==previous?.epilogue||c.repairs.length!==previous?.repairs.length))transmission();
  else if(previous&&c.found.length>previous.found.length){
   const id=c.found.at(-1);
   if(tracking===id)tracking=-1;
   if(cleared(c.found,region(id))&&$('panel').hidden){
    const k=region(id);
    if(high&&(k===1||k===2))$('world').animate([{filter:'hue-rotate(80deg)'},{filter:'none'}],{duration:900});
    chart(k);
   }
   else if(watching||caseNear===id)evidence(id);
   else tip('Verified • '+c.markers[id].title);
  }else if(previous&&caseNear>=0&&c.markers[caseNear].prompt&&!previous.markers[caseNear].prompt&&$('panel').hidden)evidence(caseNear);
 }
 for(const p of players){
  if(divers[p.seat])continue;
  const extra=diver(p.avatar,p.seat);
  divers[p.seat]=extra;
  const model=roster[p.avatar].model;
  if(model)outfit(extra,model).catch(console.error);
 }
}
function broadcast(){
 if(playing||busy)return;
 code=$('code').value.trim().toUpperCase();
 if(!/^[A-Z0-9]{3,10}$/.test(code)){$('notice').textContent='Enter a valid room code';return}
 watching=playing=true;online=false;
 $('pick').hidden=true;$('hud').hidden=false;$('booth').hidden=false;
 document.body.classList.add('cast');
 history.replaceState(null,'','/?room='+code+'&watch=1');
 const stream=new EventSource('/watch?code='+code);
 stream.onmessage=e=>{receive(JSON.parse(e.data));lastFrame=performance.now()};
 stream.onerror=()=>online=false;
 $('tuneIn').onclick=()=>{if(!transmitting)cam='feed'};
 fetch('/producer').then(r=>r.json()).then(host=>{
  $('onAir').hidden=!host;
  if(!host)cam='feed';
 }).catch(()=>{});
 $('onAir').onclick=()=>{
  transmitting=!transmitting;
  if(cam==='feed')cam='auto';
  $('onAir').textContent=transmitting?'Stop live':'Go live';
 };
 let sending=false;
 setInterval(async()=>{
  if(!transmitting||sending||!online)return;
  sending=true;
  try{await fetch('/camera',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({code,x,z,lift:bodyMotion.lift,yaw:heading,tilt,wide:cam==='wide'})})}
  catch{online=false}finally{sending=false}
 },130);
 $('autoCam').onclick=()=>cam='auto';
 $('freeCam').onclick=()=>cam='free';
 $('wideCam').onclick=()=>cam='wide';
 $('leave').onclick=()=>location.href='/?room='+code;
 $('map').onclick=()=>cam=cam==='wide'?'auto':'wide';
}
$('watch').onclick=broadcast;
function scoreboard(ms){
 online=ms-lastFrame<3500&&lastFrame>0;
 $('tuneIn').classList.toggle('go',cam==='feed'&&!!state.view);
 $('onAir').classList.toggle('go',transmitting);
 $('identity').textContent=code+' • '+(online?'LIVE':'Waiting')+' • '+players.length+' divers';
 $('mission').textContent=ending!==null?endings(book)[ending][1]:book.length+'/6 memories • '+(state.relay?.solved?'Relay restored':'Guidance '+(state.level||0))+' • '+(state.live?'Serverpod':'LAN');
 if(state.investigation)$('mission').textContent='Nereus • '+state.investigation.found.length+'/15 verified';
 const container=$('roster');
 const active=new Set();
 for(const p of players){
  const id='seat'+p.seat;active.add(id);
  let b=$(id);
  if(!b){b=document.createElement('button');b.id=id;b.onclick=()=>cam=p.seat;container.append(b)}
  b.classList.toggle('active',following===p.seat);
  const task=state.relay?.tasks.find(t=>t.seat===p.seat);
  b.style.color=crew[p.avatar][2];
  b.textContent=callSign(p.avatar,p.seat)+' • '+roles[p.seat][0]+'  ('+Math.round(p.x)+', '+Math.round(p.z)+')\n'+
   (p.bag.join(' · ')||'No items')+(task?'\n'+sites[task.id][0]+(task.ready?' ✓':' …'):'');
 }
 for(const b of [...container.children])if(!active.has(b.id))b.remove();
 $('feed').textContent=(state.log||[]).slice(-6).reverse().map(e=>e.text).join('\n');
}
let busy=false,pending=null;
async function sync(action){
 if(action)pending=action;
 if(busy)return;
 busy=true;const send=pending;pending=null;
 const controller=new AbortController(),timer=setTimeout(()=>controller.abort(),4500);
 try{
 const res=await fetch('/sync',{method:'POST',headers:{'Content-Type':'application/json'},signal:controller.signal,body:JSON.stringify({code,key,resume:!playing,lift:bodyMotion.lift,avatar:selected,specialty,investigation:$('story').value==='case',size:Number($('size').value),x,z,yaw,action:send})});
 const data=await res.json();if(res.status===410){sessionStorage.removeItem('dive:'+code);key='';location.reload();return}if(res.status===503){online=false;if(!playing)$('notice').textContent=data;else if(send)dialog('Decision paused',String(data));return}if(!res.ok)throw Error(data);
 key=data.key;receive(data);
 if(data.notice)tip(data.notice);
 if(send?.repair!==undefined&&data.notice?.startsWith('Circuit'))transmission();
 if(send?.salvage)atlas();
 if(send?.evidence!==undefined&&data.notice?.startsWith('That conclusion'))tracking=send.evidence;
 if(send?.travel!==undefined&&data.notice?.startsWith('Arrived')){
  tracking=-1;bodyMotion.vy=bodyMotion.lift=0;keys.clear();
  if(!laptop)$('world').animate([{filter:'brightness(2) blur(6px)'},{filter:'none'}],{duration:720});
  setTimeout(()=>chart(send.travel),0);
 }
 if(!playing)sessionStorage.setItem('dive:'+code,key);
 if(playing){
  const me=players.find(p=>p.seat===mySeat);
  if(me&&Math.hypot(me.x-x,me.z-z)>2.6){x=me.x;z=me.z;bodyMotion.vx=bodyMotion.vz=0}
  if(me&&Math.abs((me.lift||0)-bodyMotion.lift)>1.5)bodyMotion.lift=me.lift||0;
 }
 if(data.message){
  if(send?.device!==undefined)target=-1;
  dialog(send?.device!==undefined?'Tideworks':'Relay',data.message,[['Mission',mission]]);
 }
 if(state.level>=3&&target<0&&state.ending===null)target=state.mission.target;
 mySeat=data.seat;selected=mySeat%4;if(!playing){const me=players.find(p=>p.seat===mySeat);({x,z}=me);bodyMotion.lift=me.lift||0;playing=true;$('pick').hidden=true;$('hud').hidden=false;history.replaceState(null,'','/?room='+code)}
 if(ending!==null&&!endingSeen){endingSeen=true;finale()}
 }catch(e){online=false;$('notice').textContent=e.message;if(playing&&!key)location.reload()}
 finally{busy=false;clearTimeout(timer)}
}
$('enter').onclick=async()=>{
 sound();playScore();
 if(busy)return;code=$('code').value.trim().toUpperCase();
 if(!/^[A-Z0-9]{3,10}$/.test(code)){$('notice').textContent='Use 3–10 letters or numbers for the room.';return}
 ++poll;$('bottom').inert=true;
 await sync();$('bottom').inert=false;
 if(!playing)refreshRoles();
};
refreshRoles();
if(new URLSearchParams(location.search).get('watch')==='1')broadcast();
else if(room&&sessionStorage.getItem('dive:'+room)){
 code=room;key=sessionStorage.getItem('dive:'+room);sync();
}
setInterval(()=>{if(playing&&!watching)sync()},110);
onkeydown=e=>{if(!playing||e.target.tagName==='INPUT')return;if(e.code==='Space'&&$('panel').hidden)e.preventDefault();if(watching){keys.add(e.code);return}if(!e.repeat&&$('panel').hidden){
  if(e.code==='KeyF')gear('torch');
  if(e.code==='KeyV')$('vault').click();
  if(e.code==='KeyG')$('gear').firstElementChild?.click();
  if(e.code==='KeyQ')$('use-drop')?.click();
 }
 if(!e.repeat){if(e.code==='KeyM')journal();if(e.code==='KeyE')inspect();if(e.code==='Escape')close()}keys.add(e.code)};
onkeyup=e=>keys.delete(e.code);onblur=()=>{keys.clear();joy=[0,0];vertical=0;pointer=null;$('nub').style.transform=''};
for(const [name,value] of [['rise',1],['dive',-1]]){
 const button=$(name);
 button.onpointerdown=e=>{button.setPointerCapture(e.pointerId);vertical=value};
 button.onlostpointercapture=()=>{if(vertical===value)vertical=0};
}
const stick=$('stick'),world=$('world');
function steer(e){const r=stick.getBoundingClientRect(),a=e.clientX-r.left-r.width/2,b=e.clientY-r.top-r.height/2,l=Math.max(35,Math.hypot(a,b));joy=[a/l,b/l];$('nub').style.transform='translate('+joy[0]*35+'px,'+joy[1]*35+'px)'}
stick.onpointerdown=e=>{stick.setPointerCapture(e.pointerId);steer(e)};
stick.onpointermove=e=>{if(stick.hasPointerCapture(e.pointerId))steer(e)};
stick.onlostpointercapture=()=>{joy=[0,0];$('nub').style.transform=''};
world.onpointerdown=e=>{if(!playing||pointer||!$('panel').hidden)return;world.setPointerCapture(e.pointerId);pointer=[e.clientX,e.clientY,e.pointerId]};
world.onpointermove=e=>{if(pointer?.[2]!==e.pointerId)return;heading-=(e.clientX-pointer[0])*.007;tilt=Math.max(.1,Math.min(1.15,tilt+(e.clientY-pointer[1])*.005));pointer=[e.clientX,e.clientY,e.pointerId]};
world.onlostpointercapture=e=>{if(pointer?.[2]===e.pointerId)pointer=null};
const map=$('map').getContext('2d');
function radar(){
 map.clearRect(0,0,300,300);map.save();map.translate(150,150);
 function circle(x,z,r,c){map.fillStyle=c;map.beginPath();map.arc(x,z,r,0,tau);map.fill()}
 circle(0,0,145,'#031824de');map.strokeStyle='#aadacf66';map.lineWidth=2;map.stroke();map.font='bold 14px system-ui';map.textAlign='center';
 if(!state.investigation)sites.forEach(([name,u,v],i)=>{let a=u*1.42,b=v*1.4;circle(a,b,6,i===target?'#ff9b34':book.some(o=>o.id===i)?'#649f98':'#ffe4a7');map.fillStyle='#fff';map.fillText(name,a,b+20)});
 if(state.investigation){
  for(const [k,h] of charts.entries()){
   for(const j of h.links)if(j>k){
    map.strokeStyle=opened(state.investigation.found,j)?h.color:'#365061';
    map.beginPath();map.moveTo(h.x*1.42,h.z*1.4);map.lineTo(charts[j].x*1.42,charts[j].z*1.4);map.stroke();
   }
  }
  map.font='bold 12px system-ui';
  state.investigation.markers.forEach((m,i)=>{
   const a=m.x*1.42,b=m.z*1.4;
   circle(a,b,9,m.locked?'#506473':i===tracking?'#ffad48':state.investigation.found.includes(i)?'#528784':charts[region(i)].color);
   map.fillStyle='#062733';map.fillText(i+1,a,b+4);
  });
 }
 circle(vaultX*1.42,37*1.4,5,'#68ffff');
 devices.forEach((d,i)=>circle(d.x*1.42,d.z*1.4,4,state.devices?.includes(i)?'#4be7b1':i?'#98f6ff':'#ffc242'));
 for(const p of players)circle(p.x*1.42,p.z*1.4,7,crew[p.avatar][2]);
 if(watching){map.restore();return}
 map.translate(x*1.42,z*1.4);map.rotate(-heading);map.fillStyle='white';map.beginPath();map.moveTo(0,-17);map.lineTo(-6,-6);map.lineTo(6,-6);map.fill();map.restore();
}
let lastHud=-1;
function tick(ms){
 requestAnimationFrame(tick);
 if(document.hidden||gl.isContextLost())return;
 const dt=clock.step(ms);
 if(dt===null)return;
 if(clock.resized)resize();
 if(clock.sampled)$('metrics').textContent=device+' · '+clock.fps+' FPS · '+Math.round(clock.scale*100)+'%';
 const t=ms/1000;level.visible=playing;
 motes.position.y=sin(t*.5)*2;
 if(!playing){
 const w=Math.min(1,camera.aspect/.9),dist=Math.max(8.35,6.5/camera.aspect);
 camera.position.set(0,2.1,dist);camera.lookAt(0, .76,0);
 divers.forEach(({body,move,halo},i)=>{body.visible=true;let active=i===selected;body.position.set((i-1.5)*1.77,.06+.06*sin(t*2+i),active?.55:0);body.rotation.y=sin(t*.8+i)*.35;body.scale.setScalar((active?1:.83)*Math.max(.82,w));halo.visible=active;move(t,0)});
 }else{
 let a=0,b=0;
 if($('panel').hidden&&(!watching||cam==='free')){
  a=joy[0]+Number(keys.has('KeyD')||keys.has('ArrowRight'))-Number(keys.has('KeyA')||keys.has('ArrowLeft'));
  b=joy[1]+Number(keys.has('KeyS')||keys.has('ArrowDown'))-Number(keys.has('KeyW')||keys.has('ArrowUp'));
 }
 const l=Math.max(1,Math.hypot(a,b)),dx=(a*cos(heading)+b*sin(heading))/l,dz=(b*cos(heading)-a*sin(heading))/l;
 if(a||b)yaw=Math.atan2(dx,dz);
 if(watching){
  x=Math.min(86,Math.max(-86,x+dx*dt*9));z=Math.min(86,Math.max(-86,z+dz*dt*9));
 }else if($('panel').hidden){
  const up=vertical||Number(keys.has('Space'))-Number(keys.has('KeyC'));
  const self=players.find(a=>a.seat===mySeat);
  const scale=state.vault?.core.owner===mySeat ? .72 : 1;
  ({x,z}=swim(bodyMotion,x,z,dx*scale,dz*scale,self?.emergency?1:up,dt,state.devices,state.vault));
  const pos={x,z,lift:bodyMotion.lift,seat:mySeat};
  separate(pos,players,state.vault);x=pos.x;z=pos.z;bodyMotion.lift=pos.lift;
 }else bodyMotion.vx=bodyMotion.vz=bodyMotion.vy=0;
 const velocity=Math.hypot(bodyMotion.vx,bodyMotion.vz,bodyMotion.vy);
 animateReef(t,dt,state.devices,watching?null:{x,z,y:ground(x,z)+bodyMotion.lift+3,speed:velocity});
 shoals.forEach((p,i)=>{
  const phase=t*.18+i*2;
  const u=22*cos(i*1.25)+sin(phase)*13,v=25*sin(i*1.25)+cos(phase)*13;
  let scatter=0;
  for(const diver of players)scatter=Math.max(scatter,1-Math.hypot(diver.x-u,diver.z-v)/10);
  p.userData.flee=(p.userData.flee||0)+(scatter*4-(p.userData.flee||0))*(1-Math.exp(-dt*4));
  p.position.set(u,5+sin(t+i)*.55+p.userData.flee,v);
  p.rotation.y=phase;p.rotation.z=.14*p.userData.flee;
 });
 if(watching){
  const feed=cam==='feed'&&state.view;
  if(feed){bodyMotion.lift=feed.lift||0;x=feed.x;z=feed.z;heading=feed.yaw;tilt=feed.tilt}
  const follow=cam==='auto'||(cam==='feed'&&!feed)?players[Math.floor(t/8)%players.length]:players.find(p=>p.seat===cam);
  following=follow?.seat;
  if(follow){
   x=follow.x;z=follow.z;bodyMotion.lift=follow.lift||0;
   if(cam==='auto'||cam==='feed')heading=t*.16;
  }
 }
 const self=players.find(a=>a.seat===mySeat);
 deep(state,t,dt,{x,z,heading,air:self?.air??100});
 const y=ground(x,z)+bodyMotion.lift+2.55;
 const cx=9*sin(heading)*cos(tilt),cz=9*cos(heading)*cos(tilt),cy=.6+9*sin(tilt);
 const reach=cameraArm(x,z,bodyMotion.lift+2.55,cx,cz,cy,state.vault);
 arm=Math.min(reach,arm+dt*1.7);
 camera.position.set(x+cx*arm,y+cy*arm,z+cz*arm);camera.lookAt(x,y,z);
 const wide=watching&&(cam==='wide'||(cam==='feed'&&state.view?.wide));
 if(watching){
  scene.fog.density=wide?.001:.021;
  for(const pin of markers)pin.visible=false;
  if(wide){
   const h=102*Math.max(1,1/camera.aspect);
   overhead.top=h;overhead.bottom=-h;overhead.right=h*camera.aspect;overhead.left=-overhead.right;
   overhead.updateProjectionMatrix();
   for(const p of players){
    const pin=markers[p.seat];pin.visible=true;pin.position.set(p.x,25,p.z);
   }
  }
 }
 divers.forEach(({body,move,halo,tag},i)=>{
 tag.visible=i!==mySeat;const p=players.find(o=>o.seat===i);body.visible=!!p;if(!p)return;
 const local=i===mySeat,u=local?x:p.x,v=local?z:p.z;
 const speed=local?Math.min(1,velocity/9):Math.min(1,Math.hypot(body.position.x-u,body.position.z-v)*2);
 body.scale.setScalar(1);halo.visible=local;body.position.lerp(new T.Vector3(u,ground(u,v)+(local?bodyMotion.lift:p.lift||0)+1.25+.11*sin(t*2+i),v),local?1:1-Math.exp(-dt*13));const bearing=(local?yaw:p.yaw)-body.rotation.y;
 body.rotation.y+=Math.atan2(sin(bearing),cos(bearing))*(1-Math.exp(-dt*12));move(t,speed);
 if(local)body.rotation.x=.12*speed-bodyMotion.vy*.11;
 });
 spirits.forEach((s,i)=>{s.position.y=ground(s.position.x,s.position.z)+1+.2*sin(t+i);s.lookAt(x,s.position.y,z)});
 beacons.forEach((m,i)=>{m.rotation.y=t;m.position.y=ground(m.position.x,m.position.z)+2.5+sin(t*2+i)*.34;m.visible=!book.some(o=>o.id===i)});
 if(animateDistricts){localChart=animateDistricts(t,state.investigation,x,z,scene,high);updateScore(localChart)}
 if(t-lastHud>.08){
 lastHud=t;radar();
 if(watching){scoreboard(ms);renderer.render(scene,wide?overhead:camera);return}
 near=sites.findIndex(([,u,v])=>Math.hypot(x-u,z-v,bodyMotion.lift)<5.8);
 nearDevice=devices.findIndex(d=>Math.hypot(x-d.x,z-d.z,bodyMotion.lift)<3.85);
 $('action').hidden=near<0&&nearDevice<0;
 if(nearDevice>=0)$('action').textContent=devices[nearDevice].name;
 else if(near>=0)$('action').textContent='Explore '+sites[near][0];
 $('height').textContent=(bodyMotion.current>.3?'Current • ':'')+(bodyMotion.lift+1.25).toFixed(1)+' m above bed';
 $('identity').textContent=callSign(selected,mySeat).toUpperCase()+' • '+roles[mySeat][0]+' / '+code+'  •  '+players.length+' online';
 let note=book.length>=3?'Observatory open • Explore or decide':'Follow a beacon • Find 3 memories';
 if(state.mission)note=state.mission.text;
 if(target>=0){const d=devices[target-sites.length], [name,u,v]=d?[d.name,d.x,d.z]:sites[target],angle=Math.atan2(u-x,z-v)+heading;note=['↑','↗','→','↘','↓','↙','←','↖'][(8+Math.round(angle*4/PI))%8]+' '+name+' • '+Math.round(Math.hypot(x-u,z-v))+' m'}
 $('mission').textContent=online?book.length+'/6   '+note:'Connection lost • Reconnecting';
 if(online)equipment(ms);
 const c=state.investigation;
 if(c){
  const dist=m=>Math.hypot(x-m.x,z-m.z,bodyMotion.lift);
  caseNear=c.markers.findIndex((m,i)=>!m.locked&&!c.found.includes(i)&&dist(m)<=5);
  const i=caseNear>=0?caseNear:tracking,m=c.markers[i];
  if(caseNear>=0){
   $('action').hidden=false;
   $('action').textContent=m.prompt?'Inspect evidence':m.area;
  }
  $('identity').textContent=charts[localChart].name+' • '+code+' • '+players.length+' online';
  if(c.ending)$('mission').textContent=c.epilogue?'Expedition complete':'Atlas • Final transmission';
  if(online&&!c.ending){
   const count=m?players.filter(p=>p.torch&&Math.hypot(p.x-m.x,p.z-m.z,p.lift||0)<=5).length:0;
   const angle=m?Math.atan2(m.x-x,z-m.z)+heading:0;
   const arrow=['↑','↗','→','↘','↓','↙','←','↖'][(8+Math.round(angle*4/PI))%8];
   $('mission').textContent=c.found.length+'/15 • '+(caseNear>=0?(m.prompt?'Evidence ready':count+'/'+c.needed+' torches • Hold 3s'):m?arrow+' '+m.area+' • '+Math.round(dist(m))+' m':portHere(c)>=0?'Open Atlas for routes':'Choose a site in Atlas');
  }
 }
 }}
 const view=playing&&watching&&(cam==='wide'||(cam==='feed'&&state.view?.wide))?overhead:camera;
 water(t,playing,view,high,playing&&!watching?players.find(p=>p.seat===mySeat):null);
 renderer.render(scene,view);
}
requestAnimationFrame(tick);
