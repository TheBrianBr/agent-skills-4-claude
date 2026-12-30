# Como refazer o Short "5 jeitos de cair"
Precisa de Node.js com `three` (link `three` nesta pasta), `playwright`, Python 3 com `numpy` e FFmpeg. Copie para cá `../visual/depois.txt` e `../short/Fredoka-Bold.ttf`.
1. `node v.cjs q 1080 1920 0:4` e o mesmo com `1:4`, `2:4` e `3:4` (podem rodar juntos)
2. `python3 som.py ../../../estudio-jogos-videos/skills/sons-do-estudio`
3. `ffmpeg -i som.wav -af "highpass=f=35,aresample=192000,alimiter=limit=0.5:attack=2:release=60:level=0,volume=1.35,alimiter=limit=0.62:attack=2:release=60:level=0,aresample=48000,volume=-2.4dB" s2.wav`
4. `ffmpeg -framerate 30 -i q/%04d.jpg -i s2.wav -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a 256k -shortest -movflags +faststart short-2.mp4`

Frases, tempos e movimentos ficam em `cenas.js`. É uma prévia em 3D feita com as posições do mapa, não uma gravação do Roblox. Músicas e sons são do pacote `sons-do-estudio`.
