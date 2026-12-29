import { sorte, faixa, suave, saida, misturar, etapa, etiqueta } from '../motor.mjs';
const parte = (c, d) => (d - 1) / c.etapas.length;
export default {
  resumo: 'Como um vulcão entra em erupção, em corte, com 4 etapas explicadas. Boa para curiosidade e ciência.',
  duracao: 16, clima: 'ciencia',
  padrao: { titulo: 'Como um vulcão explode?', etapas: ['O magma sobe: ele é menos denso que a rocha.', 'A pressão cai e surgem bolhas de gás.', 'O gás empurra tudo para fora!', 'A lava esfria e vira rocha nova.'], ceu: ['#16365c', '#e8785a', '#ffd19a'], rocha: '#5b4650', solo: '#3a2f3f', magma: '#ff6a2b', quente: '#ffd84d', cinza: '#6d6573', semente: 5 },
  validar(c) { if (c.etapas?.length !== 4) throw new Error('esta cena precisa de exatamente 4 etapas'); },
  sons: (c, d) => { const p = parte(c, d), l = [[.4, 'motor'], [p * 2 + .1, 'subida'], [p * 2 + .6, 'explosao'], [p * 2 + .7, 'trovao'], [p * 3 + .4, 'fogo'], [p * 3 + 1.4, 'fogo'], [d - 1.2, 'sino']]; for (let k = 0; k < p * 3; k++) l.push([p + .3 + k * .32, 'bolha']); for (let k = 1; k < 4; k++) l.push([p * k, 'clique']); return l; },
  desenhar(T, t, c, d) {
    const { w, h } = T, P = parte(c, d), e = Math.min(3, Math.floor(t / P)), q = t - e * P, chao = Math.round(h * .56), topo = Math.round(h * .3), cx = w / 2, fundo = Math.round(h * (h < 300 ? .735 : .75)), larg = Math.min(w * .44, (chao - topo) * 1.15);
    const erup = suave(faixa(t, P * 2 + .5, P * 2 + .8)) * (1 - suave(faixa(t, P * 3, P * 3 + 1))), sobe = suave(faixa(t, .6, P * .95)), r = sorte(c.semente);
    T.ceu(c.ceu, chao); T.circ(w * .16, h * .4, 13, '#fff0c4', .9);
    for (let k = 0; k < 2; k++) for (let x = 0; x < w; x++) { const a = 12 + 9 * Math.sin(x * .03 + k * 2) + (1 - k) * 12; T.ret(x, chao - a, 1, a, misturar(c.solo, c.ceu[1], .55 - k * .25)); }
    T.ret(0, chao, w, h - chao, c.solo); for (let k = 0; k < 7; k++) for (let x = 0; x < w; x++) T.px(x, chao + 12 + k * 15 + 3 * Math.sin(x * .04 + k), misturar(c.solo, k % 2 ? '#000000' : '#ffffff', .12)); for (let i = 0; i < 70; i++) T.ret(r() * w, chao + 6 + r() * (h - chao), 3, 2, misturar(c.solo, '#ffffff', .1));
    const meia = y => 9 + larg * ((y - topo) / (chao - topo)) ** 1.25;
    for (let y = topo; y <= chao; y++) { const m = meia(y); T.ret(cx - m, y, m * 2, 1, (y >> 3) % 2 ? c.rocha : misturar(c.rocha, '#000000', .1)); T.ret(cx - m, y, 3, 1, misturar(c.rocha, '#ffffff', .2)); T.ret(cx + m * .55, y, m * .45, 1, misturar(c.rocha, '#000000', .28)); }
    // câmara e canal, em corte
    const pulsa = 1 + .04 * Math.sin(t * 4), rx = w * .25 * pulsa, ry = h * .058 * pulsa; for (let j = -ry - 3; j <= ry + 3; j++) for (let i = -rx - 4; i <= rx + 4; i++) { const v = (i / rx) ** 2 + (j / ry) ** 2, g = (i / (rx + 4)) ** 2 + (j / (ry + 3)) ** 2; if (v <= 1) T.px(cx + i, fundo + j, misturar(c.magma, c.quente, Math.round(Math.max(0, 1 - v + .25 * Math.sin(i * .16 + t * 2) * Math.cos(j * .3 - t)) * 4) / 5)); else if (g <= 1) T.px(cx + i, fundo + j, '#1d1722'); }
    const nivel = fundo - ry - (fundo - ry - topo) * sobe * (e < 2 ? .86 : 1) + (e === 3 ? 22 * suave(faixa(q, 0, 1.5)) : 0); for (let y = topo; y < fundo - ry + 4; y++) { const on = Math.round(Math.sin(y * .11) * 2); T.ret(cx - 7 + on, y, 14, 1, '#1d1722'); if (y > nivel) T.ret(cx - 5 + on, y, 10, 1, misturar(c.magma, c.quente, (Math.sin(y * .25 + t * 7) + 1) * .25)); }
    if (e >= 1) { const b = sorte(9), forca = e === 1 ? suave(faixa(q, 0, 1)) : e === 2 ? 1 : .3; for (let i = 0; i < 26 * forca; i++) { const v = .22 + b() * .3, u = (b() + t * v) % 1, y = fundo - u * (fundo - topo - 14), raio = 1 + u * 3, on = Math.sin(y * .11) * 2; if (y > nivel + 3) { T.circ(cx + on + (b() - .5) * (y > fundo - ry ? rx : 6), y, raio, '#fff3c0', .85); T.px(cx + on - 1, y - 1, '#ffffff'); } } }
    if (e >= 2) { // fonte de lava, cinza e escorrimento
      const z = t - P * 2 - .5, f = sorte(33); if (z > 0) {
        for (let i = 0; i < 26; i++) { const n = f(), u = (n + t * .13) % 1, a = suave(faixa(z, 0, 1.2)) * (1 - .75 * suave(faixa(t, P * 3, d))); T.circ(cx + (f() - .4) * 90 * u + u * 24, topo - 10 - u * topo * .62, 5 + u * 17, misturar(c.cinza, '#2a2530', f() * .6), a * .75 * (1 - u * .6)); }
        for (let i = 0; i < 80; i++) { const u = (f() + t * .75) % 1, vx = (f() - .5) * w * .75, vy = 100 + f() * 120, y = topo - vy * u + 260 * u * u; if (y < chao && erup > 0) T.ret(cx + vx * u, y, 3, 3, i % 3 ? c.magma : c.quente, erup); }
        const desce = suave(faixa(z, .3, P * .95)), frio = suave(faixa(t, P * 3 + .5, d - 1.2)); for (const [lado, inc, lg] of [[-1, .5, 7], [1, .36, 9], [-1, .1, 5]]) for (let y = topo; y < topo + (chao - topo) * desce; y++) { const x = cx + lado * meia(y) * inc + Math.sin(y * .16 + inc * 9) * 3, quente = Math.max(0, 1 - frio * 1.25 + .12 * Math.sin(y * .3 + t * 3)); T.ret(x - lg / 2, y, lg + (y - topo) * .05, 1, misturar('#28202b', misturar(c.magma, c.quente, (Math.sin(y * .2 - t * 5) + 1) * .3), quente)); }
      }
    }
    const pal = ['MAGMA', 'BOLHAS DE GÁS', 'ERUPÇÃO', 'ROCHA NOVA'][e], alvo = [[cx + rx * .5, fundo - 2], [cx + 4, h * .5], [cx + 10, topo - 14], [cx + meia(h * .47) * .36, h * .47]][e], a = saida(faixa(q, .4, .9)) * (1 - faixa(q, P - .3, P)), ly = [h * .665, h * .45, h * .25, h * .4][e], lx = Math.min(w - 10, cx + w * .43);
    etiqueta(T, pal, lx, ly, alvo[0], alvo[1], a);
    if (w <= h) T.titulo(c.titulo, h * .055, '#ffffff', { max: 3, linhas: 2, sombra: '#17131f' }); else T.titulo(c.titulo, 8, '#ffffff', { max: 2, linhas: 1, sombra: '#17131f' });
    etapa(T, e, 4, c.etapas[e], q, c.quente);
    const k = t - P * 2 - .5; if (k > 0 && k < .8) T.tremer(Math.sin(k * 60) * 3 * (1 - k / .8), Math.cos(k * 47) * 2 * (1 - k / .8)); T.escurecer(1 - suave(faixa(t, 0, .4)) + suave(faixa(t, d - .5, d)));
  },
};
