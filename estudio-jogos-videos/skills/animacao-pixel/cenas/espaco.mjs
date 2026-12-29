import { sorte, faixa, suave, saida, quique, misturar } from '../motor.mjs';
const tiros = d => [.22, .34, .46].map(p => p * d);
export default {
  resumo: 'Nave atravessa um campo de meteoros e revela um logotipo em letras que caem. Boa para revelar nome ou canal.',
  duracao: 8, clima: 'arcade',
  padrao: { titulo: 'Meu Canal', frase: 'Vídeos novos toda semana', fundo: ['#05061a', '#1a0f45', '#40206e'], planeta: '#ff8a5c', nave: '#e8ecff', fogo: '#ffb13d', destaque: '#ffe14d', semente: 11 },
  sons: (c, d) => [...tiros(d).flatMap(t => [[t - .18, 'laser'], [t, 'explosao']]), [d * .56, 'vento'], ...[...c.titulo.replace(/\s/g, '')].slice(0, 14).map((_, i) => [d * .6 + i * .07 + .2, i % 3 ? 'blip' : 'impacto']), [d * .78, 'vitoria']],
  desenhar(T, t, c, d) {
    const { w, h } = T, r = sorte(c.semente), X = tiros(d); T.ceu(c.fundo);
    for (let i = 0; i < 130; i++) { const x = r() * w, v = 30 + r() * 190, turbo = 1 + 5 * suave(faixa(t, d * .5, d * .56)) * (1 - suave(faixa(t, d * .58, d * .66))), y = (r() * h + t * v + (turbo - 1) * 22) % h, l = v / 45 * turbo; T.ret(x, y, 1, l, v > 170 ? '#ffffff' : '#9aa6ff', .3 + v / 320); }
    const pr = Math.min(w, h) * .2, pa = w * .8, pb = h * .2 + t * 4; for (let j = -pr; j <= pr; j++) for (let i = -pr; i <= pr; i++) if (i * i + j * j <= pr * pr) T.px(pa + i, pb + j, misturar(c.planeta, '#1a0f45', Math.max(0, Math.min(.75, Math.round(((i + j) / pr * .35 + .2 + .09 * Math.sin(j * .5 + Math.sin(i * .13 + t))) * 6) / 6)))); for (let k = 0; k < 400; k++) { const g = k / 400 * 6.2832, i = Math.cos(g) * pr * 1.65, j = Math.sin(g) * pr * .34 - i * .22; if (Math.sin(g) > 0 || i * i + j * j > pr * pr) T.ret(pa + i, pb + j, 2, 2, '#ffe6b8'); }
    const some = suave(faixa(t, d * .5, d * .58)), nx = w / 2 + Math.sin(t * 1.7) * w * .2 * (1 - some), ny = h * .72 + Math.sin(t * 3) * 4 - some * h * 1.2;
    X.forEach((q, k) => { const my = h * .72 - 110 - k * 12, mx = w / 2 + Math.sin(q * 1.7) * w * .2, z = t - q; if (z < 0) { const y = my + z * 90; for (const [i, j, m] of [[0, 0, 9], [-5, 3, 6], [5, -3, 6]]) T.circ(mx + i, y + j, m, '#8b7a9a'); T.circ(mx - 3, y - 2, 3, '#645673'); if (z > -.18) T.ret(mx - 1, h * .72 - 30 + (my - h * .72 + 30) * (z + .18) / .18, 3, 12, '#7dff8a'); } else if (z < .7) for (let i = 0; i < 26; i++) { const a = i * 2.4, v = 20 + (i * 37 % 70); T.ret(mx + Math.cos(a) * v * saida(z / .7), my + Math.sin(a) * v * saida(z / .7), 3, 3, ['#ffffff', c.fogo, '#ff5d5d'][i % 3], 1 - z / .7); } });
    if (ny > -40) { const p = (a, b, ww, hh, k) => T.ret(nx + a * 2, ny + b * 2, ww * 2, hh * 2, k), f = Math.floor(t * 20) % 3; p(-1, -10, 2, 3, c.destaque); p(-2, -7, 4, 14, c.nave); p(-4, -2, 8, 8, c.nave); p(-9, 3, 5, 5, misturar(c.nave, '#4a5bd0', .55)); p(4, 3, 5, 5, misturar(c.nave, '#4a5bd0', .55)); p(-9, 0, 1, 4, c.destaque); p(8, 0, 1, 4, c.destaque); p(-1, -4, 2, 4, '#3fd0ff'); p(-3, 7, 2, 3 + f + some * 6, c.fogo); p(1, 7, 2, 3 + (f + 1) % 3 + some * 6, c.fogo); }
    const t0 = d * .6; if (t > t0) { const fim = T.titulo(c.titulo, h * .36, c.destaque, { max: 5, linhas: 3, sombra: '#c23b22', onda: i => -(1 - quique((t - t0 - i * .07) / .7)) * h * .5 }), n = Math.floor((t - d * .78) * 22); if (n > 0) T.titulo(c.frase, fim + 10, '#ffffff', { max: 2, linhas: 3, mostrar: n, sombra: '#05061a' }); }
    for (const q of X) { const z = t - q; if (z > 0 && z < .22) T.tremer(Math.sin(z * 90) * 3 * (1 - z / .22), Math.cos(z * 70) * 3 * (1 - z / .22)); }
    T.escurecer(1 - suave(faixa(t, 0, .4)) + suave(faixa(t, d - .4, d)));
  },
};
