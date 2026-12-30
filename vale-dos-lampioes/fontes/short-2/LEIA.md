# Como refazer o Short "A coruja dormiu"
Precisa de Node.js com `three` 0.170 (link `three` nesta pasta) e `playwright`, Python 3 com `numpy` e FFmpeg. Copie para cá `m6.txt` (de `python3 ../../testes/exportar.py luau 6 m6.txt`), `Fredoka-Bold.ttf` (de `meu-obby/fontes/short`) e `M.woff2` (Merriweather 700, do pacote `@fontsource/merriweather`).
1. `node v.cjs q 1080 1920 0:4` e o mesmo com `1:4`, `2:4` e `3:4` (podem rodar juntos)
2. `python3 som.py ../../../estudio-jogos-videos/skills/sons-do-estudio ../../sons`
3. `ffmpeg -i som.wav -af "highpass=f=35,aresample=192000,alimiter=limit=0.5:attack=2:release=60:level=0,volume=1.35,alimiter=limit=0.62:attack=2:release=60:level=0,aresample=48000,volume=-2.6dB" s2.wav`
4. `ffmpeg -framerate 30 -i q/%04d.jpg -i s2.wav -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a 256k -shortest -movflags +faststart short-2.mp4`

Tempos em `roteiro.js`, cenas e frases em `v.html`, boneco em `ator.js`. É uma prévia em 3D feita com as peças do mapa, não uma gravação do Roblox. As lanternas de papel que sobem no fim só existem no vídeo. Música e efeitos são próprios.
