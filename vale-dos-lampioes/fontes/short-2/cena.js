// Prévia 3D do vale (three.js). Lê as peças exportadas por testes/exportar.py. Não é captura do Roblox.
import * as T from 'three';
import {Water} from 'three/addons/objects/Water.js';
import {EffectComposer} from 'three/addons/postprocessing/EffectComposer.js';
import {RenderPass} from 'three/addons/postprocessing/RenderPass.js';
import {UnrealBloomPass} from 'three/addons/postprocessing/UnrealBloomPass.js';
import {OutputPass} from 'three/addons/postprocessing/OutputPass.js';

const RUIDO=`
float h31(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
float vn(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
return mix(mix(mix(h31(i),h31(i+vec3(1,0,0)),f.x),mix(h31(i+vec3(0,1,0)),h31(i+vec3(1,1,0)),f.x),f.y),mix(mix(h31(i+vec3(0,0,1)),h31(i+vec3(1,0,1)),f.x),mix(h31(i+vec3(0,1,1)),h31(i+vec3(1,1,1)),f.x),f.y),f.z);}
float fbm(vec3 p){float a=.5,s=0.;for(int i=0;i<4;i++){s+=a*vn(p);p=p*2.03+7.1;a*=.5;}return s;}`;
const TIPO={Slate:1,Cobblestone:1,Rock:1,Concrete:0,Grass:2,Wood:3,WoodPlanks:3,Fabric:4,Neon:5,Ground:6,Mud:6,Sandstone:6,Glass:7,SmoothPlastic:0,Snow:0,Plaster:4,Metal:0};
const relogio={value:0};

function material(tipo,passo,instancia,extra={}){
  const m=new T.MeshStandardMaterial({roughness:[.7,.95,.95,.85,.9,.5,1,.25][tipo],vertexColors:!instancia,...extra});
  m.onBeforeCompile=s=>{
    s.uniforms.tempo=relogio;
    s.vertexShader=s.vertexShader.replace('#include <common>',`#include <common>
attribute vec3 aLuz;${instancia?'attribute vec3 aTam;':''}varying vec3 vL,vP,vO,vNw;${instancia?'':'attribute float aTipo;varying float vTipo;'}`)
    .replace('#include <begin_vertex>',`#include <begin_vertex>
vL=aLuz;${instancia?'vec4 pw=modelMatrix*instanceMatrix*vec4(position,1.);vO=position*aTam;vNw=normalize(mat3(instanceMatrix)*(normal/(aTam*aTam)));':'vec4 pw=modelMatrix*vec4(position,1.);vO=position;vNw=normal;vTipo=aTipo;'}vP=pw.xyz;`);
    s.fragmentShader=s.fragmentShader.replace('#include <common>',`#include <common>
uniform float tempo;varying vec3 vL,vP,vO,vNw;${instancia?'':'varying float vTipo;'}float alt=0.;${RUIDO}`)
    .replace('#include <color_fragment>',`#include <color_fragment>
{float tipo=${instancia?tipo+'.':'vTipo'};vec3 c=diffuseColor.rgb;
${passo<2?'':`
if(tipo>.5&&tipo<1.5){float f=fbm(vP*vec3(.22,.5,.22)),g=fbm(vP*1.3+9.),r=abs(vn(vP*vec3(.5,.28,.5)+fbm(vP*.6)*2.2)-.5);
 float fw=fwidth(r),fenda=smoothstep(.035+fw,.0,r)*(.035/(.035+fw*1.6))*smoothstep(.35,.6,vn(vP*.16));c*=.55+.62*f+.32*g;c*=1.-.55*fenda;c=mix(c,c*vec3(1.12,.93,.8),smoothstep(.5,.75,fbm(vP*.12+4.)));
 alt=vn(vP*vec3(.3,.6,.3))*1.5+vn(vP*.9)*.45-fenda*.35;${passo>=3?'float mu=smoothstep(.5,.85,vNw.y+.5*(fbm(vP*.5)-.5))*smoothstep(.36,.58,fbm(vP*.33+2.));c=mix(c,vec3(.09,.17,.05)*(.7+g),mu*.85);':''}}
else if(tipo>1.5&&tipo<2.5){float g=fbm(vP*2.4),f=fbm(vP*.3);c*=.5+.6*g+.45*f;alt=vn(vP*1.1)*.3;}
else if(tipo>2.5&&tipo<3.5){float g=vn(vO*vec3(.7,9.,9.)),k=vn(vO*vec3(2.,24.,24.));c*=.62+.45*g+.2*k;alt=g*.07;}
else if(tipo>3.5&&tipo<4.5){float g=vn(vP*9.);c*=.9+.16*g;}
else if(tipo>5.5&&tipo<6.5){float g=fbm(vP*1.2);c*=.55+.8*g;alt=g*.6;}
else if(tipo>6.5){float a=vn(vec3(vP.x*1.7,vP.y*.07+tempo*1.9,vP.z*.4)),b=vn(vec3(vP.x*5.,vP.y*.16+tempo*3.4,2.));c=mix(c*.42,vec3(1.),smoothstep(.3,.85,a*.62+b*.45));}`}
diffuseColor.rgb=c;}`)
    .replace('#include <normal_fragment_maps>',`#include <normal_fragment_maps>
{vec3 dx=dFdx(-vViewPosition),dy=dFdy(-vViewPosition);vec3 r1=cross(dy,normal),r2=cross(normal,dx);float d=dot(dx,r1);vec3 g=sign(d)*(dFdx(alt)*r1+dFdy(alt)*r2);float l=clamp(1.3-length(vViewPosition)/190.,.25,1.);if(abs(d)>1e-7)normal=normalize(abs(d)*normal-g*l);}`)
    .replace('#include <emissivemap_fragment>',`#include <emissivemap_fragment>
${tipo==5?'totalEmissiveRadiance+=diffuseColor.rgb*(vO.y>-9.&&vP.y>30.?1.1:1.3)*(1.-.35*smoothstep(.2,1.9,abs(vO.y)));':'totalEmissiveRadiance+=diffuseColor.rgb*vL;'}`);
  };
  m.customProgramCacheKey=()=>[tipo,passo,instancia].join();
  return m;
}

