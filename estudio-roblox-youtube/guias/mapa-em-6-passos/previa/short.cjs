// node short.cjs INICIO FIM   grava q/00000.jpg ... (30 quadros por segundo)
const{chromium}=require('playwright'),http=require('http'),fs=require('fs'),path=require('path');(async()=>{const D=process.cwd();fs.mkdirSync('q',{recursive:true});
const s=http.createServer((q,r)=>{const f=path.join(D,decodeURI(q.url.split('?')[0]));fs.readFile(f,(e,b)=>{r.writeHead(e?404:200,{'content-type':/js$/.test(f)?'text/javascript':/html$/.test(f)?'text/html':'application/octet-stream'});r.end(b)})}).listen(0);
const[a,z,passo=1]=process.argv.slice(2).map(Number),b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']}),p=await b.newPage({viewport:{width:1080,height:1920}});p.on('pageerror',e=>console.log('ERRO',e.message));
await p.goto(`http://localhost:${s.address().port}/short.html`);await p.waitForFunction('window.pronto');const t=Date.now();
for(let i=a;i<z;i+=passo){const f=`q/${String(i).padStart(5,'0')}.jpg`;if(fs.existsSync(f))continue;const d=await p.evaluate(i=>quadro(i),i);fs.writeFileSync(f,Buffer.from(d.split(',')[1],'base64'))}console.log(a,z,Date.now()-t+'ms');await b.close();s.close()})()
