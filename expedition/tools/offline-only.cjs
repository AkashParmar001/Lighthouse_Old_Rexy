// Test harness inherited by the game host and inference worker.
const net=require('node:net');
const connect=net.Socket.prototype.connect;
net.Socket.prototype.connect=function(...args){
 const opt=Array.isArray(args[0])?args[0][0]:args[0];
 const host=typeof opt==='object'?opt.host:args[1];
 if(!opt?.path&&!['localhost','127.0.0.1','::1'].includes(host))throw Error('External connection blocked in offline test');
 return connect.apply(this,args);
};
