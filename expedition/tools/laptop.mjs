import {fork,spawn} from 'node:child_process';
import {once} from 'node:events';
import {existsSync} from 'node:fs';
import {join} from 'node:path';
import {fileURLToPath} from 'node:url';

const cpu=process.argv.includes('--cpu');
const local=process.env.LOCALAPPDATA;
const edge=[process.env['ProgramFiles(x86)'],process.env.ProgramFiles,local]
 .filter(Boolean).map(base=>join(base,'Microsoft','Edge','Application','msedge.exe')).find(existsSync);
if(!edge||!local)throw Error('Microsoft Edge and a local Windows profile are required.');
const dir=fileURLToPath(new URL('../',import.meta.url));
const host=fork(join(dir,'server.mjs'),['127.0.0.1','0'],{cwd:dir,env:{
 ...process.env,LUMA_CLOUD_PROJECT:'',LUMA_CLOUD_KEY:'',LUMA_LOCAL_KEY:'',EXPEDITION_SERVERPOD:'',LUMA_SAVE_DIR:join(local,'Luma','LaptopSaves')
}});
process.once('exit',()=>host.kill());
process.once('SIGINT',()=>process.exit());
try{
 const [port]=await Promise.race([once(host,'message',{signal:AbortSignal.timeout(30000)}),
  once(host,'exit').then(()=>{throw Error('Game server failed to start')})]);
 const url='http://127.0.0.1:'+port+'/?case=1&laptop=1'+(cpu?'&cpu=1':'');
 console.log('Laptop mode. Keep this window open. Press Ctrl+C to stop hosting.');
 const browser=spawn(edge,['--user-data-dir='+join(local,'Luma',cpu?'EdgeCPU':'EdgeAuto'),'--no-first-run',
  '--no-default-browser-check','--disable-background-networking',
  ...(cpu?['--disable-gpu-compositing','--use-angle=swiftshader']:[]),'--window-size=1080,740','--app='+url],{stdio:'ignore'});
 const [status]=await once(browser,'exit');
 if(status)throw Error('Edge exited with status '+status);
}finally{host.kill()}
