// Motor de pixel art sem dependências: desenha em memória, quadro a quadro.
export const lim = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v));
export const mix = (a, b, p) => a + (b - a) * p;
export const suave = p => { p = lim(p); return p * p * (3 - 2 * p); };
export const saida = p => 1 - (1 - lim(p)) ** 3;
export const quique = p => { p = lim(p); return p === 1 ? 1 : 1 - Math.cos(p * 14) * Math.exp(-p * 6); };
export const faixa = (t, a, b) => lim((t - a) / (b - a));
export function sorte(semente) { // números "aleatórios" sempre iguais para a mesma semente
  let s = semente >>> 0;
  return () => { s = (s + 0x6d2b79f5) >>> 0; let x = Math.imul(s ^ (s >>> 15), 1 | s); x = (x + Math.imul(x ^ (x >>> 7), 61 | x)) ^ x; return ((x ^ (x >>> 14)) >>> 0) / 4294967296; };
}
const cache = new Map();
export function cor(c) {
  if (Array.isArray(c)) return c;
  if (!cache.has(c)) {
    if (!/^#[0-9a-f]{6}$/i.test(c)) throw new Error(`cor inválida: ${c} (use #rrggbb)`);
    cache.set(c, [1, 3, 5].map(i => parseInt(c.slice(i, i + 2), 16)));
  }
  return cache.get(c);
}
export const misturar = (a, b, p) => { a = cor(a); b = cor(b); p = lim(p); return a.map((v, i) => Math.round(mix(v, b[i], p))); };

const LETRAS = {
  A: '01110100011000111111100011000110001', B: '11110100011000111110100011000111110', C: '01111100001000010000100001000001111',
  D: '11110100011000110001100011000111110', E: '11111100001000011110100001000011111', F: '11111100001000011110100001000010000',
  G: '01111100001000010011100011000101111', H: '10001100011000111111100011000110001', I: '11111001000010000100001000010011111',
  J: '00111000100001000010000101001001100', K: '10001100101010011000101001001010001', L: '10000100001000010000100001000011111',
  M: '10001110111010110101100011000110001', N: '10001110011010110011100011000110001', O: '01110100011000110001100011000101110',
  P: '11110100011000111110100001000010000', Q: '01110100011000110001101011001001101', R: '11110100011000111110101001001010001',
  S: '01111100001000001110000010000111110', T: '11111001000010000100001000010000100', U: '10001100011000110001100011000101110',
  V: '10001100011000110001100010101000100', W: '10001100011000110101101011101110001', X: '10001100010101000100010101000110001',
  Y: '10001100010101000100001000010000100', Z: '11111000010001000100010001000011111',
  0: '01110100011001110101110011000101110', 1: '00100011000010000100001000010001110', 2: '01110100010000100010001000100011111',
  3: '11110000010000101110000010000111110', 4: '00010001100101010010111110001000010', 5: '11111100001111000001000011000101110',
  6: '01110100001000011110100011000101110', 7: '11111000010001000100010000100001000', 8: '01110100011000101110100011000101110',
  9: '01110100011000101111000010000101110', '.': '00000000000000000000000000110001100', ',': '00000000000000000000011000010001000',
  '!': '00100001000010000100001000000000100', '?': '01110100010000100010001000000000100', ':': '00000011000110000000011000110000000',
  '-': '00000000000000011111000000000000000', '+': '00000001000010011111001000010000000', '/': '00001000100001000100010000100010000',
  '%': '11001110100001000100010000101110011', "'": '00100001000100000000000000000000000', '"': '01010010100000000000000000000000000',
  '(': '00010001000100001000010000010000010', ')': '01000001000001000010000100010001000', '#': '01010010101111101010111110101001010',
  '>': '01000001000001000001000100010001000', '<': '00010001000100010000010000010000010', '&': '01100100101010001000101011001001101',
  $: '00100011111010001110001011111000100', '*': '00000101010111011111011101010100000', '=': '00000000001111100000111110000000000', _: '00000000000000000000000000000011111',
};
const ACENTOS = { '\u0301': [[3, -2], [2, -1]], '\u0300': [[1, -2], [2, -1]], '\u0302': [[2, -2], [1, -1], [3, -1]], '\u0303': [[1, -2], [2, -1], [3, -2], [4, -2], [0, -1]], '\u0308': [[1, -2], [3, -2]], '\u0327': [[2, 7], [1, 8]] };
export const normal = s => String(s).toUpperCase().normalize('NFD').replace(/[’‘]/g, "'").replace(/[“”]/g, '"').replace(/[–—]/g, '-').replace(/…/g, '...');
export const largura = (s, e = 1) => { const n = [...normal(s)].filter(c => !ACENTOS[c]).length; return n ? (n * 6 - 1) * e : 0; };
export function quebrar(s, max, e = 1) {
  const linhas = [];
  for (const parte of String(s).split('\n')) {
    let l = '';
    for (const p of parte.split(/\s+/)) { const n = l ? l + ' ' + p : p; if (l && largura(n, e) > max) { linhas.push(l); l = p; } else l = n; }
    linhas.push(l);
  }
  return linhas;
}

export class Tela {
  constructor(w, h) { this.w = w; this.h = h; this.b = new Uint8Array(w * h * 3); }
  px(x, y, c, a = 1) {
    x = Math.round(x); y = Math.round(y);
    if (x < 0 || y < 0 || x >= this.w || y >= this.h || a <= 0) return;
    const i = (y * this.w + x) * 3; c = cor(c);
    if (a >= 1) { this.b[i] = c[0]; this.b[i + 1] = c[1]; this.b[i + 2] = c[2]; } else for (let k = 0; k < 3; k++) this.b[i + k] = mix(this.b[i + k], c[k], a);
  }
  ret(x, y, w, h, c, a = 1) {
    x = Math.round(x); y = Math.round(y); w = Math.round(w); h = Math.round(h); c = cor(c);
    for (let j = Math.max(0, y); j < Math.min(this.h, y + h); j++) for (let i = Math.max(0, x); i < Math.min(this.w, x + w); i++) this.px(i, j, c, a);
  }
  circ(x, y, r, c, a = 1) { for (let j = -Math.ceil(r); j <= r; j++) for (let i = -Math.ceil(r); i <= r; i++) if (i * i + j * j <= r * r) this.px(x + i, y + j, c, a); }
  linha(x0, y0, x1, y1, c, a = 1) { const n = Math.max(1, Math.ceil(Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)))); for (let i = 0; i <= n; i++) this.px(mix(x0, x1, i / n), mix(y0, y1, i / n), c, a); }
  ceu(cores, ate = this.h) { // degradê com pontilhado, como nos consoles antigos
    const M = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5], passos = (cores.length - 1) * 4;
    const tons = Array.from({ length: passos + 1 }, (_, i) => { const k = Math.min(cores.length - 2, Math.floor(i / 4)); return misturar(cores[k], cores[k + 1], i / 4 - k); });
    for (let y = 0; y < ate; y++) { const v = y / ate * passos, b = Math.floor(v), f = v - b; for (let x = 0; x < this.w; x++) this.px(x, y, tons[Math.min(passos, b + (f > (M[(y % 4) * 4 + x % 4] + .5) / 16 ? 1 : 0))]); }
  }
  texto(s, x, y, c, { e = 1, alin = 'esq', sombra, a = 1, mostrar = Infinity, onda } = {}) {
    s = normal(s); const L = largura(s, e); if (alin === 'centro') x -= L / 2; else if (alin === 'dir') x -= L; x = Math.round(x); y = Math.round(y);
    let n = -1;
    for (const ch of s) {
      const ac = ACENTOS[ch]; if (!ac) n++; if (n >= mostrar) break;
      const pts = ac || []; if (!ac && LETRAS[ch]) for (let i = 0; i < 35; i++) if (LETRAS[ch][i] === '1') pts.push([i % 5, Math.floor(i / 5)]);
      const dy = onda ? Math.round(onda(n)) : 0;
      if (sombra) for (const [i, j] of pts) this.ret(x + (n * 6 + i) * e + e, y + j * e + e + dy, e, e, sombra, a);
      for (const [i, j] of pts) this.ret(x + (n * 6 + i) * e, y + j * e + dy, e, e, c, a);
    }
  }
  // Título centralizado que escolhe sozinho o maior tamanho que cabe.
  titulo(s, y, c, { max = 4, linhas = 3, margem = 16, ...o } = {}) {
    const m = this.w - margem * 2; let e = max, l;
    for (; e > 1; e--) { l = quebrar(s, m, e); if (l.length <= linhas && l.every(k => largura(k, e) <= m)) break; }
    l = quebrar(s, m, e); let antes = 0;
    l.forEach((k, i) => { const ini = antes, n = [...k].length; if ((o.mostrar ?? Infinity) > ini) this.texto(k, this.w / 2, y + i * 11 * e, c, { e, alin: 'centro', ...o, mostrar: (o.mostrar ?? Infinity) - ini, onda: o.onda && (j => o.onda(j + ini)) }); antes += n; });
    return y + l.length * 11 * e;
  }
  escurecer(p) { if (p > 0) for (let i = 0; i < this.b.length; i++) this.b[i] *= 1 - lim(p); }
  tremer(dx, dy) { dx = Math.round(dx); dy = Math.round(dy); if (!dx && !dy) return; const c = this.b.slice(); for (let y = 0; y < this.h; y++) for (let x = 0; x < this.w; x++) { const o = (lim(y + dy, 0, this.h - 1) * this.w + lim(x + dx, 0, this.w - 1)) * 3; const i = (y * this.w + x) * 3; this.b[i] = c[o]; this.b[i + 1] = c[o + 1]; this.b[i + 2] = c[o + 2]; } }
}

