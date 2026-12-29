#!/usr/bin/env node
// Uso:
//   node animar.mjs lista                          mostra as cenas
//   node animar.mjs novo CENA projeto.json         cria um projeto para editar
//   node animar.mjs previa projeto.json folha.png  8 quadros em uma imagem (rápido)
//   node animar.mjs video projeto.json saida.mp4   vídeo final com som
import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path'; import { spawn } from 'node:child_process'; import { once } from 'node:events';
import { Tela, audio } from './motor.mjs';
const FORMATOS = { vertical: [270, 480], horizontal: [480, 270], quadrado: [270, 270] }, FPS = 30, ZOOM = 4;
const pasta = path.join(import.meta.dirname, 'cenas'), nomes = fs.readdirSync(pasta).filter(f => f.endsWith('.mjs')).map(f => f.slice(0, -4)).sort();
const falha = m => { console.error('Erro: ' + m); process.exit(1); };
const cena = async n => nomes.includes(n) ? (await import(`./cenas/${n}.mjs`)).default : falha(`cena desconhecida: ${n}. Opções: ${nomes.join(', ')}`);
const livre = f => { if (!f) falha('diga o nome do arquivo de saída'); if (fs.existsSync(f)) falha(`${f} já existe; escolha outro nome`); return f; };
async function ff(args, dados) {
  const p = spawn('ffmpeg', ['-n', '-loglevel', 'error', ...args], { stdio: ['pipe', 'inherit', 'inherit'] }); let erro; p.on('error', e => { erro = e; }); p.stdin.on('error', () => {});
  const fim = new Promise(r => p.on('close', r)); for (const b of dados()) { if (erro || p.exitCode !== null) break; if (!p.stdin.write(b)) await Promise.race([once(p.stdin, 'drain').catch(() => {}), fim]); } p.stdin.end();
  const cod = await fim; if (erro) falha('FFmpeg não encontrado; instale o FFmpeg'); if (cod) falha('o FFmpeg falhou');
}
async function abrir(arq) {
  let j; try { j = JSON.parse(fs.readFileSync(arq, 'utf8')); } catch (e) { falha(`não consegui ler ${arq}: ${e.message}`); }
  const partes = (j.cenas ?? [j]).map(x => ({ ...x })), formato = j.formato ?? 'vertical'; if (!FORMATOS[formato]) falha(`formato deve ser ${Object.keys(FORMATOS).join(', ')}`);
  let t = 0; for (const p of partes) { p.def = await cena(p.cena); p.dur = Math.round((p.duracao ?? p.def.duracao) * FPS) / FPS; if (!(p.dur >= 4 && p.dur <= 60)) falha('cada cena deve ter de 4 a 60 segundos'); const sobra = Object.keys(p.ajustes ?? {}).filter(k => !(k in p.def.padrao)); if (sobra.length) falha(`ajuste desconhecido em ${p.cena}: ${sobra.join(', ')}`); p.cfg = { ...p.def.padrao, ...p.ajustes }; p.def.validar?.(p.cfg); p.ini = t; t += p.dur; }
  return { partes, dur: t, wh: FORMATOS[formato], clima: j.clima ?? partes[0].def.clima, semente: j.semente ?? 1 };
}
function quadro(P, t) { const p = P.partes.findLast(x => t >= x.ini - 1e-6), T = new Tela(...P.wh); p.def.desenhar(T, Math.max(0, t - p.ini), p.cfg, p.dur); return T.b; }
const [, , acao, a, b] = process.argv;
try {
  if (acao === 'lista') for (const n of nomes) console.log(`${n.padEnd(10)} ${(await cena(n)).resumo}`);
  else if (acao === 'novo') { const d = await cena(a); fs.writeFileSync(livre(b), JSON.stringify({ cena: a, formato: 'vertical', duracao: d.duracao, clima: d.clima, ajustes: d.padrao }, null, 2) + '\n'); console.log(`Criado: ${b}`); }
  else if (acao === 'previa' || acao === 'video') {
    const P = await abrir(a), [w, h] = P.wh, raw = ['-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', `${w}x${h}`, '-r', String(FPS), '-i', 'pipe:0']; livre(b);
    if (acao === 'previa') await ff([...raw, '-vf', 'tile=4x2:padding=4', '-frames:v', '1', b], function* () { for (let i = 0; i < 8; i++) yield quadro(P, P.dur * (i + .6) / 8.4); });
    else {
      const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'pixel-')); try {
        const som = path.join(tmp, 'som.wav'); fs.writeFileSync(som, audio(P.dur, P.clima, P.partes.flatMap(p => p.def.sons(p.cfg, p.dur).map(([t, n]) => [t + p.ini, n])), P.semente));
        const n = Math.round(P.dur * FPS); await ff([...raw, '-i', som, '-vf', `scale=${w * ZOOM}:${h * ZOOM}:flags=neighbor:out_color_matrix=bt709,format=yuv420p`, '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-af', 'loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000', '-t', String(P.dur), '-c:v', 'libx264', '-crf', '16', '-preset', 'medium', '-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart', b], function* () { for (let i = 0; i < n; i++) yield quadro(P, i / FPS); });
      } finally { fs.rmSync(tmp, { recursive: true, force: true }); }
    }
    console.log(`Pronto: ${b} (${P.dur.toFixed(1)} s)`);
  } else falha('use: lista | novo CENA arquivo.json | previa projeto.json folha.png | video projeto.json saida.mp4');
} catch (e) { falha(e.message); }
