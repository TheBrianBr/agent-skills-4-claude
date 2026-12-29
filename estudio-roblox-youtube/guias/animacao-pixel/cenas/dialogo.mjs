import { faixa, suave, boneco, quebrar, normal, misturar, sorte } from '../motor.mjs';
const RITMO = 22, tempos = (c, d) => { const n = c.falas.map(f => [...f.fala].length / RITMO + .9), k = Math.max(.001, (d - 1) / n.reduce((a, b) => a + b, 0)); let t = .6; return n.map(x => { const v = { ini: t, vel: RITMO / Math.min(1, k) }; t += x * k; return { ...v, fim: t }; }); };
export default {
  resumo: 'Conversa entre dois personagens, com caixa de fala e som de digitação. Boa para histórias.',
  duracao: 10, clima: 'noite',
  padrao: { lugar: 'Oficina', falas: [{ quem: 'Lia', fala: 'O jogo está pronto?' }, { quem: 'Tom', fala: 'Quase. Falta só uma coisa...' }, { quem: 'Lia', fala: 'O quê?' }, { quem: 'Tom', fala: 'Alguém para jogar!' }], personagens: { Lia: { roupa: '#ff5d8f', cabelo: '#5b2a1f', lenco: '#ffd84d' }, Tom: { roupa: '#3fa7ff', cabelo: '#20222e', lenco: '#7dff8a', pele: '#a96b47' } }, parede: '#3d3566', piso: '#7a4b3a', luz: '#ffd27a' },
  validar(c) { if (!c.falas?.length) throw new Error('coloque pelo menos uma fala'); for (const f of c.falas) if (!c.personagens[f.quem]) throw new Error(`personagem sem aparência: ${f.quem}`); },
  sons: (c, d) => tempos(c, d).flatMap((x, i) => { const n = [...c.falas[i].fala].length, l = []; for (let k = 0; k < n; k += 2) l.push([x.ini + k / x.vel, 'blip']); return l; }),
  desenhar(T, t, c, d) {
    const { w, h } = T, piso = Math.round(h * .58), nomes = Object.keys(c.personagens), Q = tempos(c, d);
    T.ret(0, 0, w, piso, c.parede); for (let y = 0; y < piso; y += 14) for (let x = (y / 14 % 2) * 14; x < w; x += 28) T.ret(x, y, 13, 1, misturar(c.parede, '#000000', .18));
    T.ret(0, piso, w, h - piso, c.piso); for (let y = piso; y < h; y += 12) T.ret(0, y, w, 1, misturar(c.piso, '#000000', .25)); T.ret(0, piso - 4, w, 4, misturar(c.parede, '#000000', .4));
    const jw = 62, jh = 58, jx = w / 2 - jw / 2, jy = piso - jh - Math.min(70, piso * .3); T.ret(jx - 4, jy - 4, jw + 8, jh + 8, '#5a3a2e'); T.ret(jx, jy, jw, jh, '#151a45'); const r = sorte(4); for (let i = 0; i < 16; i++) T.px(jx + r() * jw, jy + r() * jh, '#ffffff', .5 + .5 * Math.sin(t * 2 + i)); T.circ(jx + 44, jy + 16, 7, '#ffe9c9'); T.ret(jx + jw / 2 - 1, jy, 3, jh, '#5a3a2e'); T.ret(jx, jy + jh / 2, jw, 3, '#5a3a2e');
    const px = w * .12; T.ret(px - 14, piso - 62, 36, 62, '#4e3127'); for (let k = 0; k < 3; k++) { T.ret(px - 11, piso - 58 + k * 19, 30, 15, '#2b1a16'); for (let i = 0; i < 6; i++) T.ret(px - 10 + i * 5, piso - 55 + k * 19 + i % 2, 4, 12 - i % 2, ['#ff5d8f', '#4df3ff', '#ffd84d', '#7dff8a'][(i + k) % 4]); }
    const lx = w * .88, br = .1 + .02 * Math.sin(t * 3); T.ret(lx, piso - 74, 2, 74, '#2b1a16'); T.ret(lx - 8, piso - 86, 18, 13, c.luz); for (let i = 4; i > 0; i--) T.circ(lx + 1, piso - 78, i * 13, c.luz, br);
    const i = Q.findIndex(x => t >= x.ini && t < x.fim), f = c.falas[i < 0 ? 0 : i], n = i < 0 ? 0 : Math.floor((t - Q[i].ini) * Q[i].vel), total = [...f.fala].length;
    nomes.slice(0, 2).forEach((nome, k) => { const fala = i >= 0 && f.quem === nome, x = w * (k ? .69 : .31), y = piso + 34; T.ret(x - 22, y - 1, 44, 4, '#000000', .25); boneco(T, x, y - (fala && n < total ? Math.abs(Math.sin(t * 9)) * 2 : 0), { e: 3, t: t + k, virado: k === 1, falando: fala && n < total, ...c.personagens[nome] }); });
    if (i >= 0) {
      const bx = 10, bw = w - 20, por = suave(faixa(t, Q[i].ini - .1, Q[i].ini + .1)), linhas2 = quebrar(f.fala, bw - 24, 2), e = linhas2.length <= 4 && linhas2.length * 20 < h * .3 ? 2 : 1, L = e === 2 ? linhas2 : quebrar(f.fala, bw - 24, 1), bh = Math.max(56, L.length * 10 * e + 26), by = Math.min(h - bh - 10, h * .74);
      T.ret(bx, by + (1 - por) * 8, bw, bh, '#ffffff'); T.ret(bx + 2, by + 2 + (1 - por) * 8, bw - 4, bh - 4, '#161a3a'); const cn = c.personagens[f.quem].roupa, nx = nomes.indexOf(f.quem) ? bx + bw - 22 - normal(f.quem).length * 12 : bx + 8;
      T.ret(nx, by - 11, normal(f.quem).length * 12 + 10, 20, cn); T.texto(f.quem, nx + 6, by - 8, '#ffffff', { e: 2, sombra: '#161a3a' });
      let k = 0; L.forEach((l, j) => { if (n > k) T.texto(l, bx + 12, by + 17 + j * 10 * e, '#ffffff', { e, mostrar: n - k }); k += [...l].length + 1; }); if (n >= total && Math.floor(t * 4) % 2) T.texto('>', bx + bw - 16, by + bh - 13, c.luz);
    }
    const p = suave(faixa(t, 0, .5)); T.ret(0, 14, 12 * c.lugar.length * p + 26 * p, 22, '#161a3a', .85); if (p > .9) T.texto(c.lugar, 12, 18, c.luz, { e: 2 });
    T.escurecer(1 - suave(faixa(t, 0, .4)) + suave(faixa(t, d - .4, d)));
  },
};
