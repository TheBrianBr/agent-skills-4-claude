import { sorte, faixa, suave, misturar, lim } from '../motor.mjs';
export default {
  resumo: 'Barco à vela navegando ao pôr do sol, com ondas, reflexo e gaivotas. Boa para clima calmo, música e citações.',
  duracao: 10, clima: 'tarde',
  padrao: { titulo: 'Sem pressa', frase: 'O vento leva a gente', ceu: ['#2a2458', '#a8456f', '#ff9a5c', '#ffe0a0'], mar: '#23406e', sol: '#fff0b0', velas: '#fff4e2', listra: '#ff8f5c', casco: '#7a3b32', velocidade: 1, gaivotas: 4, semente: 12 },
  validar(c) { if (!(c.velocidade >= 0 && c.velocidade <= 4)) throw new Error('velocidade deve ficar entre 0 e 4'); if (!(c.gaivotas >= 0 && c.gaivotas <= 20)) throw new Error('use de 0 a 20 gaivotas'); },
  sons: (c, d) => [[.2, 'vento'], [d * .35, 'vento'], [d * .7, 'vento'], [1, 'sino'], ...[...Array(Math.floor(d / 1.6))].map((_, i) => [1.2 + i * 1.6, 'gota'])],
  desenhar(T, t, c, d) {
    const { w, h } = T, mar = Math.round(h * .6), v = c.velocidade, sx = w * .64, r = sorte(c.semente);
    T.ceu(c.ceu, mar);
    for (let i = 3; i > 0; i--) T.circ(sx, mar - 20, 26 + i * 12, c.sol, .1); T.circ(sx, mar - 20, 26, c.sol);
    for (let i = 0; i < 7; i++) { const lw = 40 + r() * 70, y = h * .1 + r() * h * .3, x = (r() * (w + 160) + t * (2 + r() * 3)) % (w + 160) - 100, k = misturar(c.ceu[1], c.ceu[3], .35 + r() * .4); T.ret(x, y, lw, 3, k, .7); T.ret(x + 10, y - 3, lw * .5, 3, k, .7); T.ret(x + lw * .3, y + 3, lw * .6, 2, k, .45); }
    for (let x = 0; x < w; x++) { const u = x + t * 1.2 * v, a = Math.max(0, 12 * Math.sin(u * .018 + 1) + 5 * Math.sin(u * .06)); T.ret(x, mar - a, 1, a, misturar(c.ceu[1], c.mar, .45)); }
    for (let i = 0; i < c.gaivotas; i++) { const x = (r() * (w + 60) + t * (9 + r() * 9)) % (w + 60) - 30, y = h * (.16 + r() * .2) + Math.sin(t * 1.4 + i) * 5, b = Math.sin(t * 7 + i * 2) * 3; T.linha(x - 6, y - b, x, y, '#2a2040'); T.linha(x, y, x + 6, y - b, '#2a2040'); }
    // mar: reflexo do céu e caminho de luz do sol
    const copia = T.b.slice(); for (let y = mar; y < h; y++) { const dy = y - mar, p = dy / (h - mar), on = Math.round(Math.sin(y * .5 + t * 2.4) * (1 + p * 5)), de = Math.max(0, Math.round(mar - 1 - dy * 1.5)); for (let x = 0; x < w; x++) { const i = (de * w + lim(x + on, 0, w - 1)) * 3; T.px(x, y, misturar([copia[i], copia[i + 1], copia[i + 2]], c.mar, .45 + p * .33)); if (Math.abs(x - sx + on * 3) < 10 + dy * .22 && Math.sin(y * 1.3 + Math.sin(x * .12) * 2 + t * 3) > .1) T.px(x, y, c.sol, .55 * (1 - p * .6)); } }
    // barco: primeiro o reflexo, depois o próprio barco
    const e = Math.min(1.35, h / 330), bx = w * .4 + Math.sin(t * .5 * v) * w * .06, by = mar + h * .085 + Math.sin(t * 1.7) * 2.5, giro = Math.sin(t * 1.3) * .05 + .03, sopro = 2 + Math.sin(t * 2.2), linha = by + 9 * e, passo = .7 / e;
    const barco = P => {
      for (let y = -96; y < -8; y += passo) { const p = (y + 96) / 88, m = p * 44 + Math.sin(p * 3.14) * sopro * 2; for (let x = 3; x < 3 + m; x += passo) P(x, y, p > .56 && p < .68 ? c.listra : misturar(c.velas, c.ceu[1], x > m * .72 ? .3 : 0)); }
      for (let y = -84; y < -10; y += passo) { const p = (y + 84) / 74, m = p * 29 + Math.sin(p * 3.14) * sopro; for (let x = -m; x < -2; x += passo) P(x, y, misturar(c.velas, c.ceu[2], .22)); }
      for (let y = -102; y < -5; y += passo) for (let x = -1; x < 1.5; x += passo) P(x, y, '#4a2a2a');
      for (let x = 0; x < 13; x += passo) for (let y = 0; y < 6; y += passo) P(x + 1, -108 + y + Math.sin(x * .6 - t * 8) * 1.3, c.listra);
      for (let y = -6; y < 13; y += passo) { const p = (y + 6) / 19; for (let x = -42 + p * p * 16; x < 48 - p * 20; x += passo) P(x, y, y < -3 ? misturar(c.casco, '#ffffff', .45) : y > 6 ? misturar(c.casco, '#000000', .3) : c.casco); }
    };
    const pos = (x, y) => [Math.round(bx + (x - y * giro) * e), Math.round(by + (y + x * giro * .6) * e)], espelho = new Map();
    barco((x, y, k) => { const [a, b] = pos(x, y), yy = Math.round(linha + (linha - b) * .8); if (yy > linha - 2 && yy < h) espelho.set(yy * 4096 + a, k); });
    for (const [i, k] of espelho) { const y = Math.floor(i / 4096), p = (y - linha) / (h - linha); T.px(i % 4096 + Math.round(Math.sin(y * .55 + t * 2.6) * (1 + p * 6)), y, misturar(k, c.mar, .35), .6 * (1 - p * .7)); }
    barco((x, y, k) => { const [a, b] = pos(x, y); if (b < linha + Math.sin(a * .16 + t * 3) * 1.4) T.px(a, b, k); });
    for (let x = -36 * e; x < 40 * e; x++) if (Math.sin(x * .5 + t * 6) > -.3) T.px(bx + x, linha + Math.sin((bx + x) * .16 + t * 3) * 1.4, '#ffffff', .75);
    const q = sorte(8); for (let i = 0; i < 70; i++) { const y = mar + 4 + q() * (h - mar), p = (y - mar) / (h - mar), x = ((q() * (w + 40) - t * v * (8 + p * 34)) % (w + 40) + w + 40) % (w + 40) - 20; T.ret(x, y, 4 + p * 12, 1, '#ffffff', .22 + .16 * Math.sin(t * 2 + i)); }
    for (let i = 0; i < 26 * Math.min(1, v); i++) { const u = (q() + t * .7 * v) % 1; T.ret(bx - 34 * e - u * 46, linha + 1 + (q() - .3) * 7 * u, 3, 1, '#ffffff', .75 * (1 - u)); }
    const a = suave(faixa(t, .8, 1.6)); if (a > 0) T.titulo(c.titulo, h * .07, '#ffffff', { max: 4, linhas: 2, a, sombra: c.ceu[0] }); const n = Math.floor((t - 2.4) * 14); if (n > 0) T.titulo(c.frase, h * .86, '#ffffff', { max: 2, linhas: 2, mostrar: n, sombra: '#101a36' });
    T.escurecer(1 - suave(faixa(t, 0, .7)) + suave(faixa(t, d - .7, d)));
  },
};
