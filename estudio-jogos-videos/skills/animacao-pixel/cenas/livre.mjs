import { faixa, suave, saida, quique, mix } from '../motor.mjs';
const MOV = { linear: p => p, suave, saida, quique };
const TIPOS = {
  retangulo: (T, o, x, y, a, z) => T.ret(x - (o.largura ?? 20) * z / 2, y - (o.altura ?? 20) * z / 2, (o.largura ?? 20) * z, (o.altura ?? 20) * z, o.cor, a),
  circulo: (T, o, x, y, a, z) => T.circ(x, y, (o.raio ?? 10) * z, o.cor, a),
  texto: (T, o, x, y, a, z, t) => T.texto(o.texto, x, y, o.cor, { e: Math.max(1, Math.round((o.tamanho ?? 2) * z)), alin: 'centro', a, sombra: o.sombra, mostrar: o.digitar ? Math.floor((t - (o.de ?? 0)) * 16) : Infinity }),
  desenho: (T, o, x, y, a, z, t) => { const q = o.quadros ?? [o.desenho], D = q[Math.floor(t * (o.velocidade ?? 6)) % q.length], e = Math.max(1, Math.round((o.tamanho ?? 3) * z)), w = Math.max(...D.map(l => l.length)); D.forEach((l, j) => [...l].forEach((c, i) => { if (c !== '.' && c !== ' ') T.ret(x + ((o.virado ? w - 1 - i : i) - w / 2) * e, y + (j - D.length / 2) * e, e, e, o.paleta[c], a); })); },
};
export default {
  resumo: 'Projeto em branco: monte formas, textos e desenhos feitos com letras, com movimento e som, sem programar.',
  duracao: 6, clima: 'tarde',
  padrao: { fundo: ['#2b2d6e', '#f08a6c', '#ffe0a3'], objetos: [
    { tipo: 'circulo', x: .5, y: .36, raio: 34, cor: '#fff0b8', de: 0, ate: 6 },
    { tipo: 'retangulo', x: .5, y: .86, largura: 480, altura: 136, cor: '#3f8f5a' },
    { tipo: 'desenho', desenho: ['..aa....', '.aaaa.b.', 'aaaaaab.', 'awkaaab.', 'oaaaaaa.', '.aaaaa..', '..l.l...'], paleta: { a: '#ff8fb8', b: '#d9608f', w: '#ffffff', k: '#23202e', o: '#ffb13d', l: '#ffb13d' }, tamanho: 6, x: -.15, y: .665, para: { x: .5 }, de: .4, ate: 6, tempo: 1.8, movimento: 'saida', virado: true, balanco: 4 },
    { tipo: 'texto', texto: 'Sua ideia aqui', x: .5, y: .16, tamanho: 2, cor: '#ffffff', sombra: '#2b2d6e', de: 1.8, ate: 6, digitar: true },
  ], sons: [[.4, 'passo'], [.8, 'passo'], [1.2, 'passo'], [1.6, 'passo'], [2, 'pulo'], [3, 'sino']] },
  validar(c) { for (const [i, o] of (c.objetos ?? []).entries()) { const m = `objeto ${i + 1}: `; if (!TIPOS[o.tipo]) throw new Error(`${m}tipo deve ser ${Object.keys(TIPOS).join(', ')}`); if (o.movimento && !MOV[o.movimento]) throw new Error(`${m}movimento deve ser ${Object.keys(MOV).join(', ')}`); if (o.tipo === 'texto' && !o.texto) throw new Error(m + 'falta o texto'); if (o.tipo === 'desenho') { const D = o.quadros ?? [o.desenho]; for (const q of D) { if (!Array.isArray(q)) throw new Error(m + 'falta o desenho'); for (const k of q.join('')) if (k !== '.' && k !== ' ' && !o.paleta?.[k]) throw new Error(`${m}falta a cor da letra "${k}" na paleta`); } } else if (!o.cor) throw new Error(m + 'falta a cor'); } },
  sons: c => c.sons,
  desenhar(T, t, c, d) {
    T.ceu(c.fundo.length > 1 ? c.fundo : [c.fundo[0], c.fundo[0]]);
    for (const o of c.objetos) { const de = o.de ?? 0, ate = o.ate ?? d; if (t < de || t > ate) continue; const p = MOV[o.movimento ?? 'suave'](faixa(t, de, de + (o.tempo ?? 1))), x = mix(o.x, o.para?.x ?? o.x, p) * T.w, y = mix(o.y, o.para?.y ?? o.y, p) * T.h + (o.balanco ? Math.round(-Math.abs(Math.sin(t * 6)) * o.balanco) : 0); TIPOS[o.tipo](T, o, x, y, o.opacidade ?? 1, o.crescer ? quique(faixa(t, de, de + .8)) : 1, t); }
    T.escurecer(1 - suave(faixa(t, 0, .3)) + suave(faixa(t, d - .3, d)));
  },
};
