# Como refazer as imagens e o Short
Precisa de Node.js com `playwright`, FFmpeg, o interpretador `luau` e a pasta do pacote `three` 0.170 dentro de uma pasta de trabalho.
1. Para cada passo de 0 a 6: `python3 ../testes/exportar.py luau 6 TRABALHO/m6.txt`
2. Copie os arquivos daqui para a pasta de trabalho, junto com `Fredoka-Bold.ttf` (está em `meu-obby/fontes/short`).
3. Uma imagem: `node foto.cjs 1920 1080 foto '[[6,[-30,30,75,5,10,-20],60]]'`. O vídeo: `node short.cjs 0 450`.
4. Junte os quadros da pasta `q` com o som no FFmpeg.

É uma prévia em 3D: luz, água e céu imitam o Roblox, mas não são capturas dele.