// Personagem original, feito de blocos. (x, y) é o ponto entre os pés.
export function boneco(T, x, y, { e = 2, acao = 'parado', t = 0, roupa = '#ff7a3d', cabelo = '#3a2540', pele = '#f2b98a', calca = '#33406b', lenco = '#ffe14d', virado = false, falando = false } = {}) {
  const r = (i, j, w, h, c) => T.ret(x + (virado ? -(i + w) : i) * e, y + j * e, w * e, h * e, c);
  const f = Math.floor(t * 10) % 4, corre = acao === 'corre', pula = acao === 'pula';
  const sobe = corre ? (f % 2 ? -1 : 0) : pula ? -1 : Math.floor(t * 2) % 2 ? 0 : -1, passo = corre ? [3, 1, -2, 1][f] : pula ? 2 : 0;
  r(-3 - passo, -5, 3, corre && f === 0 ? 4 : 5, calca); r(0 + passo, -5, 3, corre && f === 2 ? 4 : 5, calca);
  r(-4 - passo, corre && f === 0 ? -2 : -1, 4, 1, '#1c1a2b'); r(0 + passo, corre && f === 2 ? -2 : -1, 4, 1, '#1c1a2b');
  if (corre || pula) { r(-9 - (f % 2), -11 + sobe, 6, 2, lenco); }
  r(-4, -12 + sobe, 8, 8, roupa); r(-4, -12 + sobe, 2, 8, misturar(roupa, '#000000', .2)); r(corre ? passo - 1 : 1, pula ? -14 : -10 + sobe, 2, 5, misturar(roupa, '#ffffff', .25));
  r(-4, -13 + sobe, 8, 2, lenco); r(-5, -22 + sobe, 10, 9, pele); r(-6, -24 + sobe, 11, 4, cabelo); r(-6, -21 + sobe, 3, 5, cabelo);
  if (t % 3 > .12) { r(0, -18 + sobe, 1, 2, '#1c1a2b'); r(3, -18 + sobe, 1, 2, '#1c1a2b'); }
  if (falando && Math.floor(t * 9) % 2) r(1, -15 + sobe, 2, 1, '#8b2f3f');
}