// Terreno em blocos de 4 studs, como no Roblox
function terreno(fills){
  const N=4,x0=-134,y0=-22,z0=-134,nx=68,ny=25,nz=66,F=new Float32Array(nx*ny*nz),K=new Uint8Array(nx*ny*nz),id=(x,y,z)=>x+nx*(y+ny*z);
  for(const f of fills){if(f.m==='Water')continue;const e=[f.t==='B'?f.sx/2:f.sx,f.t==='E'?f.sx:f.sy/2,f.t==='B'?f.sz/2:f.sx];
    const lo=[f.x-e[0]-4,f.y-e[1]-4,f.z-e[2]-4],hi=[f.x+e[0]+4,f.y+e[1]+4,f.z+e[2]+4],a=[x0,y0,z0],n=[nx,ny,nz];
    const i0=a.map((v,i)=>Math.max(0,Math.floor((lo[i]-v)/N))),i1=a.map((v,i)=>Math.min(n[i]-1,Math.ceil((hi[i]-v)/N)));
    for(let z=i0[2];z<=i1[2];z++)for(let y=i0[1];y<=i1[1];y++)for(let x=i0[0];x<=i1[0];x++){
      const p=[x0+x*N-f.x,y0+y*N-f.y,z0+z*N-f.z];let d;
      if(f.t==='B')d=Math.max(Math.abs(p[0])-e[0],Math.abs(p[1])-e[1],Math.abs(p[2])-e[2]);
      else if(f.t==='E')d=Math.hypot(...p)-f.sx;else d=Math.max(Math.hypot(p[0],p[2])-f.sx,Math.abs(p[1])-e[1]);
      const o=Math.min(1,Math.max(0,.5-d/N)),k=id(x,y,z);if(o>0){if(o>=.5||o>F[k])K[k]=TIPO[f.m]??0;F[k]=Math.max(F[k],o);}}}
  const V=[],C=[],TT=[],I=[],idx=new Int32Array(nx*ny*nz).fill(-1);
  for(let z=0;z<nz-1;z++)for(let y=0;y<ny-1;y++)for(let x=0;x<nx-1;x++){
    let q=[0,0,0],n=0;const s=[];for(let c=0;c<8;c++)s.push(F[id(x+(c&1),y+(c>>1&1),z+(c>>2))]-.5);
    for(let a=0;a<8;a++)for(const b of[1,2,4]){if(a&b)continue;const u=s[a],v=s[a|b];if((u>0)!==(v>0)){const t=u/(u-v);q[0]+=(a&1)+(b===1?t:0);q[1]+=(a>>1&1)+(b===2?t:0);q[2]+=(a>>2)+(b===4?t:0);n++;}}
    if(!n)continue;const cont={};for(let c=0;c<8;c++)if(s[c]>0){const k=K[id(x+(c&1),y+(c>>1&1),z+(c>>2))];cont[k]=(cont[k]||0)+1+(c>>1&1)*2;}
    const k=+Object.entries(cont).sort((a,b)=>b[1]-a[1])[0][0];idx[id(x,y,z)]=V.length/3;V.push(x0+(x+q[0]/n)*N,y0+(y+q[1]/n)*N,z0+(z+q[2]/n)*N);TT.push(k);}
  const quad=(a,b,c,d,v)=>{if(a<0||b<0||c<0||d<0)return;v?I.push(a,b,c,a,c,d):I.push(a,c,b,a,d,c);};
  for(let z=1;z<nz-1;z++)for(let y=1;y<ny-1;y++)for(let x=1;x<nx-1;x++){const a=F[id(x,y,z)]>.5;
    if(a!==F[id(x+1,y,z)]>.5)quad(idx[id(x,y-1,z-1)],idx[id(x,y,z-1)],idx[id(x,y,z)],idx[id(x,y-1,z)],a);
    if(a!==F[id(x,y+1,z)]>.5)quad(idx[id(x-1,y,z-1)],idx[id(x-1,y,z)],idx[id(x,y,z)],idx[id(x,y,z-1)],a);
    if(a!==F[id(x,y,z+1)]>.5)quad(idx[id(x-1,y-1,z)],idx[id(x,y-1,z)],idx[id(x,y,z)],idx[id(x-1,y,z)],a);}
  return{V,TT,I};
}

