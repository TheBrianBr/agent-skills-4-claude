import wave,math,struct,json
R=44100;b=60/140/2;n=int(R*11.2);o=[0.0]*n
def nota(t,f,d,v,q):
    i0=int(t*R)
    for i in range(int(d*R)):
        if i0+i>=n:break
        p=i/R; s=math.sin(2*math.pi*f*p); s=(s+math.sin(6*math.pi*f*p)/3) if q else s
        o[i0+i]+=s*v*math.exp(-p*(7 if q else 5))
h=lambda k:440*2**((k-69)/12)
ac=[[60,64,67,72],[57,60,64,69],[53,57,60,65],[55,59,62,67]]
for k in range(int(11.2/b)):
    a=ac[k//8%4]; nota(k*b,h(a[[0,2,1,3,2,3,1,2][k%8]]+12),.3,.22,1)
    if k%2==0: nota(k*b,h(a[0]-24),.3,.4,0)
    if k%4==0:
        for i in range(int(.12*R)):
            j=int(k*b*R)+i
            if j<n:o[j]+=.5*math.sin(2*math.pi*(50*i/R+3*(1-math.exp(-i/R*30))))*math.exp(-i/R*25)
m=max(map(abs,o));w=wave.open('musica.wav','wb');w.setnchannels(1);w.setsampwidth(2);w.setframerate(R);w.writeframes(b''.join(struct.pack('<h',int(x/m*28000)) for x in o));w.close()
json.dump({"musica":"musica.wav","cenas":[
{"texto":"Criei um obby com 4 mundos","segundos":2.4,"arquivo":"mundo0.mp4"},
{"texto":"Cada mundo fica mais longo","segundos":2.4,"arquivo":"mundo1.mp4"},
{"texto":"Tem 4 estrelas escondidas","segundos":2.4,"arquivo":"mundo2.mp4"},
{"texto":"Em qual mundo você vai cair?","segundos":2.5,"arquivo":"mundo3.mp4"},
{"texto":"Obby dos 4 Mundos","segundos":1.5,"cor":"#2a1f6b"}]},open('short.json','w'),ensure_ascii=False)
