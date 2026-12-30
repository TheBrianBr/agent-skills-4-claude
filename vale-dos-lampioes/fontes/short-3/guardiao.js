// Guardião (cajado-lampião, capa e cachecol) e o Vento. Pés no y=0, olham para -z. Desenhos próprios.
import * as T from 'three';
const mat=(c,e=.06)=>new T.MeshStandardMaterial({color:c,roughness:.8,emissive:c,emissiveIntensity:e});
const cx=(pai,s,o,c,geo,e)=>{const m=new T.Mesh(geo||new T.BoxGeometry(...s),mat(c,e));if(geo)m.scale.set(...s);m.position.set(...o);m.castShadow=true;pai.add(m);return m;};
const piv=(pai,x,y,z=0)=>{const p=new T.Group();p.position.set(x,y,z);pai.add(p);return p;};
export function criarGuardiao(){const g=new T.Group(),corpo=piv(g,0,2),pd=piv(corpo,.5,0),pe=piv(corpo,-.5,0);
 for(const p of[pd,pe]){cx(p,[.96,1.5,.98],[0,-.75,0],0x2b3358);cx(p,[1.02,.56,1.1],[0,-1.72,-.04],0x4a2f24);cx(p,[1.06,.14,1.14],[0,-1.42,-.04],0xd9a441);}
 cx(corpo,[2,2,1],[0,1,0],0x23305e);cx(corpo,[.52,1.96,.06],[-.32,1.02,-.52],0xf0d9a8).rotation.z=-.3;cx(corpo,[2.06,.36,1.08],[0,.22,0],0xb5432e);cx(corpo,[.5,.5,.12],[0,.22,-.58],0xe8b84a);
 cx(corpo,[2.1,.5,1.3],[0,2.02,0],0xc8452f);
 const bd=piv(corpo,1.5,1.7),be=piv(corpo,-1.5,1.7);for(const b of[bd,be]){cx(b,[1.02,1.1,1.05],[0,-.2,0],0x23305e);cx(b,[1.08,.16,1.1],[0,-.72,0],0xd9a441);cx(b,[.86,.8,.88],[0,-1.05,0],0xf0d9a8);cx(b,[.88,.5,.9],[0,-1.5,0],0xe8b58c);}
 // capa e pontas do cachecol: tiras de caixas que balançam
 const capa=[0,1,2].map(j=>{const l=[];let p=piv(corpo,(j-1)*.68,1.85,.56);for(let i=0;i<4;i++){cx(p,[.7,.82,.1],[0,-.4,0],i===3?0xd9a441:[0x2c6f78,0x276570,0x225a66][i]);l.push(p);p=piv(p,0,-.8,0);}return l;});
 const fita=[-.35,.35].map(x=>{const l=[];let p=piv(corpo,x,2.05,.7);for(let i=0;i<6;i++){cx(p,[.42-.03*i,.62,.1],[0,-.3,0],i%2?0xc8452f:0xdb5a3a,null,.14);l.push(p);p=piv(p,0,-.6,0);}return l;});
 const cab=piv(corpo,0,2.1),cv=document.createElement('canvas');cv.width=cv.height=256;const x=cv.getContext('2d'),tex=new T.CanvasTexture(cv);tex.colorSpace=T.SRGBColorSpace;
 const pele=mat(0xf0bd94,.1),rosto=new T.MeshStandardMaterial({map:tex,roughness:.8,emissiveMap:tex,emissive:0xffffff,emissiveIntensity:.14});
 const c=new T.Mesh(new T.BoxGeometry(1.3,1.25,1.2),[pele,pele,pele,pele,pele,rosto]);c.position.y=.62;c.castShadow=true;cab.add(c);cx(cab,[1.42,.5,1.32],[0,1.05,.02],0x2c1d1c);
 const cone=new T.ConeGeometry(.5,1,28),cil=new T.CylinderGeometry(.5,.5,1,28);cx(cab,[3.5,1.05,3.5],[0,1.66,0],0xe2ba70,cone);cx(cab,[3.56,.13,3.56],[0,1.14,0],0xb5432e,cil);cx(cab,[.5,.35,.5],[0,2.2,0],0xd9a441,cone);
 let cara='';const desenha=n=>{if(n===cara)return;cara=n;x.fillStyle='#f0bd94';x.fillRect(0,0,256,256);x.fillStyle='#ff9d7a55';for(const u of[42,214]){x.beginPath();x.arc(u,176,18,0,7);x.fill();}x.lineCap='round';x.strokeStyle='#2a1a1e';
  for(const[u,d]of[[78,1],[178,-1]]){if(n==='calmo'){x.lineWidth=12;x.beginPath();x.arc(u,120,22,Math.PI*.12,Math.PI*.88);x.stroke();}else{x.fillStyle='#fff';x.beginPath();x.ellipse(u,132,25,24,0,0,7);x.fill();x.fillStyle='#d9701e';x.beginPath();x.arc(u+3*d,134,17,0,7);x.fill();x.fillStyle='#1d1216';x.beginPath();x.arc(u+3*d,134,9,0,7);x.fill();x.fillStyle='#fff';x.beginPath();x.arc(u+3*d-6,127,5,0,7);x.fill();x.fillStyle='#f0bd94';x.fillRect(u-34,84,68,26);}
   x.lineWidth=15;x.beginPath();if(n==='calmo'){x.moveTo(u-24*d,92);x.lineTo(u+22*d,90);}else{x.moveTo(u-30*d,90);x.lineTo(u+28*d,112);}x.stroke();}
  x.lineWidth=11;x.beginPath();if(n==='grito'){x.fillStyle='#6a2328';x.ellipse(128,196,26,18,0,0,7);x.fill();x.fillStyle='#fff';x.fillRect(110,180,36,8);}else if(n==='calmo'){x.arc(128,176,22,.3,Math.PI-.3);x.stroke();}else{x.moveTo(110,194);x.lineTo(146,192);x.stroke();}tex.needsUpdate=true;};desenha('serio');
 // cajado com lampião na ponta e lâmina de chama
 const caj=piv(bd,0,-1.55),mad=0x5a3a28;cx(caj,[.26,6.6,.26],[0,.6,0],mad);for(const y of[-2.4,-.5,.5,3.2])cx(caj,[.36,.22,.36],[0,y,0],0xd9a441);cx(caj,[1.25,.2,1.25],[0,3.95,0],0x3a2620);cx(caj,[1.25,.2,1.25],[0,5.35,0],0x3a2620);cx(caj,[1.6,.55,1.6],[0,5.7,0],0xb5432e,new T.ConeGeometry(.6,1,4).rotateY(Math.PI/4));for(const[a,b]of[[1,1],[1,-1],[-1,1],[-1,-1]])cx(caj,[.12,1.3,.12],[a*.52,4.65,b*.52],0x3a2620);
 const fogo=new T.Mesh(new T.BoxGeometry(.85,1.1,.85),new T.MeshBasicMaterial({color:0xffffff}));fogo.position.y=4.65;caj.add(fogo);
 const lt=new T.PointLight(0xff9a48,60,46,1.5);lt.position.y=4.65;caj.add(lt);
 const forma=(l,h)=>{const s=new T.Shape();s.moveTo(-l*.5,0);s.quadraticCurveTo(-l*1.15,h*.45,l*.75,h);s.quadraticCurveTo(l*1.05,h*.4,l*.5,0);return new T.ShapeGeometry(s,24);};
 const lam=[[1.5,9,0xff7a20,.55],[1.05,8,0xffb648,.8],[.55,6.6,0xfff2c8,1]].flatMap(([l,h,co,o])=>[0,Math.PI/2].map(r=>{const m=new T.Mesh(forma(l,h),new T.MeshBasicMaterial({color:co,transparent:true,opacity:o,side:T.DoubleSide,depthWrite:false,blending:T.AdditiveBlending}));m.position.y=5.4;m.rotation.y=r;caj.add(m);return m;}));
 const ponta=new T.Object3D();ponta.position.y=4.65;caj.add(ponta);g.userData.ponta=ponta;
 const e=new T.Euler(),qa=new T.Quaternion(),qb=new T.Quaternion();
 // P: y, c[x,y,z] tronco, h[x,y] cabeça, d[x,y,z] braço do cajado, e[x,y,z] outro braço, p[dir,esq] pernas, k[x,y,z] rumo do cajado em relação ao guardião
 g.userData.pose=(P,cara,t,vento,chama,luz=1)=>{desenha(cara);corpo.position.y=P.y;corpo.rotation.set(...P.c);cab.rotation.set(P.h[0],P.h[1],0);bd.rotation.set(...P.d);be.rotation.set(...P.e);pd.rotation.x=P.p[0];pe.rotation.x=P.p[1];
  qa.setFromEuler(corpo.rotation).multiply(qb.setFromEuler(bd.rotation)).invert();caj.quaternion.copy(qa.multiply(qb.setFromEuler(e.set(...P.k))));
  capa.forEach((l,j)=>l.forEach((p,i)=>{p.rotation.x=-(i?.16:.12)-vento*(i?.24:.5)+Math.sin(t*7-i*.9+j*.7)*(.05+vento*.1);}));
  fita.forEach((l,j)=>l.forEach((p,i)=>{p.rotation.x=-(i?.08:.5)-vento*(i?.12:.85)+Math.sin(t*8.5-i*.8+j*1.7)*(.09+vento*.15);p.rotation.z=Math.sin(t*5-i*.6+j*2)*.13+(i?0:(j?.2:-.2));}));
  const br=1.2+chama*.9+Math.sin(t*23)*.08;fogo.material.color.setRGB(1.35*br,.72*br,.26*br);lt.intensity=(55+chama*110)*luz;
  lam.forEach((m,i)=>{const k=Math.max(.001,chama*(1+.07*Math.sin(t*31+i*1.3)));m.scale.set(.5+.5*k,k,1);m.visible=chama>.02;m.position.x=0;});};
 return g;}
