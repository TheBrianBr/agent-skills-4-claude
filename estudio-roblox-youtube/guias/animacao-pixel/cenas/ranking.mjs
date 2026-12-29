import { faixa, suave, saida, misturar, sorte, largura } from '../motor.mjs';
const quando = (n, k, d) => .9 + (d - 3.4) * k / n;
export default {
  resumo: 'Ranking em estilo fliperama, do último ao primeiro, com barras e contagem. Boa para listas e comparações.',
  duracao: 9, clima: 'arcade',
  padrao: { titulo: 'Fases mais difíceis', unidade: '%', itens: [{ nome: 'Escola', valor: 12 }, { nome: 'Doces', valor: 27 }, { nome: 'Vulcão', valor: 58 }, { nome: 'Espaço', valor: 81 }], nota: 'Dados de exemplo', fundo: '#141033', grade: '#3a2a78', cores: ['#4df3ff', '#7dff8a', '#ffd84d', '#ff5d8f', '#b58cff', '#ff9a4d'] },
  validar(c) { if (!c.itens?.length || c.itens.length > 6) throw new Error('use de 1 a 6 itens'); if (c.itens.some(i => !(i.valor >= 0)) || !c.itens.some(i => i.valor > 0)) throw new Error('valores devem ser números positivos'); },
  sons: (c, d) => { const n = c.itens.length; return [...c.itens.flatMap((_, k) => { const t = quando(n, k, d); return [[t, 'laser'], ...[0, 1, 2, 3, 4, 5].map(i => [t + .1 + i * .1, 'blip']), [t + .75, k === n - 1 ? 'impacto' : 'moeda']]; }), [quando(n, n - 1, d) + .9, 'vitoria']]; },
  desenhar(T, t, c, d) {
    const { w, h } = T, I = c.itens.map((x, i) => ({ ...x, i })).sort((a, b) => a.valor - b.valor), n = I.length, max = I[n - 1].valor; T.ret(0, 0, w, h, c.fundo);
    const hz = h * .8; for (let i = -14; i <= 14; i++) T.linha(w / 2 + i * 9, hz, w / 2 + i * 60, h, c.grade); for (let k = 0; k < 8; k++) { const p = ((k + t * 1.6) % 8) / 8; T.ret(0, hz + p * p * (h - hz), w, 1, c.grade); } T.ret(0, hz, w, 1, misturar(c.grade, '#ffffff', .3));
    const s = sorte(8); for (let i = 0; i < 40; i++) T.px(s() * w, s() * hz, '#ffffff', .3 + .3 * Math.sin(t * 3 + i));
    const fimT = T.titulo(c.titulo, 28 - (1 - saida(faixa(t, .1, .6))) * 90, '#ffffff', { max: 3, linhas: 3, sombra: '#ff3d81' }), topo = fimT + 8, passo = Math.min(62, (hz - 14 - topo) / n), alt = Math.max(6, Math.min(20, passo - 18)), bw = w - 32;
    I.forEach((x, k) => {
      const t0 = quando(n, k, d), y = topo + (n - 1 - k) * passo; if (t < t0) return; const p = saida(faixa(t, t0, t0 + .75)), k1 = c.cores[x.i % c.cores.length], casas = Number.isInteger(x.valor) ? 0 : 1, v = (x.valor * p).toFixed(casas).replace('.', ',') + c.unidade, e = passo >= 34 && largura(x.nome + v, 2) < bw - 60 ? 2 : 1, dx = (1 - saida(faixa(t, t0, t0 + .25))) * -w;
      T.texto(`${n - k}. ${x.nome}`, 16 + dx, y, '#ffffff', { e }); T.texto(v, w - 16 + dx, y, k1, { e, alin: 'dir' }); const by = y + 7 * e + 5; T.ret(16 + dx, by, bw, alt, '#ffffff', .1); const bb = Math.max(2, bw * x.valor / max * p); T.ret(16 + dx, by, bb, alt, k1); T.ret(16 + dx, by, bb, 2, misturar(k1, '#ffffff', .5)); T.ret(16 + dx, by + alt - 2, bb, 2, misturar(k1, '#000000', .3));
      if (k === n - 1 && t > t0 + .8 && Math.floor(t * 6) % 2) { T.ret(13, y - 5, w - 26, 1, c.cores[2]); T.ret(13, by + alt + 3, w - 26, 1, c.cores[2]); }
    });
    const f = t - quando(n, n - 1, d) - .8; if (f > 0) { const q = sorte(2); for (let i = 0; i < 90; i++) { const a = q() * 6.28, v = 40 + q() * 150; T.ret(w / 2 + Math.cos(a) * v * saida(f / 1.4), topo + Math.sin(a) * v * saida(f / 1.4) + f * f * 40, 2, 2, c.cores[i % c.cores.length], 1 - f / 1.7); } }
    if (c.nota) T.texto(c.nota, w / 2, h - 16, '#c9c2ee', { alin: 'centro' });
    T.escurecer(1 - suave(faixa(t, 0, .3)) + suave(faixa(t, d - .4, d)));
  },
};
