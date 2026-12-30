// Pontos: [segundo, x, altura, z, jeito]  r=corre j=pula s=pula girando o=anda dando oi d=dança q=senta p=parado
// h = segundo em que dá errado, f = segundo em que cai. Cada cena segue a batida da música do próprio mundo.
export const CENAS=[
{m:0,n:1,h:1.6,f:2.3,dur:3.2,cap:'Pular com|estilo',cam:[-4.4,6.2,-12],pts:[[0,1,20,19.5],[.3,1,20,25,'r'],[.85,0,20,34,'j'],[1.0,0,20,37,'r'],[1.6,0,21.6,41.4,'s']]},
{m:1,n:2,h:1.6,f:2.3,dur:3.2,cap:'Olhar os|pirulitos',cam:[4.6,6,-12],pts:[[0,0,35,423.5],[.12,0,35,425.4,'r'],[.65,0,35,433,'j'],[1.35,0,35,443,'r'],[1.6,0,35.1,445.8,'r']]},
{m:2,n:3,h:1.45,f:9,dur:2.9,cap:'Dar oi|pra lava',cam:[-4.6,5.6,-12],pts:[[0,0,74,974],[.3,0,74,979,'r'],[.8,0,74,987,'j'],[1.45,0,74,992.4,'o']]},
{m:3,n:4,h:1.8,f:2.5,dur:3.4,cap:'Comemorar|demais',cam:[-4.5,6.4,-12.5],estrela:.85,pts:[[0,0,74,1243],[.3,-3.2,74,1245.5,'r'],[.85,-11,74,1245.5,'j'],[1.5,-12.6,74,1245.5,'d'],[1.8,-16.4,74.1,1245.5,'d']]},
{m:4,n:5,h:1.7,f:2.4,dur:3.3,cap:'Descansar|no gelo',cam:[4.6,6,-12],some:[1929,1.7],pts:[[0,0,101,1915.5],[.15,0,101,1918,'r'],[.65,-1.5,102,1929,'j'],[.8,-1.5,102,1929,'p'],[1.7,-1.5,102,1929,'q']]},
{m:0,n:0,h:9,f:2.45,dur:2.95,fim:1,cam:[-3.6,5.4,-4.5],pts:[[0,0,20,7],[1.75,0,20,7.4,'v'],[2.2,0,20,12,'v'],[2.45,0,20,14.4,'v']]}];
// abertura: quatro quedas rápidas tiradas das próprias cenas. [cena, segundo]
export const ABRE=[[3,2.5],[1,2.02],[4,1.95],[2,1.42]],CORTE=.5;
export const FPS=30;
export const INICIO=[];let s=ABRE.length*CORTE;for(const c of CENAS){INICIO.push(s);s+=c.dur}
export const DUR=s,TOTAL=Math.round(s*FPS);