export function criarVento(){const g=new T.Group(),ps=[],aresta=new T.LineBasicMaterial({color:0x9fc4ff,transparent:true,opacity:.75});
 const pc=(s,o,r,c,m)=>{const q=new T.Mesh(new T.BoxGeometry(...s),m||mat(c,.35));q.castShadow=true;q.position.set(...o);q.rotation.set(...r);if(!m)q.add(new T.LineSegments(new T.EdgesGeometry(q.geometry),aresta));g.add(q);ps.push({q,o:q.position.clone(),r:q.rotation.clone(),i:ps.length});return q;};
 const cs=[0x46589a,0x3d4d8b,0x34427a,0x2c386a,0x252f5b,0x1e274c,0x181f3e,0x141a34];
 for(let i=0;i<8;i++){const w=3.6-i*.4,y=5.4-i*.72;pc([w,.78,1.9-i*.18],[0,y,0],[0,i*.13,0],cs[i]);}
 pc([2.9,2.8,2.2],[0,7.2,-.25],[0,0,0],0x3d4d8b);pc([3.4,.6,2.7],[0,8.7,-.2],[0,0,0],0x5468b0);pc([2.2,.5,2],[0,9.2,-.3],[.1,.3,0],0x46589a);pc([1.2,.5,1.2],[.3,9.7,-.6],[.2,.5,.2],0x34427a);
 for(const s of[-1,1]){pc([1.5,1.2,1.5],[s*2.6,5.9,0],[0,0,s*.3],0x5468b0);pc([1,1.6,1],[s*3.4,4.6,.5],[-.5,0,s*.35],0x3d4d8b);pc([1.1,1.1,1.1],[s*3.7,3.4,1.5],[-.9,0,s*.2],0x34427a);for(let k=-1;k<2;k++)pc([.24,1.2,.24],[s*3.7+k*.36,2.7,2.3],[-1.05,0,k*.2],0xcfe0ff);}
 const cv=document.createElement('canvas');cv.width=cv.height=256;const x=cv.getContext('2d');x.fillStyle='#e9eefc';x.fillRect(0,0,256,256);x.fillStyle='#b9c6e8';x.fillRect(0,214,256,42);x.fillStyle='#10142c';for(const[u,d]of[[72,1],[184,-1]]){x.beginPath();x.moveTo(u-42*d,86);x.lineTo(u+40*d,128);x.lineTo(u-30*d,140);x.fill();}x.strokeStyle='#5f7ad0';x.lineWidth=12;x.lineCap='round';for(const y of[170,196]){x.beginPath();x.moveTo(60,y);x.bezierCurveTo(110,y-26,150,y+26,196,y-6);x.stroke();}
 const tx=new T.CanvasTexture(cv);tx.colorSpace=T.SRGBColorSpace;pc([2.3,2.4,.4],[0,7.1,1.05],[0,0,0],0,new T.MeshStandardMaterial({map:tx,emissiveMap:tx,emissive:0xffffff,emissiveIntensity:.16,roughness:.6}));
 // redemoinho
 const rd=[];for(let i=0;i<6;i++){const m=new T.Mesh(new T.TorusGeometry(2.2+i*.5,.05+.02*(i%2),5,50,3.6+i*.25),new T.MeshBasicMaterial({color:0xbcd4ff,transparent:true,opacity:.55,depthWrite:false,blending:T.AdditiveBlending}));m.rotation.x=Math.PI/2;m.position.y=.6+i*1.15;g.add(m);rd.push(m);}
 const lz=new T.PointLight(0x7fa4ff,45,30,1.6);lz.position.set(0,6,5);g.add(lz);
 // preso: 0 solto, 1 congelado no ar; cai: segundos desde a explosão (<0 ainda inteiro)
 g.userData.anima=(t,preso,cai)=>{const v=1-preso;rd.forEach((m,i)=>{m.visible=cai<0&&preso<.98&&!g.userData.semAnel;m.rotation.z=t*(4+i*.5)*(i%2?1:-1);m.material.opacity=.55*v;});lz.intensity=cai<0?20:0;
  for(const{q,o,r,i}of ps){q.position.copy(o);q.rotation.copy(r);if(cai<0){q.position.x+=Math.sin(t*3+o.y*.8)*.18*v;q.rotation.y+=Math.sin(t*2.6+o.y*.7)*.2*v;if(preso>0){const a=i*2.4;q.position.x+=Math.cos(a)*.22*preso;q.position.y+=Math.sin(a*1.7)*.18*preso;q.rotation.z+=Math.sin(a)*.12*preso;}}
   else{const a=i*2.399,d=(1-Math.exp(-cai*3.2))*(7+(i*37%9))+cai*1.2,sb=Math.sin(i*1.7)*.9+.35;q.position.x+=Math.cos(a)*d;q.position.z+=Math.sin(a)*d*.8;q.position.y+=sb*d*.75-cai*cai*2.2;q.rotation.x+=cai*(2+i%4);q.rotation.z+=cai*(1.5+i%3);q.scale.setScalar(Math.max(.001,.75*(1-cai/1.7)));}
   if(cai<0)q.scale.setScalar(1);}};
 return g;}
