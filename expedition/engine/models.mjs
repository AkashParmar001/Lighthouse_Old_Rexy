import * as T from 'three';
import {GLTFLoader} from '../node_modules/three/examples/jsm/loaders/GLTFLoader.js';

const loader=new GLTFLoader();
export async function landmark(parent,file){
 const {scene}=await loader.loadAsync('./world/'+file);
 parent.add(scene);
}
export async function outfit(diver,file){
 const {scene,animations}=await loader.loadAsync('./avatars/'+file);
 const mixer=new T.AnimationMixer(scene);
 const play=name=>mixer.clipAction(T.AnimationClip.findByName(animations,name)).play();
 const idle=play('Idle'),swim=play('Swim');
 for(const part of diver.body.children){
  if(part!==diver.halo && part!==diver.tag)part.visible=false;
 }
 scene.traverse(m=>{if(m.isMesh)m.castShadow=true});
 diver.body.add(scene);
 let last;
 diver.move=(t,speed)=>{
  const mix=Math.min(1,speed);
  scene.rotation.x=.58*mix;
  idle.setEffectiveWeight(1-mix);swim.setEffectiveWeight(mix);
  mixer.update(Math.min(.1,t-(last??t)));last=t;
 };
}
