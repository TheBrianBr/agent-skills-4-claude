import { sorte, faixa, suave, misturar, lim } from '../motor.mjs';
export default {
  resumo: 'Cidade à noite com chuva, letreiro neon e reflexo na água. Boa para abertura e anúncio.',
  duracao: 8, clima: 'noite',
  padrao: { titulo: 'Cidade Neon', frase: 'Uma história começa hoje', ceu: ['#0b1033', '#3b1f6b', '#d1497a'], predios: '#141433', neon: '#4df3ff', chuva: true, semente: 7 },
  sons: (c, d) => [[.9, 'laser'], [1.15, 'laser'], [1.4, 'impacto'], ...(c.chuva ? [[d * .55, 'trovao']] : []), [d * .45, 'sino']],
  desenhar(T, t, c, d) {
    const { w, h } = T, agua = Math.round(h * .74), r = sorte(c.semente);
    T.ceu(c.ceu, agua);
    for (let i = 0; i < 70; i++) { const x = r() * w, y = r() * agua * .5, f = r() * 6; T.px(x, y, '#ffffff', .4 + .4 * Math.sin(t * 2 + f)); }
    const lx = w * .74, ly = h * .16; T.circ(lx, ly, 17, '#ffe9c9'); T.circ(lx - 5, ly - 3, 3, '#e5c7a8'); T.circ(lx + 6, ly + 5, 2, '#e5c7a8');
    for (let k = 0; k < 3; k++) {
      const tom = misturar(c.predios, c.ceu[2], .38 - k * .19), vel = 3 + k * 5; let x = -((t * vel) % 1000) - 20;
      const q = sorte(c.semente * 31 + k); while (x < w + 30) {
        const lw = 16 + Math.floor(q() * 22), alt = Math.floor(agua * (.24 + q() * .24) * (1.25 - k * .22)), topo = agua - alt, luz = q();
        T.ret(x, topo, lw, alt, tom); if (q() > .6) T.ret(x + lw / 2, topo - 8, 1, 8, tom);
        for (let j = topo + 4; j < agua - 4; j += 6) for (let i = 3; i < lw - 3; i += 5) { const a = q(); if (a > .62) T.ret(x + i, j, 2, 3, a > .97 && Math.sin(t * 3 + a * 900) > 0 ? tom : luz > .4 ? '#ffd27a' : '#8fd7ff', .35 + k * .3); }
        x += lw + 2;
      }
    }
    const raio = t - d * .55; if (c.chuva && raio > 0 && raio < .3 && Math.floor(raio * 20) % 2 === 0) T.ret(0, 0, w, agua, '#dfe8ff', .35);
    const liga = t < .9 ? 0 : t < 1.4 ? (Math.floor(t * 24) % 3 ? .15 : 1) : 1;
    if (liga > 0) { const o = { max: 4, linhas: 3, a: liga }; for (const [i, j] of [[-1, 0], [1, 0], [0, -1], [0, 1]]) { const x = T.w; T.titulo(c.titulo, h * .27 + j * 2, c.neon, { ...o, a: liga * .16 }); T.w = x; } T.titulo(c.titulo, h * .27, '#ffffff', { ...o, sombra: c.neon }); }
    for (let y = agua; y < h; y++) { const dy = y - agua, de = agua - 1 - dy * 2, on = Math.round(Math.sin(y * .55 + t * 3) * (1 + dy / 22)); for (let x = 0; x < w; x++) { const i = (Math.max(0, de) * w + lim(x + on, 0, w - 1)) * 3; T.px(x, y, misturar([T.b[i], T.b[i + 1], T.b[i + 2]], '#0a0e2a', .45 + dy / (h - agua) * .3)); } }
    if (c.chuva) { const q = sorte(99); for (let i = 0; i < 90; i++) { const x = q() * (w + 60), v = 260 + q() * 160, y = (q() * h + t * v) % h; T.linha(x - y * .12, y, x - y * .12 - 1, y + 7, '#bcd4ff', .3); } }
    const n = Math.floor((t - 2.2) * 16); if (n > 0) T.titulo(c.frase, h * .83, '#fff4d6', { max: 2, linhas: 3, mostrar: n, sombra: '#0a0e2a' });
    T.escurecer(1 - suave(faixa(t, 0, .5)) + suave(faixa(t, d - .5, d)));
  },
};
