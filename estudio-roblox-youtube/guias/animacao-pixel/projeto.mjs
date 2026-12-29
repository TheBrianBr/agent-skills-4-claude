// Lê um projeto e desenha qualquer quadro. Usado pelo terminal e pelo estúdio.
import { Tela } from './motor.mjs';
export const FPS = 30, FORMATOS = { vertical: [270, 480], horizontal: [480, 270], quadrado: [270, 270] };
export function preparar(j, cenas) {
  const formato = j.formato ?? 'vertical'; if (!Object.hasOwn(FORMATOS, formato)) throw new Error(`formato deve ser ${Object.keys(FORMATOS).join(', ')}`);
  let t = 0; const partes = (j.cenas ?? [j]).map(x => {
    if (!Object.hasOwn(cenas, x.cena ?? '')) throw new Error(`cena desconhecida: ${x.cena}. Opções: ${Object.keys(cenas).join(', ')}`);
    const def = cenas[x.cena], dur = Math.round((x.duracao ?? def.duracao) * FPS) / FPS; if (!(dur >= 4 && dur <= 60)) throw new Error('cada cena deve ter de 4 a 60 segundos');
    const sobra = Object.keys(x.ajustes ?? {}).filter(k => !(k in def.padrao)); if (sobra.length) throw new Error(`ajuste desconhecido em ${x.cena}: ${sobra.join(', ')}`);
    const cfg = { ...def.padrao, ...x.ajustes }; def.validar?.(cfg); const p = { def, dur, cfg, ini: t }; t += dur; return p;
  });
  if (!partes.length) throw new Error('o projeto não tem cenas');
  return { partes, dur: t, wh: FORMATOS[formato], clima: j.clima ?? partes[0].def.clima, semente: j.semente ?? 1, eventos: partes.flatMap(p => p.def.sons(p.cfg, p.dur).map(([s, n]) => [s + p.ini, n])) };
}
export function quadro(P, t) { let p = P.partes[0]; for (const x of P.partes) if (t >= x.ini - 1e-6) p = x; const T = new Tela(...P.wh); p.def.desenhar(T, Math.max(0, t - p.ini), p.cfg, p.dur); return T.b; }
