"""Trilha e efeitos do Short do guardião, por síntese, no quadro exato. Uso: python3 som.py PASTA_sons-do-estudio PASTA_sons_do_vale"""
import sys,subprocess,wave
from pathlib import Path
import numpy as np
P,V=map(Path,sys.argv[1:3]);sys.path.insert(0,str(P/'scripts'))
import gerar as g
R,hz,tom=g.R,g.hz,g.tom;D=14.4;N=int(D*R);B=.6;mus=np.zeros((N,2));fx=np.zeros((N,2))
def poe(c,t,x,v=1.,pan=0.):
    a=int(t*R);x=x if x.ndim==2 else np.stack([x*(1-max(0,pan)),x*(1+min(0,pan))],1);x=x[:max(0,N-a)];c[a:a+len(x)]+=x*v
def le(p,k=1.):
    r=subprocess.run(['ffmpeg','-v','error','-i',str(p),'-af',f'aresample={R},asetrate={int(R*k)},aresample={R}','-ac','2','-f','f32le','-'],capture_output=True,check=True).stdout
    x=np.frombuffer(r,'f4').reshape(-1,2).astype(float);return x/np.abs(x).max()
def corda(n,d=1.6):
    x=g.tempo(d);f=hz(n);return sum(np.sin(2*np.pi*f*k*x)/k**1.25*np.exp(-(1.8+1.1*k)*x) for k in range(1,8))*np.minimum(1,x/.004)*np.minimum(1,(d-x)/.02)
def pad(ns,d):
    x=g.tempo(d);e=np.minimum(1,x/.12)*np.minimum(1,(d-x)/.25);return np.stack([e*sum(np.sin(2*np.pi*hz(n)*q*x)+.35*np.sin(4*np.pi*hz(n)*q*x) for n in ns) for q in(1,1.004)],1)
taiko=lambda v=1:tom(120,.5,'seno',9,fim=48)*v+g.ruido(.5,45,200,1500)*.25*v
choc=lambda:g.ruido(.09,55,5000,12000);clap=lambda:g.ruido(.16,26,900,6500)
norm=lambda x:x/np.abs(x).max()
vento=lambda d,a=250,b=1700:norm(g.ruido(d,.01,a,b))
def boom(t,v,agudo=.35):poe(fx,t,tom(92,1.7,'seno',2.8,fim=32),v);poe(fx,t,g.ruido(1.6,3.6,1800,10000),agudo*v);poe(fx,t,taiko(),v*.8)
def lamina(t,v):x=g.tempo(.9);poe(fx,t,sum(np.sin(2*np.pi*f*x)*np.exp(-q*x) for f,q in((2310,5),(3470,7),(5120,9),(6890,12)))/3,v);poe(fx,t-.05,norm(g.ruido(.24,9,1500,9000,ataque=.05)),v*2)
rg=np.random.default_rng(5)
def vidro(t,n,espalha,v):
    for _ in range(n):f=rg.uniform(2200,7200);q=t+rg.exponential(espalha);poe(fx,q,tom(f,.35,'sino',rg.uniform(12,26)),v*rg.uniform(.3,1),rg.uniform(-.8,.8)) if q<D-.4 else None
# 0 a 2,4 s: vento e tensão em lá menor
x=vento(2.7);t=np.arange(len(x))/R;poe(fx,0,x*np.clip(1.05-t/2.6,0,1)*(.7+.3*np.sin(2*np.pi*1.5*t)),.62)
poe(mus,0,pad((33,40,45),2.4),.10);poe(mus,1.2,pad((52,),1.2),.05)
for q,v in((0,.95),(.9,.35),(1.2,.75),(1.8,.4)):poe(mus,q,taiko(),v)
for q in(1.5,1.65,1.8,1.95,2.1,2.175,2.25,2.325):poe(mus,q,tom(75,.12,'seno',22,fim=50),.28+.2*(q-1.5))
for i,n in enumerate((69,72,71,64)):poe(mus,i*.3,corda(n),.24,.2)
poe(mus,1.35,corda(76,1.2),.22)
# golpe, rachaduras em três passos, quebra
lamina(2.4,.34);boom(2.4,.75,.3)
for q,v in((2.7,.5),(3.0,.62),(3.3,.8)):poe(fx,q,norm(g.ruido(.22,24,1200,8000)),v*.62);poe(fx,q,taiko(),v*.7);vidro(q,int(14*v),.06,.10)
x=vento(.9,1500,9000)*np.linspace(0,1,int(.9*R))**2.4;poe(fx,2.7,x,.3)
boom(3.6,1.,.5);vidro(3.6,90,.35,.13);poe(fx,3.6,le(P/'efeitos/gelo-quebrando.ogg'),.42)
# 3,6 a 7,2 s: música abre em lá maior e cresce
AC=[(45,52,57,61),(42,49,54,57),(50,57,62,66),(40,52,56,59)];MEL=[[81,85,88,93],[90,88,85,81],[86,90,93,90],[92,88,95,88]]
def comp(T,k,nivel,ate):
    a=AC[k%4]
    for b in range(4):
        q=T+b*B
        if q>=ate-.01:break
        poe(mus,q,taiko(),.62 if b in(0,2) else .32)
        if b in(1,3):poe(mus,q,clap(),.34)
        for h in range(4 if nivel>2 else 2):poe(mus,q+h*B/(4 if nivel>2 else 2),choc(),.10 if h%2 else .06,.25)
        poe(mus,q,tom(hz(a[0]-12 if a[0]>44 else a[0]),B*.95,'triangulo',3),.32)
        for h in range(4):poe(mus,q+h*B/4,corda(a[[0,2,1,3][h]]+12,.9),.14,-.35+.2*h)
        poe(mus,q,corda(MEL[k%4][b]),.28,.15)
        if nivel>2:poe(mus,q+B/2,corda(MEL[k%4][(b+1)%4]-12),.15,-.2)
    poe(mus,T,pad(a,min(4*B,ate-T)),.03*nivel)