const semente=s=>()=>(s=(s*48271)%2147483647)/2147483647;
const CORES_T={0:[176,178,184],1:[112,100,104],2:[98,142,66],6:[112,86,68]};
const lin=(r,g,b)=>new T.Color().setRGB(r/255,g/255,b/255,T.SRGBColorSpace);

// viva=true: as luzes acendem e apagam pelo estado do quadro (veja cena.userData.aplicar)
export function criarCena(txt,passo,{normal},viva=false){
  const sitios=[],frio={value:0},acesas=[],tampas=[],halos=[];
  const cena=new T.Scene(),pecas=[],fills=[];
  txt=txt.split('\n').flatMap(l=>{const c=l.split('\t');if(c[0]!=='PECA'||c[2]!=='Truss')return[l]; // escada de treliça: 4 ripas e os degraus
    const o=[],a=+c[14]*Math.PI/180,q=(sx,sy,sz,x,y,z)=>{const k=[...c];k[2]='Block';k[3]=sx;k[4]=sy;k[5]=sz;k[6]=+c[6]+x*Math.cos(a)+z*Math.sin(a);k[7]=+c[7]+y;k[8]=+c[8]-x*Math.sin(a)+z*Math.cos(a);o.push(k.join('\t'));};
    for(const x of[-.85,.85])for(const z of[-.85,.85])q(.28,+c[4],.28,x,0,z);for(let y=-c[4]/2+1;y<c[4]/2;y+=2)for(const z of[-.85,.85])q(1.7,.24,.24,0,y,z);return o;}).join('\n');
  for(const l of txt.split('\n')){const c=l.split('\t');
    if(c[0]==='PECA')pecas.push({n:c[1],f:c[2],s:c.slice(3,6).map(Number),p:c.slice(6,9).map(Number),c:c.slice(9,12).map(Number),m:c[12],r:c.slice(13,16).map(Number),t:+c[16],g:c[17]});
    if(c[0]==='TERRA')fills.push({t:c[1],x:+c[2],y:+c[3],z:+c[4],sx:+c[5],sy:+c[6],sz:+c[7],m:c[8]});}
  const focos=passo>=6?pecas.filter(p=>p.m==='Neon'&&['Luz','Lampada','Olho','Janela'].includes(p.n)).map(p=>({p:p.p,a:p.n==='Luz'?17*p.s[0]/2.7:p.n==='Olho'?5:p.n==='Janela'?6:1.6})):[];
  const luzFixa=(x,y,z)=>{let s=0;for(const f of focos){const dx=x-f.p[0],dy=y-f.p[1],dz=z-f.p[2],d=dx*dx+dy*dy+dz*dz;if(d<700)s+=f.a/(d+7);}s=Math.min(s,2.2);return[s*1.15,s*.5,s*.14];};
  const luz=(x,y,z,m=1)=>{if(!viva)return luzFixa(x,y,z).map(v=>v*m);sitios.push({x,y,z,m});return[0,0,0];};
  const ligar=(ini,attr)=>{for(let i=ini;i<sitios.length;i++){sitios[i].a=attr;sitios[i].o=(i-ini)*3;}};
  // peças agrupadas por forma e material
  const bloco=new T.BoxGeometry(1,1,1),bola=new T.SphereGeometry(.5,20,14),cil=new T.CylinderGeometry(.5,.5,1,22).rotateZ(Math.PI/2);
  const grupos={},boiar=[];
  if(viva)for(const p of[...pecas])if(p.m==='Neon'&&['Luz','Lampada','Olho','Janela'].includes(p.n)){p.foco=focos.findIndex(f=>f.p===p.p);pecas.push({...p,foco:undefined,m:p.n==='Luz'?'Fabric':'SmoothPlastic',c:p.n==='Luz'?[150,132,112]:p.n==='Janela'?[58,52,66]:p.n==='Olho'?[84,78,88]:[128,122,124],s:p.s.map(v=>v*.97)});}
  for(const p of pecas){if(p.t>=1&&!(viva&&p.n==='Palpebra'))continue;let tipo=passo<2?0:(TIPO[p.m]??0);if(p.n==='Fio')continue;
    const f=p.f==='Ball'||p.f==='Elipse'?'E':p.f==='Cylinder'?'C':'B',k=f+tipo+(p.n==='AguaLisa'?'a':'')+(p.n==='Espuma'?'e':'');(grupos[k]??=[]).push(p);}
  const o=new T.Object3D();o.rotation.order='YXZ';
  for(const[k,L]of Object.entries(grupos)){const tipo=+k[1],m=material(tipo,passo,true,k[2]==='e'?{transparent:true,opacity:.75}:{}),I=new T.InstancedMesh(({E:bola,C:cil,B:bloco})[k[0]].clone(),m,L.length),al=[],at=[],ini=sitios.length;
    L.forEach((p,i)=>{o.position.set(...p.p);o.rotation.set(...p.r.map(v=>v*Math.PI/180));o.scale.set(...p.s);o.updateMatrix();I.setMatrixAt(i,o.matrix);I.setColorAt(i,lin(...p.c));at.push(...p.s);al.push(...luz(...p.p,p.g==='Lampioes'?.5:p.n==='Peca'&&p.g==='Coruja'?.8:1));if(p.foco>=0)acesas.push({I,i,p,b:o.matrix.clone()});if(p.n==='Palpebra')tampas.push({I,i,p});if(p.g==='Lampioes'&&p.p[1]<8&&p.n!=='')boiar.push([I,i,o.matrix.clone(),p.p,p.foco]);});
    I.geometry.setAttribute('aLuz',new T.InstancedBufferAttribute(new Float32Array(al),3));ligar(ini,I.geometry.attributes.aLuz);I.geometry.setAttribute('aTam',new T.InstancedBufferAttribute(new Float32Array(at),3));
    I.castShadow=tipo!==5&&tipo!==7&&k[2]!=='a';I.receiveShadow=true;I.frustumCulled=false;if(k[2]==='a')I.name='agua';cena.add(I);}
  if(fills.length){const{V,TT,I}=terreno(fills),g=new T.BufferGeometry(),c=[],l=[],ini=sitios.length;
    for(let i=0;i<TT.length;i++){c.push(...lin(...(passo<2?CORES_T[0]:CORES_T[TT[i]])).toArray());l.push(...luz(V[i*3],V[i*3+1],V[i*3+2]));}
    g.setAttribute('position',new T.Float32BufferAttribute(V,3));g.setAttribute('color',new T.Float32BufferAttribute(c,3));g.setAttribute('aLuz',new T.Float32BufferAttribute(l,3));ligar(ini,g.attributes.aLuz);g.setAttribute('aTipo',new T.Float32BufferAttribute(TT,1));g.setIndex(I);g.computeVertexNormals();
    const m=new T.Mesh(g,material(1,passo,false));m.castShadow=m.receiveShadow=true;cena.add(m);
    if(passo>=3){ // capim que o Roblox põe sozinho no material Grass
      const r=semente(5),nn=g.attributes.normal,mt=[],cc=[],ll=[],ini2=sitios.length;const a=new T.Vector3(),b=new T.Vector3(),d=new T.Vector3(),q=new T.Vector3();
      for(let i=0;i<I.length;i+=3){const t=[I[i],I[i+1],I[i+2]];if(t.filter(j=>TT[j]===2).length<2||nn.getY(t[0])<.45)continue;a.fromArray(V,t[0]*3);b.fromArray(V,t[1]*3);d.fromArray(V,t[2]*3);if(a.y<-.5)continue;
        const perto=a.z>-40?16:9;for(let k=0;k<perto;k++){let u=r(),v=r();if(u+v>1){u=1-u;v=1-v;}q.copy(a).addScaledVector(b.clone().sub(a),u).addScaledVector(d.clone().sub(a),v);if(q.y<.3)continue;
          o.position.copy(q);o.rotation.set((r()-.5)*.7,r()*6.3,(r()-.5)*.7);o.scale.set(.75+r()*.5,1+r()*1.3,1);o.updateMatrix();mt.push(o.matrix.clone());cc.push(lin(78+r()*60,128+r()*50,50+r()*24));ll.push(...luz(q.x,q.y+1,q.z));}}
      const fg=new T.BufferGeometry();fg.setAttribute('position',new T.Float32BufferAttribute([-.3,0,0,.3,0,0,0,1,.12,-.1,0,.26,.45,0,.1,.3,.75,.4,-.45,0,-.1,0,0,-.2,-.35,.8,-.3],3));fg.setAttribute('normal',new T.Float32BufferAttribute(Array(9).fill([0,1,0]).flat(),3));
      const mm=material(0,passo,true,{side:T.DoubleSide}),im=new T.InstancedMesh(fg,mm,mt.length);mt.forEach((x,i)=>{im.setMatrixAt(i,x);im.setColorAt(i,cc[i]);});fg.setAttribute('aLuz',new T.InstancedBufferAttribute(new Float32Array(ll),3));fg.setAttribute('aTam',new T.InstancedBufferAttribute(new Float32Array(mt.length*3).fill(1),3));ligar(ini2,fg.attributes.aLuz);im.frustumCulled=false;im.receiveShadow=true;cena.add(im);cena.userData.capim=mt.length;}}
  // céu
  const por=passo>=5,sol=new T.Vector3(...(por?[.42,.16,-.9]:[-.5,.9,.45])).normalize();
  const ceu=new T.Mesh(new T.SphereGeometry(900,32,20),new T.ShaderMaterial({side:T.BackSide,depthWrite:false,fog:false,uniforms:{tempo:relogio,sol:{value:sol},frio},vertexShader:'varying vec3 d;void main(){d=normalize(position);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
   fragmentShader:`uniform float tempo,frio;uniform vec3 sol;varying vec3 d;${RUIDO}void main(){vec3 n=normalize(d);float h=max(n.y,0.);vec3 c;${passo===0?'c=mix(vec3(.42,.7,1.),vec3(.16,.42,.9),h);':por?`
c=mix(vec3(.95,.27,.07),vec3(.6,.13,.14),smoothstep(.0,.2,h));c=mix(c,vec3(.17,.07,.25),smoothstep(.12,.46,h));c=mix(c,vec3(.05,.035,.16),smoothstep(.4,.9,h));
float s=max(dot(n,sol),0.);c+=vec3(1.,.5,.16)*(pow(s,7.)*.45+pow(s,60.)*.7+pow(s,900.)*4.);
vec2 q=n.xz/(n.y+.16);float k=fbm(vec3(q*1.25+vec2(tempo*.02,0.),1.)),e=fbm(vec3(q*1.25+sol.xz*.22+vec2(tempo*.02,0.),1.));float m=smoothstep(.46,.72,k)*smoothstep(.0,.12,h);
vec3 nu=mix(vec3(.17,.06,.19),vec3(.85,.3,.17),clamp((k-e)*3.+.55,0.,1.));nu=mix(nu,vec3(1.,.6,.32),pow(s,3.)*.6);c=mix(c,nu,m*.88);`:`float k=fbm(vec3(n.xz/(n.y+.25)*1.4,1.));c=mix(vec3(.5,.55,.6),vec3(.36,.42,.5),h)*(.86+.3*k);`}
${viva?'c=mix(c,mix(c,vec3(.42,.55,.95)*dot(c,vec3(.3,.59,.11)),.8)*.55,frio);':''}${passo===7?'float fr=dot(c,vec3(.3,.59,.11));c=mix(c,vec3(.42,.55,.95)*fr,.8)*.55;':''}gl_FragColor=vec4(c,1.);}`}));cena.add(ceu);
  cena.fog=passo===0?null:new T.FogExp2(passo===7?0x26304e:por?0x6e3140:0x8d99a4,por?.0028:.0026);
  const hemi=new T.HemisphereLight(...(passo===0?[0xdfeeff,0x8fa6c0,2.1]:passo===7?[0x7d96d8,0x2a3048,1.25]:por?[0x8f76c0,0x3a2838,1.15]:[0xd5e2f0,0x5d6060,1.8]));cena.add(hemi);
  const dl=new T.DirectionalLight(passo===7?0x86a4e0:por?0xff8a4a:0xffffff,passo===0?2.6:por?2.6:1.7);dl.position.copy(por?new T.Vector3(120,62,-46):new T.Vector3(-90,150,90));dl.target.position.set(0,5,-20);cena.add(dl.target);
  dl.castShadow=true;dl.shadow.mapSize.set(2048,2048);const sc=dl.shadow.camera;sc.left=sc.bottom=-125;sc.right=sc.top=125;sc.near=1;sc.far=420;dl.shadow.bias=-.0006;dl.shadow.normalBias=.5;cena.add(dl);
  let contra=null;if(por){const r=contra=new T.DirectionalLight(0xff9c7a,.8);r.position.set(-40,40,90);cena.add(r);}
  // água
  let agua=null;
  if(passo>=4){agua=new Water(new T.PlaneGeometry(240,240),{textureWidth:540,textureHeight:960,waterNormals:normal,sunDirection:sol,sunColor:passo===7?0x7f9ad8:por?0xff7a30:0xffffff,waterColor:por?0x0d0b1e:0x0b3a52,distortionScale:por?2.6:2.2,fog:true});agua.rotation.x=-Math.PI/2;agua.position.y=.02;agua.material.uniforms.size.value=5;cena.add(agua);}
  // névoa, vaga-lumes e brilho dos lampiões
  const cv=document.createElement('canvas');cv.width=cv.height=64;const g2=cv.getContext('2d'),gr=g2.createRadialGradient(32,32,0,32,32,32);gr.addColorStop(0,'#fff');gr.addColorStop(.35,'#ffffff66');gr.addColorStop(1,'#fff0');g2.fillStyle=gr;g2.fillRect(0,0,64,64);const mancha=new T.CanvasTexture(cv);
  const r=semente(9),nevoa=[],vagas=[];
  if(passo>=4)for(const[x,w]of[[-8,26],[30,28]])for(let i=0;i<11;i++){const s=new T.Sprite(new T.SpriteMaterial({map:mancha,color:por?0xffc4b4:0xffffff,transparent:true,opacity:.17,depthWrite:false}));s.scale.set(22,13,1);s.userData=[x+(r()-.5)*w*1.2,r()*6.3,-79+r()*8];nevoa.push(s);cena.add(s);}
  if(passo>=6){for(let i=0;i<70;i++){const petala=i>54,s=new T.Sprite(new T.SpriteMaterial({map:mancha,color:petala?0xff9cc4:0xffc05a,transparent:true,depthWrite:false,blending:petala?T.NormalBlending:T.AdditiveBlending}));s.scale.setScalar(petala?.5:.75);s.userData=petala?[30+r()*14,r()*20,r()*14-7,1]:[(r()-.5)*90,2+r()*16,48-r()*100,0,r()*6.3];vagas.push(s);cena.add(s);}
    for(const f of focos)if(f.a>5){const s=new T.Sprite(new T.SpriteMaterial({map:mancha,color:0xff8a30,transparent:true,opacity:.22,depthWrite:false,blending:T.AdditiveBlending}));s.position.set(...f.p);s.scale.setScalar(f.a*.75);cena.add(s);halos.push([s,focos.indexOf(f)]);}}
  cena.userData.mover=t=>{for(const s of nevoa){const[x,f,z]=s.userData;s.position.set(x+Math.sin(t*.4+f)*3,4+Math.sin(t*.6+f*2)*1.6,z);}
    for(const s of vagas){const[x,y,z,p,f]=s.userData;if(p)s.position.set(x+Math.sin(t+y)*1.2,2+((y-t*1.6)%18+18)%18,z);else{s.position.set(x+Math.sin(t*.5+f)*2,y+Math.sin(t*.8+f*3)*1.2,z+Math.cos(t*.4+f)*2);s.material.opacity=(.55+.45*Math.sin(t*2+f*5))*(1-.8*(cena.userData.frio||0));}}
    const m=new T.Matrix4(),us=new Set();for(const[I,i,b,p,f]of boiar)if(p[1]<7.5&&!(Math.abs(p[0])<7&&p[2]>41)){const q=pecas.length&&Math.round(p[0]/7)*1.7+Math.round(p[2]/7);m.copy(b);m.elements[13]+=Math.sin(t*1.1+q)*.2;if(viva&&f>=0&&!(kAtual[f]>.01))m.scale(zero);I.setMatrixAt(i,m);us.add(I);}us.forEach(I=>I.instanceMatrix.needsUpdate=true);
    if(agua)agua.material.uniforms.time.value=t*.55;};
  // contas de luz já prontas por lampião: cada quadro só soma o que mudou
  const zero=new T.Vector3(0,0,0),kAtual=new Float32Array(focos.length),soma=new Float32Array(sitios.length),alcance=focos.map(()=>[]);
  if(viva)for(let i=0;i<sitios.length;i++){const s=sitios[i];for(let f=0;f<focos.length;f++){const F=focos[f],d=(s.x-F.p[0])**2+(s.y-F.p[1])**2+(s.z-F.p[2])**2;if(d<700)alcance[f].push(i,F.a/(d+7));}}
  cena.userData.focos=focos;
  const mc=(a,b,k)=>new T.Color(a).lerp(new T.Color(b),k),M=new T.Matrix4();
  cena.userData.aplicar=({k,frio:fr,olhos})=>{const mexeu=new Set(),attrs=new Set();
    for(let f=0;f<focos.length;f++){const dk=k[f]-kAtual[f];if(Math.abs(dk)<1e-4)continue;const A=alcance[f];for(let j=0;j<A.length;j+=2){soma[A[j]]+=dk*A[j+1];mexeu.add(A[j]);}kAtual[f]=k[f];}
    for(const i of mexeu){const s=sitios[i],v=Math.max(0,Math.min(soma[i],2.2))*s.m,a=s.a.array;a[s.o]=v*1.15;a[s.o+1]=v*.5;a[s.o+2]=v*.14;attrs.add(s.a);}attrs.forEach(a=>a.needsUpdate=true);
    for(const{I,i,p,b}of acesas){const v=kAtual[p.foco];M.copy(b);if(v<=.01)M.scale(zero);I.setMatrixAt(i,M);I.setColorAt(i,lin(...p.c).multiplyScalar(Math.max(.001,v)));I.instanceMatrix.needsUpdate=true;I.instanceColor.needsUpdate=true;}
    for(const[s,f]of halos)s.material.opacity=.22*kAtual[f];
    for(const{I,i,p}of tampas){o.position.set(p.p[0],p.p[1]+2.7*olhos,p.p[2]);o.rotation.set(...p.r.map(v=>v*Math.PI/180));const y=p.f==='Elipse'?p.s[1]+(.3-p.s[1])*olhos:p.s[1];o.scale.set(p.s[0],y,p.s[2]);if(olhos>.99)o.scale.set(0,0,0);o.updateMatrix();I.setMatrixAt(i,o.matrix);I.instanceMatrix.needsUpdate=true;}
    frio.value=fr;cena.fog.color.copy(mc(0x6e3140,0x26304e,fr));hemi.color.copy(mc(0x8f76c0,0x7d96d8,fr));hemi.groundColor.copy(mc(0x3a2838,0x2a3048,fr));dl.color.copy(mc(0xff8a4a,0x86a4e0,fr));dl.intensity=2.6-.7*fr;contra.color.copy(mc(0xff9c7a,0x5a78b8,fr));
    if(agua)agua.material.uniforms.sunColor.value.copy(mc(0xff7a30,0x7f9ad8,fr));cena.userData.frio=fr;};
  cena.userData.info={triangulos:0,pecas:pecas.length};if(!viva)cena.add(boneco(passo,luz));
  return cena;
}

