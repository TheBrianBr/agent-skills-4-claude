const {chromium}=require('playwright'),http=require('http'),fs=require('fs');const [,,modo,arg]=process.argv;
const ps=JSON.parse(fs.readFileSync('mapa.json'));const cp=n=>ps.find(p=>p[0]=='Checkpoint'+n);
(async()=>{const sv=http.createServer((q,a)=>{const f='.'+q.url.split('?')[0];if(!fs.existsSync(f)){a.writeHead(404);return a.end()}a.setHeader('content-type',f.endsWith('js')?'text/javascript':f.endsWith('json')?'application/json':'text/html');a.end(fs.readFileSync(f))}).listen(0);
const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});const p=await b.newPage({viewport:modo=='clipe'?{width:720,height:1280}:{width:960,height:540}});p.on('pageerror',e=>console.log(e.message));
await p.goto(`http://localhost:${sv.address().port}/cena.html`);await p.waitForFunction('window.ok');
const foto=async(f,...a)=>fs.writeFileSync(f,Buffer.from((await p.evaluate(a=>foto(...a),a)).split(',')[1],'base64'));
const altura=z=>{const q=ps.filter(k=>['Plataforma','Chao'].includes(k[0])||k[0].startsWith('Check'));const w=q.map(k=>Math.exp(-(((k[7]-z)/18)**2)));const t=w.reduce((a,b)=>a+b);return q.reduce((a,k,i)=>a+k[6]*w[i],0)/t};
if(modo=='clipe'){const m=+arg,z0=cp(m*5+1)[7]-14;for(let i=0;i<75;i++){const z=z0+i*1.05;await foto(`c${m}_${String(i).padStart(3,'0')}.jpg`,m,Math.sin(i/30)*4,altura(z)+11,z,0,altura(z+30)+1,z+32)}}
else for(let m=0;m<4;m++){const z=cp(m*5+1)[7];await foto(`f${m}.jpg`,m,13,altura(z)+13,z-14,-2,altura(z+30),z+28)}
await b.close();sv.close()})()
