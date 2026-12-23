import {Box3,Triangle} from 'three';
import {GLTFLoader} from 'three/examples/jsm/loaders/GLTFLoader.js';

// Parse the geometry only. Keep the original hierarchy, indices and accessor
// strides, but avoid loading images or requiring a DOM on the Node host.
export async function footprint(bytes,x,z){
 const size=bytes.readUInt32LE(12);
 const doc=JSON.parse(bytes.toString('utf8',20,20+size));
 delete doc.images;delete doc.textures;delete doc.materials;
 for(const mesh of doc.meshes)for(const p of mesh.primitives)delete p.material;
 const json=Buffer.from(JSON.stringify(doc));
 const padding=(4-json.length%4)%4;
 const out=Buffer.concat([bytes.subarray(0,20),json,Buffer.alloc(padding,32),bytes.subarray(20+size)]);
 out.writeUInt32LE(out.length,8);out.writeUInt32LE(json.length+padding,12);
 const {scene}=await new GLTFLoader().parseAsync(out.buffer.slice(out.byteOffset,out.byteOffset+out.length),'');
 scene.updateMatrixWorld(true);
 const cells=new Map(),box=new Box3(),bounds=new Box3(),tri=new Triangle();
 scene.traverse(node=>{
  if(!node.isMesh)return;
  const {index,attributes:{position}}=node.geometry;
  for(let i=0;i<(index?.count??position.count);i+=3){
   for(const [k,v] of [tri.a,tri.b,tri.c].entries())
    v.fromBufferAttribute(position,index?index.getX(i+k):i+k).applyMatrix4(node.matrixWorld);
   bounds.setFromPoints([tri.a,tri.b,tri.c]);
   if(bounds.max.y<1.05||bounds.min.y>9)continue;
   if(Math.max(...[bounds.min.x,bounds.max.x,bounds.min.z,bounds.max.z].map(Math.abs))>10)
    throw Error('Landmark exceeds the 10 m collision footprint');
   for(let u=Math.floor(bounds.min.x*2);u<=Math.floor(bounds.max.x*2);u++)
    for(let v=Math.floor(bounds.min.z*2);v<=Math.floor(bounds.max.z*2);v++){
     box.min.set(u/2,1.05,v/2);box.max.set(u/2+.5,9,v/2+.5);
     if(!box.intersectsTriangle(tri))continue;
     const key=u+':'+v;
     if((cells.get(key)?.h||0)<bounds.max.y)
      cells.set(key,{x:x+u/2+.25,z:z+v/2+.25,r:.34,h:bounds.max.y});
    }
  }
 });
 return [...cells.values()];
}