// personagem próprio, só para dar escala na prévia
function boneco(passo,luz){const g=new T.Group(),l=luz(0,5,45);
  const p=(s,o,c,geo)=>{const m=new T.Mesh(geo||new T.BoxGeometry(...s),new T.MeshStandardMaterial({color:passo===1?0xb0b2b8:c,roughness:.8}));m.material.emissive=new T.Color(l[0]*.035,l[1]*.03,l[2]*.03);if(geo)m.scale.set(...s);m.position.set(...o);m.castShadow=m.receiveShadow=true;g.add(m);return m;};
  p([.92,2,.95],[-.5,1,0],0x2c3a5c);p([.92,2,.95],[.5,1,0],0x2c3a5c);p([2,2,1],[0,3,0],0x1f7a78);p([.92,2,.95],[-1.5,3,0],0x1f7a78);const br=p([.92,2,.95],[1.5,3.45,-.5],0x1f7a78);br.rotation.x=1.1;p([.9,.5,.9],[-1.5,1.8,0],0xe8b58c);
  p([1.2,1.2,1.2],[0,4.62,0],0xe8b58c);
  if(passo>0){const cy=new T.CylinderGeometry(.5,.5,1,28),co=new T.ConeGeometry(.5,1,28);p([3.3,.95,3.3],[0,5.5,0],0xd9b068,co);p([3.36,.12,3.36],[0,5.04,0],0xa9803f,cy);p([1.34,.7,1.34],[0,4.9,0],0x3a2620);p([1.5,1.5,.75],[0,3.1,.82],0x8a5a34);p([1.52,.5,.8],[0,3.62,.84],0x6d4428);p([1.7,.55,.55],[0,4.05,.8],0xc65a3c,new T.CylinderGeometry(.5,.5,1,14).rotateZ(Math.PI/2));}
  else p([1.5,.4,1.5],[0,5.4,0],0xd9b068);
  g.position.set(-.6,2.72,45.5);g.rotation.y=.06;return g;}

