import {test} from 'node:test';
import assert from 'node:assert/strict';
import {FrameClock,mode,rendererType} from '../engine/performance.mjs';
import {swim,motion} from '../engine/physics.mjs';

function simulate(clock,hz,seconds){
 let count=0;
 for(let i=0;i<hz*seconds;i++)if(clock.step(i*1000/hz)!==null)count++;
 return count;
}
test('Balanced defaults and renderer fallback',()=>{
 for(const v of [null,'','24','nan'])assert.equal(mode(v),60);
 assert.equal(mode('0'),0);
 for(const [name,type] of [['Intel Iris','GPU'],['ANGLE SwiftShader','CPU'],['masked','WebGL']]){
  assert.equal(rendererType({getExtension:()=>({}),getParameter:()=>name}),type);
 }
 assert.equal(rendererType({getExtension:()=>null}),'WebGL');
});
test('fractional pacing is stable and respects refresh',()=>{
 for(const hz of [60,90,120,144])for(const target of [30,60,90,120,0]){
  const c=new FrameClock(target);
  assert.equal(simulate(c,hz,10),10*Math.min(hz,target||hz));
  assert.equal(c.scale,1);
 }
});
test('sustained pressure reduces scale, recovery is gradual and bounded',()=>{
 const c=new FrameClock();
 simulate(c,20,14);assert.equal(c.scale,.5);
 for(let i=0;i<60*50;i++)c.step(14000+i*1000/60);
 assert.equal(c.scale,1);
 assert.equal(c.step(99000),0);
});
test('swimmers cover similar distance through slow frames and high refresh',()=>{
 const run=hz=>{
  const c=new FrameClock(0),body=motion();
  let p={x:60,z:60};
  for(let i=0;i<=hz;i++)p=swim(body,p.x,p.z,1,0,0,c.step(i*1000/hz));
  return p.x;
 };
 assert(Math.abs(run(8)-run(120))<.08);
});
