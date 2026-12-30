# Som do Short: música de cada mundo (para no susto) + efeitos no quadro exato. Tudo do pacote sons-do-estudio.
import json,subprocess,sys,wave,numpy as np
P=sys.argv[1];SR=48000
C=json.loads(subprocess.check_output(['node','--input-type=module','-e',"import{CENAS,INICIO,DUR,ABRE,CORTE}from'./cenas.js';console.log(JSON.stringify({CENAS,INICIO,DUR,ABRE,CORTE}))"]))
N=int(C['DUR']*SR);out=np.zeros((N,2))
def le(n,tom=1.0):
    r=subprocess.run(['ffmpeg','-v','error','-i',f'{P}/{n}.ogg','-af',f'aresample={SR},asetrate={int(SR*tom)},aresample={SR}','-ac','2','-f','f32le','-'],capture_output=True,check=True).stdout
    return np.frombuffer(r,'f4').reshape(-1,2).astype(float)
def poe(x,t,v=1.0,dur=None,some=.03):
    a=int(t*SR);x=x[:int(dur*SR)] if dur else x;x=x[:max(0,N-a)].copy();n=min(len(x),int(some*SR))
    if n:x[-n:]*=np.linspace(1,0,n)[:,None]
    out[a:a+len(x)]+=x*v
def pico(x,alvo):return x*alvo/np.abs(x).max()
fx=lambda n,t,v,tom=1.0,dur=None:poe(pico(le(n,tom),1),t,v,dur)
rms=lambda x,a:x*a/np.sqrt((x**2).mean())
MUS=['mundo-1-escola','mundo-2-doces','mundo-3-vulcao','mundo-4-espaco','mundo-5-gelo'];BPM=[126,112,138,98,104]
def musica(m,t,dur,v,freia=True):
    # entra no 5º compasso, onde a melodia já está cheia, e freia como um disco no susto
    x=rms(le('musicas/'+MUS[m]),.17);ini=int(16*60/BPM[m]*SR);x=x[ini:ini+int((dur+.5)*SR)];a=int(dur*SR)
    if freia:
        k=int(.22*SR);pos=a+np.cumsum(np.linspace(1,0,k));x=np.concatenate([x[:a],np.stack([np.interp(pos,np.arange(len(x)),x[:,c]) for c in(0,1)],1)])
    else:x=x[:a]
    poe(x,t,v)
# abertura: um impacto e quatro quedas rápidas
musica(0,0,C['ABRE'].__len__()*C['CORTE'],.95,False);fx('memes/impacto-grave',0,.42,1.15,1.2)
for i in range(4):fx('memes/estalo',i*C['CORTE'],.42,1+.12*i)
fx('efeitos/vento-rapido',1.55,.4)
SUSTO={1:('memes/mola',.5),2:('memes/disco-riscado',.42),3:('efeitos/explosao',.62),4:('efeitos/surpresa',.45),5:('efeitos/gelo-quebrando',.7)}
for c,s in zip(C['CENAS'],C['INICIO']):
    fim=c.get('fim');h=c['h']
    if fim:musica(0,s,2.15,.95)
    else:musica(c['m'],s,h,1.0)
    ant=c['pts'][0]
    for p in c['pts'][1:]:
        if p[4] in 'js':
            fx('efeitos/pulo' if p[4]=='j' else 'efeitos/pulo-duplo',s+ant[0],.34)
            if p[4]=='j':fx('efeitos/aterrissar',s+p[0],.38)
        ant=p
    if c.get('estrela'):fx('efeitos/estrela',s+c['estrela'],.5)
    if not fim:
        fx(SUSTO[c['n']][0],s+h,SUSTO[c['n']][1])
        if c['n']==3:fx('efeitos/lava',s+h+.05,.4,dur=1.2);fx('memes/errado',s+h+.65,.3)
        else:
            fx('efeitos/queda',s+c['f'],.46,1.12-.05*c['n'],.62);fx('memes/estalo',s+c['f']+.58,.6,.8);fx('efeitos/aterrissar',s+c['f']+.58,.5,.8)
    else:fx('efeitos/queda',s+c['f'],.4,1.0,.5)
out=np.tanh(out*1.1);w=wave.open('som.wav','wb');w.setnchannels(2);w.setsampwidth(2);w.setframerate(SR);w.writeframes((np.clip(out/np.abs(out).max()*.9,-1,1)*32767).astype('<i2').tobytes());w.close();print('som',C['DUR'],'s')
