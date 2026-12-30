export const PASSOS=[{t:3,a:'Formas',b:'rocha e coruja gigante'},{t:4.25,a:'Materiais',b:'pedra, madeira e papel'},{t:5.5,a:'Natureza',b:'capim, musgo e árvores'},{t:6.75,a:'Água',b:'o lago vira espelho'},{t:8,a:'Céu',b:'laranja virando roxo'},{t:9.4,a:'Luzes',b:'acende tudo'}];
export const FIM=11.2,DUR=15;
const V=.42; // segundos de cada passagem
export function trocas(t){
  if(t<1.35)return{lados:[6,0],x:.5+.03*Math.sin(t*2.4)};
  if(t<1.7)return{lados:[6,0],x:.5*(1-(t-1.35)/.35)};
  let p=0;for(const[i,q]of PASSOS.entries()){if(t>=q.t&&t<q.t+V){const k=(t-q.t)/V;return{lados:[i+1,i],x:k*k*(3-2*k)};}if(t>=q.t)p=i+1;}
  return{lados:[p],x:0};
}
