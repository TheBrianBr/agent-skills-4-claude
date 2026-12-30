// Tempo de tudo, em segundos. 100 bpm: uma batida = 0,6 s = 18 quadros.
export const FPS=30,DUR=18,B=.6;
export const CORTES={vento:0,dorme:2.4,cais:3.6,saltos:5.4,vila:7.8,ponte:9.6,lago:11.4,olhos:13.2,festa:15};
export const ACORDA=14.1; // depois de uma batida de silêncio
// lampiões do lago na ordem em que acendem: [x, z, quando]
export const JA=[[-28.9,25.9],[-39.9,22.1],[-51.5,17.1],[-43.7,7],[-35,9.2]];
export const ROTA=[[-20.3,4.3],[-18.2,-2.9],[-8,-12.2],[2.4,-18.5],[2.3,-26.8]];
export const VENTO=x=>.18+(62-x)/124*1.15; // o vento vem da direita
export function ordem(focos){ // devolve [indice, tempo] dos 46 do lago
  const lago=focos.map((f,i)=>({f,i})).filter(o=>o.f.a>5.01&&o.f.p[1]<5&&Math.abs(o.f.p[2]-55)>13);
  const acha=(x,z)=>lago.reduce((a,b)=>Math.hypot(b.f.p[0]-x,b.f.p[2]-z)<Math.hypot(a.f.p[0]-x,a.f.p[2]-z)?b:a).i;
  const r=[[acha(-13.3,34.7),5.12]];JA.forEach((p,k)=>r.push([acha(...p),5.15+k*.045]));ROTA.forEach((p,k)=>r.push([acha(...p),5.4+k*B]));
  const usados=new Set(r.map(a=>a[0])),resto=lago.filter(o=>!usados.has(o.i)).sort((a,b)=>Math.hypot(a.f.p[0]-34,a.f.p[2]+30)-Math.hypot(b.f.p[0]-34,b.f.p[2]+30)).map(o=>o.i);
  const ultimo=acha(-18.2,-29.9),R=resto.filter(i=>i!==ultimo);
  R.forEach((i,k)=>r.push([i,k<11?7.95+k*.15:k===11?9.6:11.55+(k-12)*.0705]));r.push([ultimo,13.5]);return r.sort((a,b)=>a[1]-b[1]);}
