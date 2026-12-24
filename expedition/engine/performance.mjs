export function mode(value){
 return ['0','30','60','90','120'].includes(value)?Number(value):60;
}

export function rendererType(gl){
 const info=gl.getExtension('WEBGL_debug_renderer_info');
 if(!info)return 'WebGL';
 const name=gl.getParameter(info.UNMASKED_RENDERER_WEBGL);
 if(/swiftshader|llvmpipe|software|basic render|softpipe|lavapipe/i.test(name))return 'CPU';
 return /nvidia|intel|radeon|amd|apple|mali|adreno|powervr|geforce/i.test(name)?'GPU':'WebGL';
}

export class FrameClock{
 constructor(target=60){this.reset(target)}
 reset(target=this.target,scale=1){
  this.target=target;this.scale=scale;
  this.last=this.start=null;this.next=0;
  this.previous=null;this.intervals=[];this.refresh=60;
  this.frames=this.slow=this.fast=0;
  this.sampled=this.resized=false;
 }
 step(ms){
  if(this.last===null||ms-this.last>500){
   this.reset(this.target,this.scale);
   this.start=this.last=this.next=ms;
  }
  // Sample RAF callbacks, including skipped draws, to estimate display refresh.
  if(this.previous!==null&&ms>this.previous)this.intervals.push(ms-this.previous);
  this.previous=ms;
  if(ms+.5<this.next)return null;
  // Keep fractional deadlines across display refreshes, without catch-up bursts.
  if(this.target){
   const period=1000/this.target;
   this.next+=period*(1+Math.floor(Math.max(0,ms+.5-this.next)/period));
  }
  const elapsed=ms-this.last;
  this.last=ms;
  if(elapsed>0)this.frames++;
  this.sampled=ms-this.start>=1000;
  this.resized=false;
  if(this.sampled){
   this.fps=Math.round(1000*this.frames/(ms-this.start));
   this.start=ms;this.frames=0;
   const intervals=this.intervals.sort((a,b)=>a-b);
   if(intervals.length>=12){
    const hz=Math.round(1000/intervals[Math.floor(intervals.length*.15)]);
    this.refresh=Math.max(this.refresh,Math.min(240,hz));
   }
   this.intervals=[];
   const goal=Math.min(this.target||60,this.refresh);
   this.slow=this.fps<goal*.86?this.slow+1:0;
   this.fast=this.fps>=goal*.97?this.fast+1:0;
   const before=this.scale;
   if(this.slow>=2||this.fast>=4){
    this.scale=Math.max(.5,Math.min(1,Math.round((before+(this.slow?-.1:.05))*100)/100));
    this.slow=this.fast=0;
   }
   this.resized=this.scale!==before;
  }
  // Physics subdivides movement. Discard long stalls and tab suspensions.
  return Math.min(.2,elapsed/1000);
 }
}

export function renderRatio(width,height,dpr,device,high,target,scale){
 const cpu=device==='CPU';
 const quality=cpu?(high?1:.8):high?(width<700?1.25:1.65):.85;
 const pixels=cpu?640*480:!high||target===30?1280*720:target>=90?1600*900:1920*1080;
 return Math.min(dpr,quality,Math.sqrt(pixels/(width*height)))*scale;
}
