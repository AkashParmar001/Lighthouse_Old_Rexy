// Temporary same-origin LAN server for the LAN Flutter web build.
// Run on a trusted /24 Wi-Fi network with: node tool/lan.cjs <Wi-Fi IPv4>
const http = require('node:http');
const net = require('node:net');
const fs = require('node:fs');
const path = require('node:path');
const address = process.argv[2];
if (!net.isIPv4(address) || !/^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)/.test(address)) throw Error('Expected private Wi-Fi address');
function listen(port, secure) {
  const scheme=secure?'https':'http';

  const transport=secure?require('node:https'):http;
  const options=secure?{pfx:Buffer.from(fs.readFileSync(0,'utf8').trim(),'base64')}:{};
  const host = address + ':' + port;
  const root = path.join(__dirname, port === 8787 ? '../client/build/web' : port === 8790 ? '../client/build/luma' : '../client/build/tilt');
  const types = {html:'text/html',js:'text/javascript',css:'text/css',json:'application/json',wasm:'application/wasm',png:'image/png',ttf:'font/ttf',otf:'font/otf',svg:'image/svg+xml'};
  function allowed(req) {
   return req.socket.remoteAddress.startsWith(address.slice(0,address.lastIndexOf('.')+1)) &&
   req.headers.host === host && (!req.headers.origin || req.headers.origin === scheme+'://' + host);
  }
  const server = transport.createServer(options,(req,res)=>{
   res.setHeader('Referrer-Policy','no-referrer');
   res.setHeader('Permissions-Policy','accelerometer=(self), gyroscope=(self)');
   if (!allowed(req)) return res.writeHead(403).end();
   const url = req.url.split('?')[0];
   if (req.method==='POST' && /^\/room(\/(create|join|start|status|roster))?$/.test(url)) {
     const proxy = http.request({hostname:'::1',port:8080,method:'POST',path:req.url,headers:{...req.headers,host:'localhost:8080'}},up=>{
       res.writeHead(up.statusCode,up.headers);up.pipe(res);
     });
     proxy.on('error',()=>res.writeHead(502).end());req.pipe(proxy);return;
   }
   if (!['GET','HEAD'].includes(req.method) || !/^\/[A-Za-z0-9._/-]*$/.test(url) || url.includes('..')) return res.writeHead(404).end();
   const file=path.join(root,url==='/'?'index.html':url);
   if(!fs.existsSync(file)||!fs.statSync(file).isFile())return res.writeHead(404).end();
   res.writeHead(200,{'Content-Type':types[file.split('.').pop()]||'application/octet-stream','Cache-Control':'no-store'});
   fs.createReadStream(file).on('error',()=>res.destroy()).pipe(res);
  });
  server.on('upgrade',(req,socket,head)=>{
   if (!allowed(req)||req.url.split('?')[0]!=='/v1/websocket')return socket.destroy();
   const upstream=net.connect(8080,'::1',()=>{
     const headers=req.rawHeaders.reduce((s,v,i,a)=>i%2?s:s+a[i]+': '+a[i+1]+'\r\n','');
     upstream.write('GET '+req.url+' HTTP/1.1\r\n'+headers+'\r\n');
     upstream.write(head);
     upstream.pipe(socket).pipe(upstream);
   });
   socket.on('error',()=>upstream.destroy());
   upstream.on('error',()=>socket.destroy());
   socket.on('close',()=>upstream.destroy());
   upstream.on('close',()=>socket.destroy());
  });
  server.listen(port,address,()=>console.log('Serving '+scheme+'://'+host+' for 2 hours'));
}
if (process.argv[3] === 'tls') {
  listen(8792, true);
  listen(8793, false);
} else {
  listen(process.argv[3] === 'luma' ? 8790 : 8787, false);
}
setTimeout(()=>process.exit(0),2*60*60*1000).unref();
