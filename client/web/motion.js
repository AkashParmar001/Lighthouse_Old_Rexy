// Motion samples stay on this device. Only normalized aim is sent to the game.
(function(root) {
  function fusion() {
    let x, y, cx, cy, last, angle;
    const radians = Math.PI / 180;
    function sample(a, g, time, rotation = 0) {
      if (![a?.x,a?.y,a?.z].every(Number.isFinite)) return;
      const norm = Math.hypot(a.x,a.y,a.z);
      if (norm < 5 || norm > 15) return;
      // Normalize gravity direction across iOS and Android with screen facing up.
      const sign = a.z < 0 ? -1 : 1;
      const ax = -Math.asin(Math.max(-1,Math.min(1,a.x*sign/norm))) / radians;
      const ay = Math.atan2(a.y*sign,Math.abs(a.z)) / radians;
      const dt = (time-last)/1000;
      if (angle !== rotation || !last || dt > .5) {
        x = cx = ax; y = cy = ay; angle = rotation;
      } else {
        const w = Number.isFinite(g?.beta) && Number.isFinite(g?.gamma) ? Math.exp(-dt/.18) : .65;
        x = w*(x+(g?.gamma || 0)*dt)+(1-w)*ax;
        y = w*(y+(g?.beta || 0)*dt)+(1-w)*ay;
      }
      last = time;
      const u=x-cx, v=y-cy, c=Math.cos(rotation*radians), s=Math.sin(rotation*radians);
      const pos = n=>Math.max(0,Math.min(1,.5+Math.sign(n)*Math.max(0,Math.abs(n)-1.3)/46));
      return [pos(c*u+s*v),pos(c*v-s*u)];
    }
    return {sample, center(){cx=x;cy=y;}};
  }
  if(typeof module!=='undefined') {module.exports=fusion;return;}
  let stop=()=>{}, session=0;
  root.stopTorch=()=>{session++;stop();};
  root.startTorch=async(send,fail)=>{
    root.stopTorch();
    const id=session;
    const api=root.DeviceMotionEvent;
    if(!root.isSecureContext || !api) return fail(!root.isSecureContext?'Tilt requires trusted HTTPS. Drag to aim.':'Motion unavailable. Drag to aim.');
    try{
      if(typeof api.requestPermission==='function' && await api.requestPermission()!=='granted') throw Error();
    }catch{if(session===id) fail('Motion permission denied. Drag to aim.');return;}
    if(session!==id)return;
    const aim=fusion();
    let timeout, sent=-100;
    function arm(){
      clearTimeout(timeout);
      timeout=setTimeout(()=>{root.stopTorch();fail('No sensor readings. Drag to aim.');},3000);
    }
    function read(e){
      const now=performance.now();
      const p=aim.sample(e.accelerationIncludingGravity,e.rotationRate,now,screen.orientation?.angle ?? root.orientation ?? 0);
      if(!p||now-sent<32)return;
      arm();sent=now;send(...p);
    }
    root.centerTorch=()=>aim.center();
    stop=()=>{clearTimeout(timeout);root.removeEventListener('devicemotion',read);};
    arm();root.addEventListener('devicemotion',read);
  };
})(globalThis);
