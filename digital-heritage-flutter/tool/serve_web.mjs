import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
const root=path.resolve('build/web');
const port=Number(process.argv[2]??5001);
const mime={'.html':'text/html','.js':'text/javascript','.json':'application/json','.wasm':'application/wasm','.png':'image/png','.jpg':'image/jpeg','.ttf':'font/ttf','.otf':'font/otf','.woff2':'font/woff2','.css':'text/css'};
http.createServer((request,response)=>{
  let file=path.resolve(root,'.'+decodeURIComponent(new URL(request.url,'http://localhost').pathname));
  if(file!==root&&!file.startsWith(root+path.sep)){response.writeHead(403);response.end();return;}
  if(!fs.existsSync(file)||fs.statSync(file).isDirectory())file=path.join(root,'index.html');
  response.writeHead(200,{'Content-Type':mime[path.extname(file)]??'application/octet-stream','Cache-Control':'no-store'});
  fs.createReadStream(file).pipe(response);
}).listen(port,'127.0.0.1',()=>console.log(`Flutter review: http://localhost:${port}`));
