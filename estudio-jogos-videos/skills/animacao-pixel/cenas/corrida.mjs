import { sorte, faixa, suave, saida, boneco, misturar } from '../motor.mjs';
const saltos = d => { const l = []; for (let t = 1.4; t < d - 2.95; t += 1.35) l.push(t); return l; }, V = 95, DUR = .75;
export default {
  resumo: 'Personagem corre, pula obstáculos e pega moedas até a bandeira. Boa para divulgar um jogo.',
  duracao: 9, clima: 'aventura',
  padrao: { titulo: 'Corra!', final: 'Você chegou!', ceu: ['#4db8ff', '#a8e6ff', '#fff3d1'], montanhas: '#6fa3d8', chao: '#58b84a', terra: '#8a5a3c', perigo: '#ff4d5e', roupa: '#ff7a3d', cabelo: '#3a2540', pele: '#f2b98a', semente: 3 },
  sons: (c, d) => [...saltos(d).flatMap(t => [[t, 'pulo'], [t + DUR / 2, 'moeda']]), [d - 1.7, 'vitoria']],
  desenhar(T, t, c, d) {
    const { w, h } = T, solo = Math.round(h * .7), px = Math.round(w * .3), S = saltos(d), fim = d - 1.7, cam = Math.min(t, fim) * V;
    T.ceu(c.ceu, solo); T.circ(w * .8, h * .14, 14, '#fff6bf');
    for (let k = 0; k < 2; k++) for (let x = 0; x < w; x++) { const u = x + cam * (.08 + k * .16), a = 26 + 22 * Math.sin(u * .021 + k * 2) + 10 * Math.sin(u * .057 + k) + (1 - k) * 34; T.ret(x, solo - a, 1, a, misturar(k ? c.chao : c.montanhas, c.ceu[2], .55 - k * .2)); }
    const q = sorte(c.semente); for (let i = 0; i < 5; i++) { const x = ((q() * (w + 120) - cam * .05 * (1 + q()) - t * 3) % (w + 120) + w + 120) % (w + 120) - 60, y = h * (.08 + q() * .24); T.ret(x, y, 30, 6, '#ffffff', .85); T.ret(x + 6, y - 4, 16, 4, '#ffffff', .85); }
    T.ret(0, solo, w, h - solo, c.terra); T.ret(0, solo, w, 7, c.chao); T.ret(0, solo + 7, w, 2, misturar(c.chao, '#000000', .3));
    for (let i = 0; i < w / 16 + 2; i++) { const x = i * 16 - cam % 16, k = Math.floor(cam / 16) + i; T.ret(x + (k * 7) % 9, solo + 18 + (k * 13) % 40, 5, 3, misturar(c.terra, '#000000', .2)); T.ret(x + (k * 5) % 11, solo + 60 + (k * 17) % 50, 4, 3, misturar(c.terra, '#ffffff', .15)); T.ret(x + 4, solo - 2, 1, 2, c.chao); }
    let y = solo, acao = t < fim ? 'corre' : 'parado', pontos = 0;
    for (const s of S) {
      const meio = s + DUR / 2, ox = px + (meio - Math.min(t, fim)) * V, p = (t - s) / DUR;
      for (let i = 0; i < 3; i++) { T.linha(ox - 9 + i * 7, solo - 1, ox - 6 + i * 7, solo - 11, c.perigo); T.linha(ox - 6 + i * 7, solo - 11, ox - 3 + i * 7, solo - 1, c.perigo); T.ret(ox - 7 + i * 7, solo - 6, 3, 6, c.perigo); }
      if (t < meio) { const l = Math.abs(Math.cos(t * 7)) * 5 + 1; T.ret(ox - l, solo - 84, l * 2, 11, '#ffcf33'); T.ret(ox - l + 1, solo - 82, 1, 7, '#fff2a8'); } else { pontos++; const b = t - meio; if (b < .5) { T.texto('+1', ox, solo - 92 - b * 30, '#ffffff', { alin: 'centro', sombra: '#b8860b' }); for (let i = 0; i < 6; i++) T.ret(ox + Math.cos(i * 1.05) * b * 50, solo - 78 + Math.sin(i * 1.05) * b * 50, 2, 2, '#ffe680', 1 - b * 2); } }
      if (p >= 0 && p <= 1) { y = solo - 4 * p * (1 - p) * 46; acao = 'pula'; }
      if (p > 1 && p < 1.25) for (let i = -2; i < 3; i++) T.ret(px + i * 6, solo - 3 - (p - 1) * 10, 2, 2, '#ffffff', 1 - (p - 1) * 4);
    }
    const bx = px + 30 + (fim - Math.min(t, fim)) * V; T.ret(bx, solo - 70, 3, 70, '#e8e8f0'); for (let i = 0; i < 24; i++) T.ret(bx + 3 + i, solo - 69 + Math.sin(t * 8 + i * .35) * 1.6, 1, 15, i % 8 < 4 ? '#ffffff' : c.perigo);
    if (y < solo) T.ret(px - 9, solo + 1, 18, 2, '#000000', .25);
    boneco(T, px, y, { e: 2, acao: t > fim && Math.floor((t - fim) * 4) % 2 ? 'pula' : acao, t, roupa: c.roupa, cabelo: c.cabelo, pele: c.pele });
    T.ret(8, 10, 42, 15, '#1b2140', .8); T.ret(12, 14, 5, 7, '#ffcf33'); T.texto('x' + pontos, 22, 14, '#ffffff');
    if (t < fim) { const p = saida(faixa(t, .2, .7)); T.titulo(c.titulo, h * .13 - (1 - p) * 90, '#ffffff', { max: 5, linhas: 2, sombra: '#1b2140', onda: i => Math.sin(t * 5 + i * .7) * 2 }); }
    else { T.titulo(c.final, h * .15, '#fff27a', { max: 4, linhas: 3, sombra: '#1b2140' }); const f = sorte(5); for (let i = 0; i < 70; i++) { const x = f() * w, v = 60 + f() * 90, k = ['#ff5d8f', '#ffd84d', '#4df3ff', '#7dff8a'][i % 4]; T.ret(x + Math.sin(t * 4 + i) * 4, (t - fim) * v - f() * 60, 3, 2, k); } }
    T.escurecer(1 - suave(faixa(t, 0, .25)) + suave(faixa(t, d - .3, d)));
  },
};
