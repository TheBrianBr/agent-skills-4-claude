"""Põe a narração no Short do guardião, sem mexer na imagem.
Uso: python3 narrar.py NARRACAO.mp3 VIDEO.mp4 SAIDA.mp4   (a narração não fica no GitHub)"""
import subprocess,sys
import numpy as np
R=48000;D=14.4;N=int(R*D);nar,vid,out=sys.argv[1:4]
# início e fim na gravação, segundo no vídeo, velocidade, volume
FALAS=[(.04,1.43,0.02,1.12,1),(1.73,2.98,1.3,1.13,1),(3.14,4.13,3.85,1,1),(4.36,5.65,5.3,1,1),(5.72,6.40,6.75,1,1),(6.79,7.28,9.05,.95,1.2),(7.59,9.54,12.05,1,1)]
def le(p,af='anull',c=1,extra=()):
    r=subprocess.run(['ffmpeg','-v','error',*extra,'-i',p,'-vn','-af',af,'-ar',str(R),'-ac',str(c),'-f','f32le','-'],capture_output=True,check=True).stdout
    return np.frombuffer(r,'f4').reshape(-1,c).astype(float)
voz=np.zeros(N)
for a,b,t,v,g in FALAS:
    x=le(nar,f'atrim={a}:{b},asetpts=PTS-STARTPTS,highpass=f=85,atempo={v}')[:,0].copy()
    f=int(.012*R);x[:f]*=np.linspace(0,1,f);x[-f:]*=np.linspace(1,0,f)
    r=np.sqrt(np.mean(x[np.abs(x)>.02]**2));x*=.17/r*g;i=int(t*R);x=x[:N-i];assert not voz[i:i+len(x)].any(),t;voz[i:i+len(x)]=x
    print(f'{t:5.2f} a {t+len(x)/R:5.2f} s')
cama=le(vid,c=2)[:N];cama=np.pad(cama,((0,N-len(cama)),(0,0)))
fala=np.convolve((np.abs(voz)>.004).astype(float)[::48],np.ones(240),'same')>0
env=np.where(fala,.36,1.);k=np.hanning(120);k/=k.sum();env=np.convolve(np.pad(env,60,'edge'),k,'same')[60:-60]
env=np.interp(np.arange(N),np.arange(len(env))*48,env)
m=np.stack([voz,voz],1)+cama*env[:,None]
db=lambda x:20*np.log10(np.sqrt(np.mean(x**2)))
for a,b,t,v,g in FALAS:
    i=int(t*R);j=min(N,i+int((b-a)/v*R));print(f'{t:5.2f} s: voz {db(voz[i:j])-db((cama*env[:,None])[i:j].mean(1)):+.1f} dB sobre a trilha')
p=subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(R),'-ac','2','-i','-','-i',vid,'-map','1:v','-map','0:a','-c:v','copy','-af','loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000','-c:a','aac','-b:a','256k','-movflags','+faststart',out],input=m.astype('<f4').tobytes(),check=True)