comp(3.6,0,2,5.4);comp(5.4,2,2.6,6.6);comp(6.6,3,3,7.2)
poe(fx,4.0,le(V/'coruja.ogg'),.42)
# chamas: 46 notas que sobem; a carga ronca
lp=V/'lampiao.ogg';ESC=[69,71,73,76,78,81,83,85,88,90,93,95,97];nt={n:le(lp,2**((n-81)/12)) for n in ESC}
for j in range(46):poe(fx,5.5+j/46+.5,nt[ESC[min(12,j*13//46)]],.11,.6*np.sin(j*2.4));poe(fx,5.5+j/46,norm(g.ruido(.3,7,600,3500,ataque=.12)),.05,.6*np.cos(j))
x=g.tempo(1.6);poe(fx,5.65,np.sin(2*np.pi*np.cumsum(60*2**(x*1.5))/R)*(x/1.6)**1.6,.42);y=vento(1.6,300,3000)*(x[:int(1.6*R)]/1.6)**2;poe(fx,5.65,y,.35)
# salto: quase silêncio com o ar subindo; golpe
poe(fx,7.2,le(P/'efeitos/pulo.ogg',.7),.45);poe(fx,7.2,taiko(),.7);x=vento(.55,700,6000);poe(fx,7.24,x*np.linspace(.2,1,len(x))**2,.34)
lamina(7.76,.4);boom(7.8,1.25,.5);poe(fx,7.8,le(P/'efeitos/trovao.ogg'),.35)
for n in(45,57,64,69,73,76):poe(mus,7.8,corda(n,2.6),.2)
# calma: poucas notas, água e um coração
for q,n in((8.7,81),(9.3,85),(9.6,83),(10.05,76)):poe(mus,q,corda(n,2),.30,.15)
poe(mus,8.5,pad((45,52),2.0),.05)
for q in(8.9,9.0,9.8,9.9):poe(fx,q,tom(58,.22,'seno',14,fim=42),.42)
x=vento(2.0,120,700);poe(fx,8.5,x*np.sin(np.pi*np.linspace(0,1,len(x))),.10)
poe(fx,10.36,tom(1750,.3,'sino',16),.14) # o cajado toca a água
boom(10.5,1.2,.45);vidro(10.5,80,.3,.12);poe(fx,10.5,le(P/'efeitos/explosao.ogg'),.3)
for j in range(46):poe(fx,10.65+j*.018+.2,nt[ESC[min(12,j*13//46)]],.07,.6*np.sin(j*2.4))
comp(10.5,2,3,12.0);comp(12.0,0,3,14.1)
for n in(57,64,69,73,76,81):poe(mus,12.0,corda(n,2.4),.12)
x=vento(.55);poe(fx,13.85,x*np.linspace(0,1,len(x))**1.3,.5)
def sala(c):
    y=c.copy()
    for d,v in((.09,.22),(.19,.12)):k=int(d*R);y[k:]+=v*c[:-k,::-1]
    return y
e=np.ones(N);a,b=int(7.24*R),int(7.8*R);e[a:b]=.12;e[a-400:a]=np.linspace(1,.12,400)
mus=sala(mus)*e[:,None];fx=sala(fx);o=np.tanh((mus*.95+fx)*.78);o[-int(.03*R):]*=np.linspace(1,0,int(.03*R))[:,None]
w=wave.open('som.wav','wb');w.setnchannels(2);w.setsampwidth(2);w.setframerate(R);w.writeframes((o/np.abs(o).max()*.9*32767).astype('<i2').tobytes());w.close()
