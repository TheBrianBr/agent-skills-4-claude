"""Trilha e efeitos do Short, por síntese, no quadro exato. Uso: python3 som.py PASTA_sons-do-estudio PASTA_sons_do_vale"""
import sys,subprocess,wave
from pathlib import Path
import numpy as np
P,V=map(Path,sys.argv[1:3]);sys.path.insert(0,str(P/'scripts'))
import gerar as g
R,hz,tom=g.R,g.hz,g.tom;D=18;N=D*R;B=.6;mus=np.zeros((N,2));fx=np.zeros((N,2))
def poe(c,t,x,v=1.,pan=0.):
    a=int(t*R);x=x if x.ndim==2 else np.stack([x*(1-max(0,pan)),x*(1+min(0,pan))],1);x=x[:max(0,N-a)];c[a:a+len(x)]+=x*v
def le(p,tomv=1.):
    r=subprocess.run(['ffmpeg','-v','error','-i',str(p),'-af',f'aresample={R},asetrate={int(R*tomv)},aresample={R}','-ac','2','-f','f32le','-'],capture_output=True,check=True).stdout
    x=np.frombuffer(r,'f4').reshape(-1,2).astype(float);return x/np.abs(x).max()
def corda(n,d=1.6):
    x=g.tempo(d);f=hz(n);return sum(np.sin(2*np.pi*f*k*x)/k**1.25*np.exp(-(1.8+1.1*k)*x) for k in range(1,8))*np.minimum(1,x/.004)*np.minimum(1,(d-x)/.02)
def pad(ns,d):
    x=g.tempo(d);e=np.minimum(1,x/.12)*np.minimum(1,(d-x)/.25);return np.stack([e*sum(np.sin(2*np.pi*hz(n)*q*x)+.35*np.sin(4*np.pi*hz(n)*q*x) for n in ns) for q in(1,1.004)],1)
taiko=lambda v=1:tom(120,.5,'seno',9,fim=48)*v+g.ruido(.5,45,200,1500)*.25*v
choc=lambda:g.ruido(.09,55,5000,12000)
clap=lambda:g.ruido(.16,26,900,6500)
AC=[(45,52,57,61),(42,49,54,57),(50,57,62,66),(40,52,56,59)]  # lá, fá#m, ré, mi
MEL=[[81,85,88,85],[81,78,81,85],[86,85,81,78],[83,80,83,88]]
# 0 a 1,2 s: vale aceso; o vento leva a música embora
for i,n in enumerate([81,85,88,93,88,85,81,76]):poe(mus,i*.15,corda(n),.30*max(0,1-i*.1),.3*(-1)**i)
poe(mus,0,pad(AC[0],1.9)*np.linspace(1,0,int(R*1.9))[:,None],.07);poe(fx,0,taiko(),.7)
x=g.ruido(2.5,.01,250,1700);t=np.arange(len(x))/R;poe(fx,0,x/np.abs(x).max()*np.sin(np.pi*np.minimum(1,(t+.35)/2.6))**1.2*(.75+.25*np.sin(2*np.pi*1.7*t)),.62)
for q in(1.1,1.3,1.45,1.62,1.75):poe(fx,q,tom(900-300*(q-1),.12,'triangulo',20,fim=260),.16)
# escuro: zumbido grave e o ronco da coruja
poe(mus,2.1,pad((33,40),1.5),.13);poe(fx,2.4,taiko(),.5)
x=g.tempo(1.0);poe(fx,2.5,(np.sin(2*np.pi*np.cumsum(95+25*np.sin(np.pi*x))/R)*(.6+.4*np.sign(np.sin(2*np.pi*27*x))))*np.sin(np.pi*x)**1.3,.4)
# 3,6 a 13,2 s: cresce a cada cena; 13,2 a 14,1 é silêncio; 14,1 s abre tudo
def compasso(T,k,nivel,ate):
    a=AC[k%4]
    for b in range(4):
        s=T+b*B
        if s>=ate-.01:break
        poe(mus,s,taiko(),.62 if b in(0,2) else (.3 if nivel>1 else 0))
        if nivel>1 and b in(1,3):poe(mus,s,clap(),.34)
        for h in range(4 if nivel>2 else 2):poe(mus,s+h*B/(4 if nivel>2 else 2),choc(),.10 if h%2 else .06,.25)
        poe(mus,s,tom(hz(a[0]-12 if a[0]>44 else a[0]),B*.95,'triangulo',3),.30)
        for h in range(4):poe(mus,s+h*B/4,corda(a[[0,2,1,3][h]]+12,.9),.13,-.35+.2*h)
        if nivel>1:poe(mus,s,corda(MEL[k%4][b]),.26,.15)
        if nivel>2:poe(mus,s+B/2,corda(MEL[k%4][(b+1)%4]+(0 if b%2 else 7 if MEL[k%4][(b+1)%4]<84 else 0)),.13,-.2)
    poe(mus,T,pad(a,min(4*B,ate-T)),.028*nivel)
