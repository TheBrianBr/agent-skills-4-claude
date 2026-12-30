// node foto.cjs LARGURA ALTURA PREFIXO '[[passo,[camera,alvo],fov],...]'   (rode na pasta com three/, m0.txt a m6.txt e os arquivos daqui)
const{chromium}=require('playwright'),http=require('http'),fs=require('fs'),path=require('path');(async()=>{const D=process.cwd();
const s=http.createServer((q,r)=>{const f=path.join(D,decodeURI(q.url.split('?')[0]));fs.readFile(f,(e,b)=>{r.writeHead(e?404:200,{'content-type':/js$/.test(f)?'text/javascript':/html$/.test(f)?'text/html':'application/octet-stream'});r.end(b)})}).listen(0);
const[w,h,pre,js]=process.argv.slice(2),b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']}),p=await b.newPage({viewport:{width:+w,height:+h}});p.on('console',m=>/error/i.test(m.text())&&console.log(m.text().slice(0,1500)));p.on('pageerror',e=>console.log('ERRO',e.message));
await p.goto(`http://localhost:${s.address().port}/foto.html`);await p.waitForFunction('window.pronto');
for(const[i,a]of JSON.parse(js).entries()){const t=Date.now(),g=await p.evaluate(a=>foto(...a),a);await p.screenshot({path:`${pre}${i}.png`});console.log(pre+i,g,Date.now()-t+'ms')}await b.close();s.close()})()
