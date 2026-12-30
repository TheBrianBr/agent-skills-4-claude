// Boneco do vale articulado: corre, pula, olha e acena, com um lampião na mão. Pés no y=0, olha para -z.
import * as T from 'three';
export function criarAtor(){const g=new T.Group(),mat=(c,e=0)=>new T.MeshStandardMaterial({color:c,roughness:.8,emissive:c,emissiveIntensity:e});
 const cx=(pai,s,o,c,geo)=>{const m=new T.Mesh(geo||new T.BoxGeometry(...s),mat(c,.06));if(geo)m.scale.set(...s);m.position.set(...o);m.castShadow=true;pai.add(m);return m;};
 const piv=(pai,x,y,z=0)=>{const p=new T.Group();p.position.set(x,y,z);pai.add(p);return p;};
 const corpo=piv(g,0,2),pd=piv(corpo,.5,0),pe=piv(corpo,-.5,0);for(const p of[pd,pe]){cx(p,[.94,1.5,.96],[0,-.75,0],0x34466e);cx(p,[.98,.52,1.05],[0,-1.74,-.04],0x5a3a28);}
 cx(corpo,[2,2,1],[0,1,0],0x1f8a86);cx(corpo,[2.04,.3,1.04],[0,.2,0],0x7a4a2c);cx(corpo,[.5,1.7,.06],[0,1.1,-.52],0xf0d9a8);
 cx(corpo,[1.5,1.5,.75],[0,1.1,.85],0x8a5a34);cx(corpo,[1.52,.5,.8],[0,1.62,.87],0x6d4428);cx(corpo,[1.7,.55,.55],[0,2.05,.85],0xc65a3c,new T.CylinderGeometry(.5,.5,1,14).rotateZ(Math.PI/2));
 const bd=piv(corpo,1.5,1.7),be=piv(corpo,-1.5,1.7);for(const b of[bd,be]){cx(b,[.92,1.5,.95],[0,-.45,0],0x1f8a86);cx(b,[.88,.5,.9],[0,-1.44,0],0xe8b58c);}
 const cab=piv(corpo,0,2);const cv=document.createElement('canvas');cv.width=cv.height=256;const x=cv.getContext('2d'),tex=new T.CanvasTexture(cv);tex.colorSpace=T.SRGBColorSpace;
 const pele=mat(0xf0bd94,.1),rosto=new T.MeshStandardMaterial({map:tex,roughness:.8,emissiveMap:tex,emissive:0xffffff,emissiveIntensity:.12});
 const c=new T.Mesh(new T.BoxGeometry(1.3,1.25,1.2),[pele,pele,pele,pele,pele,rosto]);c.position.y=.62;c.castShadow=true;cab.add(c);cx(cab,[1.42,.5,1.32],[0,1.05,.02],0x3a2620);
 const cone=new T.ConeGeometry(.5,1,28),cil=new T.CylinderGeometry(.5,.5,1,28);cx(cab,[3.3,1,3.3],[0,1.62,0],0xe2ba70,cone);cx(cab,[3.36,.12,3.36],[0,1.12,0],0xa9803f,cil);
 let cara='';const desenha=n=>{if(n===cara)return;cara=n;x.fillStyle='#f0bd94';x.fillRect(0,0,256,256);x.fillStyle='#ff9d7a66';for(const u of[44,212]){x.beginPath();x.arc(u,168,20,0,7);x.fill();}
  for(const u of[80,176]){if(n==='feliz'){x.strokeStyle='#2a1a1e';x.lineWidth=13;x.lineCap='round';x.beginPath();x.arc(u,134,20,Math.PI*1.1,Math.PI*1.9);x.stroke();}else{x.fillStyle='#2a1a1e';x.beginPath();x.ellipse(u,126,n==='uau'?22:17,n==='uau'?30:25,0,0,7);x.fill();x.fillStyle='#fff';x.beginPath();x.arc(u+6,115,7,0,7);x.fill();}}
  x.fillStyle='#7a2a2e';x.beginPath();if(n==='uau')x.ellipse(128,194,18,24,0,0,7);else{x.arc(128,172,30,0,Math.PI);}x.fill();tex.needsUpdate=true;};desenha('normal');
 // lampião
 const lamp=piv(bd,0,-1.6);cx(lamp,[.12,.6,.12],[0,-.2,0],0x4a322a);cx(lamp,[1.05,.16,1.05],[0,-.5,0],0x4a322a);cx(lamp,[1.05,.16,1.05],[0,-1.6,0],0x4a322a);const fogo=new T.Mesh(new T.BoxGeometry(.78,.95,.78),new T.MeshBasicMaterial({color:new T.Color(1.5,.74,.24)}));fogo.position.y=-1.05;lamp.add(fogo);
 const pl=new T.PointLight(0xff9a48,38,30,1.7);pl.position.y=-1;lamp.add(pl);
 // modo: corre (fase em ciclos), pula (0 a 1), para, festa
 g.userData.pose=({modo,f=0,cara='normal',olhar=0,inclina=0})=>{desenha(cara);const s=Math.sin(f*Math.PI*2),c2=Math.cos(f*Math.PI*2);corpo.position.y=2;corpo.rotation.set(0,0,0);cab.rotation.set(0,olhar,0);
  if(modo==='corre'){pd.rotation.x=s*.95;pe.rotation.x=-s*.95;be.rotation.x=s*.95;be.rotation.z=-.08;bd.rotation.set(1.15-s*.12,0,.1);corpo.position.y=2+Math.abs(c2)*.22;corpo.rotation.x=-.13;corpo.rotation.y=s*.07;}
  else if(modo==='pula'){const a=Math.sin(f*Math.PI);pd.rotation.x=.75*a;pe.rotation.x=-.65*a;be.rotation.set(-.4*a,0,-1.35*a);bd.rotation.set(1.15+.5*a,0,.25*a);corpo.rotation.x=-.12*a;corpo.position.y=2-(f>.9?(f-.9)*3:0);}
  else if(modo==='festa'){pd.rotation.x=pe.rotation.x=0;bd.rotation.set(2.75,0,.25+s*.12);be.rotation.set(2.75,0,-.3-s*.25);corpo.position.y=2+Math.max(0,s)*.5;}
  else{pd.rotation.x=pe.rotation.x=0;be.rotation.set(0,0,-.06-.03*s);bd.rotation.set(1.2,0,.08);corpo.position.y=2+s*.03;}
  lamp.rotation.x=-bd.rotation.x-corpo.rotation.x+s*.12;cab.rotation.x=inclina;};
 return g;}