for i in range(4):compasso(3.6+i*2.4,i,[1,2,2.5,3][i],13.2)
x=g.ruido(1.5,.01,1500,9000);x=x/np.abs(x).max()*np.linspace(0,1,len(x))**2.2;poe(fx,11.7,x,.34)
poe(fx,13.35,tom(52,.7,'seno',1.5),.35) # um tremor no quase silêncio
compasso(14.1,2,3,16.5);compasso(16.5,0,3,17.9)
poe(fx,14.1,tom(95,1.6,'seno',3,fim=36),.95);poe(fx,14.1,g.ruido(1.8,3.2,2500,11000),.42)
for n in(57,64,69,73,76,81,88):poe(fx,14.1,corda(n,2.4),.17)
# lampiões: nota sobe conforme acendem
L=[5.12]+[5.15+k*.045 for k in range(5)]+[5.4+k*B for k in range(5)]+[7.95+k*.15 for k in range(11)]+[9.6]+[11.55+k*.0705 for k in range(21)];L=[q for q in L if q<13.2];ESC=[69,71,73,76,78,81,83,85,88,90,93,95,97]
lamp=le(V/'lampiao.ogg');base=81
for i,q in enumerate(L):
    n=ESC[min(12,int(i/len(L)*13))];poe(fx,q,le(V/'lampiao.ogg',2**((n-base)/12)),.25 if i<11 else .13,.5*np.sin(i*2.4))
poe(fx,13.5,lamp,.62)
ef=lambda n,q,v,k=1.:poe(fx,q,le(P/f'{n}.ogg',k),v)
for k in range(5):poe(fx,3.65+k*.2,tom(170,.09,'seno',30,fim=90)+g.ruido(.09,60,300,2200)*.4,.32)
ef('efeitos/pulo',4.65,.34)
for k in range(4):ef('efeitos/pulo',5.47+k*B,.2,1+.06*k)
for k in range(9):poe(fx,9.65+k*.2,tom(190,.08,'seno',30,fim=100)+g.ruido(.08,60,300,2200)*.4,.24)
for k in range(12):poe(fx,9.65+k*.125,tom(hz(ESC[k%6+6]+12),.5,'sino',8),.09,-.6+.1*k)
for k in range(4):poe(fx,8.1+k*.24,tom(330,.07,'triangulo',30,fim=180),.3)
ef('efeitos/surpresa',14.12,.26);poe(fx,14.75,le(V/'coruja.ogg'),.62)
x=g.ruido(.7,.01,250,1700);poe(fx,17.3,x/np.abs(x).max()*np.linspace(0,1,len(x)),.4)
sala=lambda c:c+.22*np.roll(c[:,::-1],int(.09*R),0)*1+.12*np.roll(c,int(.19*R),0)
def seco(c):
    y=sala(c);y[:int(.2*R)]=c[:int(.2*R)];return y
mus=seco(mus);fx=seco(fx);e=np.ones(N);a,b=int(13.2*R),int(14.1*R);e[a:a+int(.12*R)]=np.linspace(1,0,int(.12*R));e[a+int(.12*R):b]=0;e[:a]*=.78;mus*=e[:,None]
o=np.tanh((mus*.95+fx)*.8);o[-int(.04*R):]*=np.linspace(1,0,int(.04*R))[:,None]
w=wave.open('som.wav','wb');w.setnchannels(2);w.setsampwidth(2);w.setframerate(R);w.writeframes((o/np.abs(o).max()*.9*32767).astype('<i2').tobytes());w.close()