export function motor(w,h){
  const R=new T.WebGLRenderer({antialias:true,preserveDrawingBuffer:true});R.setSize(w,h);R.shadowMap.enabled=true;R.shadowMap.type=T.PCFSoftShadowMap;R.toneMapping=T.ACESFilmicToneMapping;
  const n=256,d=new Uint8Array(n*n*4),H=(x,y)=>{let s=0;for(const[a,b,f,k]of[[1,2,0,1],[3,-1,1,.7],[-2,5,2,.5],[7,3,3,.32],[-6,8,4,.25],[11,-7,5,.2],[5,13,6,.16],[-14,9,1,.12],[17,12,2,.1]])s+=k*Math.sin(6.28318*(a*x+b*y)/n+f+1.3*Math.sin(6.28318*(b*x-a*y)/n*.5*2));return s;};
  for(let y=0;y<n;y++)for(let x=0;x<n;x++){const v=new T.Vector3((H(x-1,y)-H(x+1,y))*1.5,(H(x,y-1)-H(x,y+1))*1.5,1).normalize(),i=(x+y*n)*4;d[i]=v.x*127+128;d[i+1]=v.y*127+128;d[i+2]=v.z*127+128;d[i+3]=255;}
  const normal=new T.DataTexture(d,n,n);normal.wrapS=normal.wrapT=T.RepeatWrapping;normal.magFilter=T.LinearFilter;normal.minFilter=T.LinearMipmapLinearFilter;normal.generateMipmaps=true;normal.needsUpdate=true;
  const cam=new T.PerspectiveCamera(60,w/h,.5,1200);
  const alvo=new T.WebGLRenderTarget(w,h,{type:T.HalfFloatType,samples:4}),comp=new EffectComposer(R,alvo),rp=new RenderPass(null,cam),bl=new UnrealBloomPass(new T.Vector2(w/2,h/2),.5,.6,.72);comp.addPass(rp);comp.addPass(bl);comp.addPass(new OutputPass());
  return{R,cam,normal,quadro(cena,passo,t){relogio.value=t;cena.userData.mover(t);rp.scene=cena;bl.enabled=passo>=5;R.toneMappingExposure=passo===0?.95:passo>=5?1:1;comp.render();}};
}
