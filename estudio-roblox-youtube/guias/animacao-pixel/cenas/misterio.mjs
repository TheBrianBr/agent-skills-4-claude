import { sorte, faixa, suave, misturar, boneco } from '../motor.mjs';
export default {
  resumo: 'Floresta escura, casa com luz que acende sozinha e olhos entre as árvores. Boa para suspense sem sustos fortes.',
  duracao: 10, clima: 'misterio',
  padrao: { frases: ['Ninguém mora aqui há 20 anos.', 'Então quem acendeu a luz?'], titulo: 'A Casa', ceu: ['#04060f', '#0d1b33', '#24445c'], arvores: '#070b16', neblina: '#9fc3d6', luz: '#ffc44d', olhos: '#ff4d4d', roupa: '#c94f3d', semente: 21 },
  sons: (c, d) => [[.2, 'vento'], [d * .25, 'vento'], [d * .42, 'impacto'], [d * .43, 'sino'], [d * .7, 'vento'], [d * .8, 'trovao']],
  desenhar(T, t, c, d) {
    const { w, h } = T, solo = Math.round(h * .72), r = sorte(c.semente), acesa = t > d * .42 && !(t < d * .46 && Math.floor(t * 18) % 2), escala = Math.min(1.25, w / 270), cx = w * .62; T.ceu(c.ceu, solo);
    for (let i = 0; i < 60; i++) T.px(r() * w, r() * solo * .6, '#ffffff', .25 + .25 * Math.sin(t + i)); T.circ(w * .24, h * .17, 19, '#dfe9e6', .95); T.circ(w * .24 + 7, h * .17 - 3, 17, misturar(c.ceu[0], c.ceu[1], .5));
    const arv = (x, alt, k) => { T.ret(x - 1, solo - alt * .5, 3, alt * .5 + 4, k); for (let j = 0; j < alt; j++) { const m = (j % 14) / 14 * 5 + j / alt * alt * .16; T.ret(x - m, solo - alt + j * .85, m * 2, 1, k); } };
    for (let k = 0; k < 2; k++) for (let i = 0; i < w / 15 + 2; i++) arv(i * 15 + r() * 10 - t * (1 + k), 70 + r() * 55, misturar(c.arvores, c.ceu[2], .5 - k * .24));
    const base = misturar(c.arvores, '#2b2438', .55), cw = 66 * escala, ch = 50 * escala; T.ret(cx - cw / 2, solo - ch, cw, ch + 2, base); for (let i = 0; i < 34 * escala; i++) T.ret(cx - (i * 1.3) - 2, solo - ch - 34 * escala + i, (i * 1.3) * 2 + 4, 1, misturar(base, '#000000', .35)); T.ret(cx + 14, solo - ch - 34 * escala, 9, 22, misturar(base, '#000000', .2));
    const jan = (x, y, a) => { T.ret(x - 7, y - 8, 14, 16, a ? c.luz : '#0a0d18'); if (a) for (let i = 1; i < 5; i++) T.circ(x, y, 7 + i * 7, c.luz, .055); T.ret(x, y - 8, 1, 16, base); T.ret(x - 7, y, 14, 1, base); }; jan(cx - 17, solo - ch * .62, false); jan(cx + 17, solo - ch * .62, acesa); T.ret(cx - 6, solo - 22, 12, 22, '#0a0d18');
    if (t > d * .62 && acesa) { T.ret(cx + 14, solo - ch * .62 - 4, 6, 12, '#120c16'); T.ret(cx + 15, solo - ch * .62 - 7, 4, 4, '#120c16'); }
    T.ret(0, solo, w, h - solo, c.arvores); for (let i = 0; i < w; i += 3) T.ret(i, solo - 1 - (i * 7 % 4), 1, 4, c.arvores); if (acesa) for (let j = 0; j < 30; j++) T.ret(cx + 17 - 9 - j * .7, solo + 2 + j, 18 + j * 1.4, 1, c.luz, .14 * (1 - j / 30));
    boneco(T, w * .22, solo + 26, { e: 2, t, roupa: c.roupa, cabelo: '#1a1420' });
    const o = faixa(t, d * .55, d * .58); if (o > 0) for (const [x, y, q] of [[.08, .52, 0], [.9, .56, .9], [.42, .6, 1.7]]) if ((t + q) % 2.4 > .15) { T.ret(w * x, h * y, 2, 2, c.olhos, o); T.ret(w * x + 6, h * y, 2, 2, c.olhos, o); }
    for (let k = 0; k < 3; k++) for (let x = 0; x < w; x++) { const y = solo - 6 + k * 16 + 7 * Math.sin(x * .025 + t * (.5 + k * .2) + k * 2); T.ret(x, y, 1, 16 + 6 * Math.sin(x * .04 - t * .4), c.neblina, .07); }
    const q = sorte(6); for (let i = 0; i < 16; i++) { const x = q() * w + Math.sin(t * .8 + i) * 12, y = solo * .6 + q() * solo * .5 + Math.cos(t + i * 2) * 8; T.ret(x, y, 2, 2, '#d9ff7a', Math.max(0, Math.sin(t * 2 + i * 1.7))); }
    const F = c.frases, ate = d * .78; F.forEach((s, i) => { const a = .6 + (ate - .6) * i / F.length, b = .6 + (ate - .6) * (i + 1) / F.length, v = suave(faixa(t, a, a + .5)) * (1 - suave(faixa(t, b - .3, b))); if (v > 0) T.titulo(s, h * .84, '#f1efe2', { max: 2, linhas: 4, a: v, sombra: '#000000' }); });
    if (t > d * .8) T.titulo(c.titulo, h * .34, '#ffffff', { max: 6, linhas: 2, a: suave(faixa(t, d * .8, d * .85)), sombra: c.olhos }); const z = t - d * .8; if (z > 0 && z < .3) T.tremer(Math.sin(z * 80) * 3 * (1 - z / .3), 0);
    T.escurecer(1 - suave(faixa(t, 0, .8)) + suave(faixa(t, d - .6, d)));
  },
};
