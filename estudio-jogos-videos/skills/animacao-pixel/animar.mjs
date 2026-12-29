#!/usr/bin/env node
import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path'; import http from 'node:http'; import { spawn } from 'node:child_process'; import { once } from 'node:events'; import { fileURLToPath } from 'node:url';
import { audio } from './motor.mjs'; import { preparar, quadro, FPS } from './projeto.mjs';
const AJUDA = `Uso:
  node animar.mjs estudio                             abre o estúdio no navegador
  node animar.mjs lista                               mostra as cenas
  node animar.mjs novo CENA projeto.json              cria um projeto (use "livre" para começar em branco)
  node animar.mjs previa projeto.json folha.png       8 quadros em uma imagem
  node animar.mjs video  projeto.json saida.mp4 [4k]  vídeo com som
  node animar.mjs gif    projeto.json saida.gif       animação sem som
  node animar.mjs imagem projeto.json saida.png [s]   um quadro, no segundo escolhido`;
const aqui = path.dirname(fileURLToPath(import.meta.url)), nomes = fs.readdirSync(path.join(aqui, 'cenas')).filter(f => f.endsWith('.mjs')).map(f => f.slice(0, -4)).sort(), cenas = {};
for (const n of nomes) cenas[n] = (await import(`./cenas/${n}.mjs`)).default;
const livre = f => { if (!f) throw new Error('diga o nome do arquivo de saída'); if (fs.existsSync(f)) throw new Error(`${f} já existe; escolha outro nome`); return f; };
const ler = f => { try { return JSON.parse(fs.readFileSync(f, 'utf8')); } catch (e) { throw new Error(`não consegui ler ${f}: ${e.message}`); } };
async function ff(args, dados) {
  const p = spawn('ffmpeg', ['-n', '-loglevel', 'error', ...args], { stdio: ['pipe', 'inherit', 'inherit'] }); let erro; p.on('error', e => { erro = e; }); p.stdin.on('error', () => {});
  const fim = new Promise(r => p.on('close', r)); for (const b of dados()) { if (erro || p.exitCode !== null) break; if (!p.stdin.write(b)) await Promise.race([once(p.stdin, 'drain').catch(() => {}), fim]); else await new Promise(setImmediate); } p.stdin.end();
  const cod = await fim; if (erro) throw new Error('FFmpeg não encontrado; instale o FFmpeg'); if (cod) throw new Error('o FFmpeg falhou');
}
async function exportar(tipo, j, saida, extra) {
  const P = preparar(j, cenas), [w, h] = P.wh, n = Math.round(P.dur * FPS), z = extra === '4k' ? 8 : 4, raw = ['-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', `${w}x${h}`, '-r', String(tipo === 'gif' ? FPS / 2 : FPS), '-i', 'pipe:0'], amplia = k => `scale=${w * k}:${h * k}:flags=neighbor`; livre(saida);
  const todos = passo => function* () { for (let i = 0; i < n; i += passo) yield quadro(P, i / FPS); };
  if (tipo === 'previa') await ff([...raw, '-vf', 'tile=4x2:padding=4', '-frames:v', '1', saida], function* () { for (let i = 0; i < 8; i++) yield quadro(P, P.dur * (i + .6) / 8.4); });
  else if (tipo === 'imagem') { const s = Number(extra ?? P.dur / 2); if (!(s >= 0 && s < P.dur)) throw new Error(`o segundo deve ficar entre 0 e ${P.dur}`); await ff([...raw, '-vf', amplia(4), '-frames:v', '1', saida], function* () { yield quadro(P, s); }); }
  else if (tipo === 'gif') await ff([...raw, '-filter_complex', `${amplia(2)},split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=none:diff_mode=rectangle`, saida], todos(2));
  else {
    const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'pixel-')); try {
      const som = path.join(tmp, 'som.wav'); fs.writeFileSync(som, audio(P.dur, P.clima, P.eventos, P.semente));
      await ff([...raw, '-i', som, '-vf', `${amplia(z)}:out_color_matrix=bt709,format=yuv420p`, '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-af', 'loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000', '-t', String(P.dur), '-c:v', 'libx264', '-crf', '16', '-preset', z === 8 ? 'veryfast' : 'medium', '-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart', saida], todos(1));
    } finally { fs.rmSync(tmp, { recursive: true, force: true }); }
  }
  return `Pronto: ${saida} (${P.dur.toFixed(1)} s)`;
}
function estudio(porta) {
  const pasta = path.resolve('videos-pixel'), EXT = { video: 'mp4', '4k': 'mp4', gif: 'gif', imagem: 'png', projeto: 'json' }; let ocupado = false;
  const servidor = http.createServer(async (q, r) => {
    const resp = (c, t, b) => { r.writeHead(c, { 'content-type': t + '; charset=utf-8', 'cache-control': 'no-store' }); r.end(b); }, json = (c, o) => resp(c, 'application/json', JSON.stringify(o));
    // só aceita pedidos desta própria página, neste computador
    const host = q.headers.host, meus = [`localhost:${servidor.address().port}`, `127.0.0.1:${servidor.address().port}`]; if (!meus.includes(host) || (q.headers.origin && q.headers.origin !== `http://${host}`)) return json(403, { erro: 'acesso negado' });
    const u = q.url.split('?')[0];
    if (q.method === 'GET') { if (u === '/') return resp(200, 'text/html', fs.readFileSync(path.join(aqui, 'estudio.html'))); if (u === '/cenas.json') return json(200, nomes); if (u === '/motor.mjs' || u === '/projeto.mjs' || nomes.some(n => u === `/cenas/${n}.mjs`)) return resp(200, 'text/javascript', fs.readFileSync(path.join(aqui, u))); return json(404, { erro: 'não encontrado' }); }
    if (q.method !== 'POST' || u !== '/exportar' || !/^application\/json/.test(q.headers['content-type'] ?? '')) return json(400, { erro: 'pedido inválido' });
    if (ocupado) return json(409, { erro: 'já existe uma exportação em andamento' }); ocupado = true;
    try {
      let b = ''; for await (const k of q) { b += k; if (b.length > 1e6) throw new Error('projeto grande demais'); } const { tipo, projeto, segundo } = JSON.parse(b); if (!Object.hasOwn(EXT, tipo)) throw new Error('tipo inválido');
      fs.mkdirSync(pasta, { recursive: true }); const nome = `animacao-${new Date().toISOString().slice(0, 19).replace(/[:T]/g, '-')}.${EXT[tipo]}`, arq = path.join(pasta, nome);
      if (tipo === 'projeto') { preparar(projeto, cenas); fs.writeFileSync(livre(arq), JSON.stringify(projeto, null, 2) + '\n'); } else await exportar(tipo === '4k' ? 'video' : tipo, projeto, arq, tipo === '4k' ? '4k' : tipo === 'imagem' ? segundo : undefined); json(200, { arquivo: arq });
    } catch (e) { json(400, { erro: e.message }); } finally { ocupado = false; }
  });
  servidor.on('error', e => { console.error('Erro: ' + (e.code === 'EADDRINUSE' ? `a porta ${porta} está em uso; tente: node animar.mjs estudio ${porta + 1}` : e.message)); process.exit(1); });
  servidor.listen(porta, '127.0.0.1', () => console.log(`Estúdio aberto em http://localhost:${servidor.address().port}\nOs arquivos vão para ${pasta}\nPara fechar, aperte Ctrl+C.`));
}
const [, , acao, a, b, extra] = process.argv;
try {
  if (acao === 'estudio') estudio(Number(a ?? 4321));
  else if (acao === 'lista') for (const n of nomes) console.log(`${n.padEnd(11)}${cenas[n].resumo}`);
  else if (acao === 'novo') { const d = cenas[a]; if (!d) throw new Error(`cena desconhecida: ${a}. Opções: ${nomes.join(', ')}`); fs.writeFileSync(livre(b), JSON.stringify({ cena: a, formato: 'vertical', duracao: d.duracao, clima: d.clima, ajustes: d.padrao }, null, 2) + '\n'); console.log(`Criado: ${b}`); }
  else if (['previa', 'video', 'gif', 'imagem'].includes(acao)) console.log(await exportar(acao, ler(a), b, extra));
  else { console.log(AJUDA); process.exitCode = acao ? 1 : 0; }
} catch (e) { console.error('Erro: ' + e.message); process.exitCode = 1; }
