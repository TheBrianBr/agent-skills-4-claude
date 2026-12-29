import { sorte, faixa, suave, saida, misturar, etapa, etiqueta } from '../motor.mjs';
const parte = (c, d) => (d - 1) / 4;
export default {
  resumo: 'Como funciona um fogo de artifício, da bomba em corte até as cores no céu, em 4 etapas. Boa para curiosidade e festa.',
  duracao: 16, clima: 'ciencia',
  padrao: { titulo: 'Por dentro dos fogos', etapas: ['Dentro da bomba há bolinhas chamadas estrelas.', 'Uma carga joga a bomba para o alto.', 'O pavio queima e ela abre no ponto certo.', 'Cada metal faz uma cor diferente!'], ceu: ['#070a22', '#1a1c4e', '#4a2f6b'], papel: '#c98f5a', metais: [{ nome: 'Estrôncio', cor: '#ff4d5e' }, { nome: 'Bário', cor: '#6dff8a' }, { nome: 'Cobre', cor: '#58a8ff' }, { nome: 'Sódio', cor: '#ffe14d' }], semente: 4 },
  validar(c) { if (c.etapas?.length !== 4) throw new Error('esta cena precisa de exatamente 4 etapas'); if (c.metais?.length !== 4) throw new Error('esta cena precisa de exatamente 4 metais'); },
  sons: (c, d) => { const p = parte(c, d); return [[.5, 'clique'], [1.4, 'clique'], [p, 'impacto'], [p + .1, 'subida'], [p + .2, 'vento'], [p * 2 + .1, 'fogo'], [p * 2 + 1.1, 'explosao'], [p * 2 + 1.2, 'trovao'], ...[0, 1, 2, 3].map(i => [p * 3 + .15 + i * .6, 'explosao']), [d - 1.4, 'vitoria']]; },
  desenhar(T, t, c, d) {
    const { w, h } = T, P = parte(c, d), e = Math.min(3, Math.floor(t / P)), q = t - e * P, cx = w / 2, chao = Math.round(h * .79), R = sorte(c.semente);
    T.ceu(c.ceu, chao + 6); for (let i = 0; i < 80; i++) T.px(R() * w, R() * chao, '#ffffff', .3 + .3 * Math.sin(t * 2 + i));
    const cas = clar => { const s = sorte(3); for (let x = -4; x < w;) { const lw = 12 + s() * 16, a = 12 + s() * h * .07; T.ret(x, chao - a, lw, a + 20, misturar('#0c0d22', clar ?? '#0c0d22', clar ? .16 : 0)); for (let k = 0; k < 4; k++) if (s() > .4) T.ret(x + 3 + s() * (lw - 6), chao - a + 4 + s() * (a - 6), 2, 2, '#ffd27a', .8); x += lw + 1; } };
    const flor = (x, y, z, k, raio, sem) => { if (z < 0 || z > 2.6) return; const s = sorte(sem), p = saida(z / 1.1), a = 1 - faixa(z, 1.1, 2.5); if (z < .1) T.circ(x, y, 9, '#ffffff', .9); for (let i = 0; i < 90; i++) { const g = s() * 6.2832, m = Math.sqrt(s()) * raio; for (let j = 0; j < 4; j++) { const pp = Math.max(0, p - j * .06); T.ret(x + Math.cos(g) * m * pp, y + Math.sin(g) * m * pp + z * z * 7, j ? 1 : 2, j ? 1 : 2, j ? k : misturar(k, '#ffffff', .45), a * (1 - j * .22) * (Math.sin(t * 20 + i) > -.6 || z < 1.2 ? 1 : .2)); } } };
    if (e === 0) { // bomba em corte
      const r = Math.min(w * .31, h * .2), y0 = h * .44, z = suave(faixa(q, .1, .7)), rr = r * z; for (let j = -rr - 1; j <= rr + 1; j++) for (let i = -rr - 1; i <= rr + 1; i++) { const m = Math.hypot(i, j); if (m > rr) continue; T.px(cx + i, y0 + j, m > rr - 7 ? misturar(c.papel, i > rr * .3 ? '#000000' : '#ffffff', .15) : m > rr - 9 ? '#5a3a28' : '#211b30'); }
      if (z >= 1) { for (const [n, raio] of [[18, r * .74], [12, r * .5]]) for (let i = 0; i < n; i++) { const g = i / n * 6.2832 + (raio < r * .6 ? .2 : 0), a = faixa(q, .7 + i * .04, .9 + i * .04), k = c.metais[i % 4].cor; if (a > 0) { T.circ(cx + Math.cos(g) * raio, y0 + Math.sin(g) * raio, 5, misturar(k, '#000000', .25), a); T.circ(cx + Math.cos(g) * raio - 1, y0 + Math.sin(g) * raio - 1, 2, k, a); } } T.circ(cx, y0, r * .27, '#4b4658'); const s = sorte(2); for (let i = 0; i < 40; i++) { const g = s() * 6.3, m = s() * r * .25; T.px(cx + Math.cos(g) * m, y0 + Math.sin(g) * m, '#8d869e'); } }
      for (let k = 0; k < (r + 26) * z; k++) T.ret(cx - 1 + (k > r ? Math.sin((k - r) * .25) * 3 : 0), y0 - k, 3, 1, k % 4 < 2 ? '#e8dcc0' : '#a8987c'); const a = saida(faixa(q, 1.7, 2.2)); etiqueta(T, 'ESTRELAS', cx + r + 12, y0 - r * 1.12, cx + r * .52, y0 - r * .52, a); etiqueta(T, 'CARGA', cx + r + 14, y0 + r * 1.1, cx + r * .1, y0 + r * .1, a); etiqueta(T, 'PAVIO', cx - r * .35, y0 - r * 1.2, cx, y0 - r - 8, a);
    } else {
      const ax = cx, ay = h * .36, sobe = e === 1 ? saida(faixa(q, .05, P)) * .93 : e === 2 ? .93 + .07 * faixa(q, 0, 1.1) : 1, y = chao - 8 - (chao - 8 - ay) * sobe, abre = P * 2 + 1.1;
      const cl = e === 2 && q > 1.1 ? c.metais[3].cor : e === 3 ? c.metais[Math.min(3, Math.floor(q / .6))].cor : null; cas(cl); T.ret(cx - 7, chao - 16, 14, 24, '#565a78'); T.ret(cx - 7, chao - 16, 3, 24, '#7d82a6');
      if (t < abre) { const s = sorte(9); for (let i = 0; i < 60; i++) { const u = i / 60, yy = y + u * u * (e === 1 ? 110 : 40); if (yy < chao - 14) T.ret(ax + (s() - .5) * 10 * u, yy, 2, 2, i % 2 ? '#ffd27a' : '#ff9a4d', (1 - u) * .9); } T.circ(ax, y, 5, c.papel); T.circ(ax - 1, y - 1, 2, '#ffffff', .4); if (e === 1 && q < .5) for (let i = 0; i < 20; i++) T.circ(cx + (s() - .5) * 60 * q * 2, chao - 18 - s() * 26 * q * 2, 4, '#c9c6d8', .5 * (1 - q * 2)); if (e === 2) etiqueta(T, 'PAVIO ACABANDO', w * .95, h * .5, ax + 3, y, saida(faixa(q, .1, .4))); }
      flor(ax, ay, t - abre, c.metais[3].cor, Math.min(w * .46, h * .24), 5);
      if (e === 3) c.metais.forEach((m, i) => { const z = q - .2 - i * .6, larga = w > h, x = w * (larga ? .14 + i * .24 : i % 2 ? .74 : .26), yy = h * (larga ? (i % 2 ? .4 : .32) : i < 2 ? .28 : .5); for (let k = 0; k < 2; k++) flor(x, yy, z - k * 2.3, m.cor, Math.min(w * .2, h * .2), 20 + i); const a = saida(faixa(z, .2, .6)); if (a > 0) T.texto(m.nome, x, yy + Math.min(w * .2, h * .2) * .98, '#ffffff', { alin: 'centro', a, sombra: misturar(m.cor, '#000000', .55) }); });
      const luz = t - abre; if (luz > 0 && luz < .25) T.ret(0, 0, w, chao, '#ffffff', .3 * (1 - luz * 4));
    }
    T.titulo(c.titulo, h > 300 ? h * .05 : 8, '#ffffff', { max: h > 300 ? 3 : 2, linhas: 2, sombra: '#070a22' }); etapa(T, e, 4, c.etapas[e], q, c.metais[3].cor);
    T.escurecer(1 - suave(faixa(t, 0, .4)) + suave(faixa(t, d - .5, d)));
  },
};
