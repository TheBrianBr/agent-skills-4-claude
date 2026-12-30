# Como refazer o Short
Precisa de Node.js com `three` (link `three` nesta pasta), `playwright`, Python 3 e FFmpeg. Copie `../visual/depois.txt` para cá.
1. `node v.cjs q 1080 1920 0:4` e o mesmo com `1:4`, `2:4` e `3:4` (podem rodar juntos)
2. `python3 som.py`
3. `ffmpeg -framerate 30 -i q/%04d.jpg -i som.wav -af loudnorm=I=-14:TP=-1.5,aresample=48000 -c:v libx264 -crf 17 -pix_fmt yuv420p -c:a aac -shortest short.mp4`

Textos, câmeras e movimentos ficam em `cenas.js`. Música e sons são originais. Fonte Fredoka, licença SIL OFL 1.1 (https://openfontlicense.org).