// Faixa de explicação no rodapé, com número da etapa e barra de progresso.
export function etapa(T, i, total, texto, q, c) {
  const { w, h } = T, y = Math.round(h * .82), cabe = e => { const L = quebrar(texto, w - 54, e); return y + (L.length - 1) * 11 * e + 7 * e <= h - 10 ? L : null; }, e = cabe(2) ? 2 : 1, L = cabe(2) ?? quebrar(texto, w - 54, 1);
  T.ret(0, y - 9, w, h - y + 9, '#17131f', .93); T.texto(String(i + 1), 14, y, c, { e: 3 }); let n = Math.floor(q * 30);
  L.forEach((l, k) => { if (n > 0) T.texto(l, 40, y + k * 11 * e, '#ffffff', { e, mostrar: n }); n -= [...l].length; });
  for (let k = 0; k < total; k++) T.ret(14 + k * ((w - 28) / total), h - 5, (w - 28) / total - 3, 2, '#ffffff', k <= i ? .9 : .25);
}
// Etiqueta com linha apontando para um ponto do desenho.
export function etiqueta(T, texto, x, y, ax, ay, a = 1) { if (a <= 0) return; const L = largura(normal(texto)) + 6; x = lim(x, L + 2, T.w - 3); T.linha(ax, ay, x - L / 2, y + 4, '#ffffff', a); T.circ(ax, ay, 2, '#ffffff', a); T.ret(x - L, y - 4, L + 2, 15, '#17131f', a * .92); T.texto(texto, x - 2, y, '#ffffff', { alin: 'dir', a }); }

