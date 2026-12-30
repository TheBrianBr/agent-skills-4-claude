import json,math,struct,wave,random,subprocess
C=json.loads(subprocess.check_output(['node','--input-type=module','-e',"import{CENAS}from'./cenas.js';console.log(JSON.stringify(CENAS))"]))
R=44100;D=sum(c['dur'] for c in C);n=int(R*D);mu=[0.]*n;fx=[0.]*n;random.seed(4)
def som(o,t,d,f):
    a=int(t*R)
    for i in range(int(d*R)):
        if 0<=a+i<n:o[a+i]+=f(i/R)
S=math.sin;P=2*math.pi;E=math.exp
b=60/140/2;h=lambda k:440*2**((k-69)/12);ac=[[60,64,67,72],[57,60,64,69],[53,57,60,65],[55,59,62,67]]
fim=D-C[-1]['dur'];queda=None
t0=0;ev=[]
for c in C:
    if t0:ev.append((t0,'corte'))
    for p in c['pts'][1:]:pass
    for a,q in zip(c['pts'],c['pts'][1:]):
        if len(q)>4 and q[4] in 'je' and a[0]<c['dur']:ev.append((t0+a[0],'pulo' if q[4]=='j' else 'desliza'))
        if len(q)>4 and q[4]=='j' and q[0]<c['dur']:ev.append((t0+q[0],'chao'))
        if len(q)>4 and q[4]=='f':ev.append((t0+a[0],'queda'));queda=t0+a[0]
    if c.get('estrela'):ev.append((t0+c['estrela']-.08,'estrela'))
    t0+=c['dur']
for k in range(int(D/b)):
    t=k*b
    if queda<=t<fim:continue
    a=ac[k//8%4]
    som(mu,t,.3,lambda x,f=h(a[[0,2,1,3,2,3,1,2][k%8]]+12):.2*E(-7*x)*(S(P*f*x)+S(3*P*f*x)/3))
    if k%2==0:som(mu,t,.3,lambda x,f=h(a[0]-24):.38*E(-5*x)*S(P*f*x))
    if k%4==0:som(mu,t,.14,lambda x:.5*E(-25*x)*S(P*(50*x+3*(1-E(-30*x)))))
    if k%4==2:som(mu,t,.12,lambda x:.2*E(-30*x)*random.uniform(-1,1))
for t,k in ev:
    if k=='pulo':som(fx,t,.18,lambda x:.32*E(-9*x)*S(P*(330*x+1300*x*x)))
    if k=='chao':som(fx,t,.12,lambda x:.45*E(-32*x)*S(P*110*x)+.1*E(-60*x)*random.uniform(-1,1))
    if k=='corte':som(fx,max(0,t-.1),.28,lambda x:.2*S(math.pi*x/.28)*random.uniform(-1,1))
    if k=='desliza':som(fx,t,.55,lambda x:.13*S(math.pi*x/.55)*S(P*(900*x-500*x*x))*S(P*31*x))
    if k=='estrela':
        for i,m in enumerate([76,79,84,88]):som(fx,t+i*.07,.5,lambda x,f=h(m):.28*E(-6*x)*(S(P*f*x)+.3*S(2*P*f*x)))
    if k=='queda':som(fx,t,.85,lambda x:.35*(1-x/.85)*S(P*(900*x-430*x*x)))
som(fx,fim,.5,lambda x:.55*E(-7*x)*S(P*(55*x+4*(1-E(-25*x)))))
w=wave.open('som.wav','wb');w.setnchannels(1);w.setsampwidth(2);w.setframerate(R)
o=[.55*a+b for a,b in zip(mu,fx)];m=max(map(abs,o));g=int(.25*R)
w.writeframes(b''.join(struct.pack('<h',int(x/m*29000*min(1,(n-i)/g))) for i,x in enumerate(o)));w.close();print(D,len(ev))