// ---------- som ----------
const R = 44100, nota = k => 440 * 2 ** ((k - 69) / 12);
export const CLIMAS = {
  aventura: { bpm: 140, baixo: .3, acordes: [[60, 64, 67, 72], [67, 71, 74, 79], [57, 60, 64, 69], [65, 69, 72, 77]], bateria: 1, onda: 1 },
  noite: { bpm: 92, baixo: .4, acordes: [[57, 60, 64, 67], [53, 57, 60, 64], [60, 64, 67, 71], [55, 59, 62, 65]], bateria: .6, onda: 0 },
  misterio: { bpm: 70, baixo: .5, acordes: [[57, 60, 64, 69], [56, 59, 64, 68], [53, 57, 60, 65], [52, 56, 59, 64]], bateria: 0, onda: 0 },
  ciencia: { bpm: 104, baixo: .3, acordes: [[60, 64, 67, 71], [62, 65, 69, 72], [57, 60, 64, 67], [65, 69, 72, 76]], bateria: .35, onda: 0 },
  tarde: { bpm: 84, baixo: .35, acordes: [[65, 69, 72, 76], [64, 67, 71, 74], [62, 65, 69, 72], [60, 64, 67, 71]], bateria: .3, onda: 0 },
  arcade: { bpm: 156, baixo: .32, acordes: [[57, 60, 64, 69], [53, 57, 60, 65], [60, 64, 67, 72], [55, 59, 62, 67]], bateria: 1, onda: 1 },
};
export function audio(dur, clima, eventos, semente = 1) {
  const n = Math.ceil(dur * R), mus = new Float32Array(n), fx = new Float32Array(n), r = sorte(semente);
  const por = (alvo, t, d, f) => { const i0 = Math.round(t * R), m = Math.min(n - i0, d * R); for (let i = Math.max(0, -i0); i < m; i++) alvo[i0 + i] += f(i / R); };
  const seno = (f, p) => Math.sin(6.28318 * f * p), quad = (f, p) => (seno(f, p) + seno(3 * f, p) / 3 + seno(5 * f, p) / 5) * .8;
  if (clima !== 'nenhum') {
    const C = CLIMAS[clima]; if (!C) throw new Error(`clima desconhecido: ${clima} (use ${Object.keys(CLIMAS).join(', ')} ou nenhum)`);
    const b = 60 / C.bpm / 2, desenho = [0, 2, 1, 3, 2, 3, 1, 2];
    for (let k = 0; k * b < dur; k++) {
      const a = C.acordes[Math.floor(k / 8) % 4], f = nota(a[desenho[k % 8]] + 12), g = nota(a[0] - 24);
      if (r() < .88) por(mus, k * b, .5, p => (C.onda ? quad : seno)(f, p) * .16 * Math.exp(-p * 7) * Math.min(1, p * 200));
      if (k % 2 === 0) por(mus, k * b, b * 2, p => (seno(g, p) + .4 * seno(2 * g, p)) * C.baixo * Math.exp(-p * 3) * Math.min(1, p * 200));
      if (k % 8 === 0) for (const x of a) por(mus, k * b, b * 8, p => seno(nota(x), p) * .045 * Math.min(1, p * 4) * Math.min(1, Math.max(0, b * 8 - p) * 4));
      if (C.bateria && k % 4 === 0) por(mus, k * b, .15, p => Math.sin(6.28 * (48 * p + 3 * (1 - Math.exp(-p * 30)))) * .5 * C.bateria * Math.exp(-p * 22));
      if (C.bateria && k % 4 === 2) por(mus, k * b, .1, p => (r() * 2 - 1) * .16 * C.bateria * Math.exp(-p * 40));
    }
  }
  const varre = (a, z, d, v, q = 1) => p => { const f = a + (z - a) * p / d / 2; return (q ? quad : seno)(f, p) * v * Math.exp(-p * 4 / d) * Math.min(1, p * 400); };
  const ruido = (d, v, k) => { let u = 0; return p => (u += ((r() * 2 - 1) - u) * k) * v * Math.exp(-p * 5 / d); };
  const SONS = { // 22 efeitos
    pulo: [.18, () => varre(260, 700, .18, .22)], moeda: [.3, () => p => quad(p < .07 ? 988 : 1319, p) * .2 * Math.exp(-p * 9)], blip: [.05, () => { const f = 380 + r() * 120; return p => quad(f, p) * .12 * Math.exp(-p * 50); }],
    impacto: [.35, () => { const u = ruido(.35, .7, .25); return p => u(p) + Math.sin(6.28 * (45 * p + 4 * (1 - Math.exp(-p * 20)))) * .6 * Math.exp(-p * 10); }],
    explosao: [.6, () => ruido(.6, 1, .18)], vento: [1.2, () => { const u = ruido(9, .5, .05); return p => u(p) * Math.sin(3.14 * Math.min(1, p / 1.2)); }], sino: [1.6, () => p => (seno(880, p) + .5 * seno(2217, p) + .3 * seno(1320, p)) * .16 * Math.exp(-p * 3)],
    laser: [.16, () => varre(1400, 200, .16, .16)], vitoria: [.9, () => p => { const k = Math.min(3, Math.floor(p / .11)), q = p - k * .11; return quad(nota([72, 76, 79, 84][k]), p) * .2 * Math.exp(-q * 4); }], trovao: [1.8, () => ruido(1.8, 1.6, .04)],
    gota: [.2, () => p => seno(500 + 900 * p / .2, p) * .2 * Math.exp(-p * 22)], bolha: [.16, () => { const f = 220 + r() * 260; return p => seno(f + 700 * p, p) * .16 * Math.sin(3.14 * Math.min(1, p / .16)); }],
    passo: [.07, () => ruido(.07, .6, .12)], clique: [.03, () => p => quad(1900, p) * .12 * Math.exp(-p * 160)], tecla: [.05, () => ruido(.05, .25, .5)], erro: [.4, () => p => quad(p < .16 ? 196 : 147, p) * .18 * Math.exp(-(p % .16) * 5)],
    alarme: [.8, () => p => quad(Math.floor(p / .2) % 2 ? 660 : 880, p) * .13], coracao: [.5, () => p => Math.sin(6.28 * 52 * p) * .7 * (Math.exp(-p * 20) + (p > .2 ? .7 * Math.exp(-(p - .2) * 20) : 0))],
    fogo: [1.5, () => { const u = ruido(9, .35, .3); return p => u(p) * (r() > .985 ? 3 : .5) * Math.sin(3.14 * Math.min(1, p / 1.5)); }], motor: [1, () => p => quad(55 + 45 * p, p) * .14 * Math.sin(3.14 * Math.min(1, p))],
    subida: [.8, () => p => quad(220 * 2 ** (p * 2.5), p) * .12 * Math.min(1, p * 8) * Math.min(1, (.8 - p) * 12)], queda: [.7, () => p => quad(880 * 2 ** (-p * 3.2), p) * .14 * Math.min(1, (.7 - p) * 12)],
  };
  for (const [t, nome] of eventos) { const s = SONS[nome]; if (!s) throw new Error(`som desconhecido: ${nome}`); if (t < dur) por(fx, t, s[0], s[1]()); }
  // a música abaixa um pouco quando há efeito, e tudo termina suave
  let env = 0, pico = 0; const o = new Float32Array(n);
  for (let i = 0; i < n; i++) { env = Math.max(Math.abs(fx[i]), env * .9998); o[i] = (mus[i] * (1 - .5 * Math.min(1, env * 3)) + fx[i] * 1.3) * Math.min(1, (n - i) / R / .5, i / 400); pico = Math.max(pico, Math.abs(o[i])); }
  const w = new Uint8Array(44 + n * 2), v = new DataView(w.buffer), txt = (q, p) => [...q].forEach((k, i) => { w[p + i] = k.charCodeAt(0); });
  txt('RIFF', 0); v.setUint32(4, 36 + n * 2, true); txt('WAVEfmt ', 8); v.setUint32(16, 16, true); v.setUint16(20, 1, true); v.setUint16(22, 1, true); v.setUint32(24, R, true); v.setUint32(28, R * 2, true); v.setUint16(32, 2, true); v.setUint16(34, 16, true); txt('data', 36); v.setUint32(40, n * 2, true);
  for (let i = 0; i < n; i++) v.setInt16(44 + i * 2, Math.round(o[i] / (pico || 1) * 29000), true);
  return w;
}
