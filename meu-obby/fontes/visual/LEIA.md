# Como refazer a capa e o ícone
Precisa de Node.js com `three` (link `three` nesta pasta) e `playwright`. `depois.txt` é o mapa exportado pelo teste simulado.
1. `node g.cjs 640 1080 c d0,d1,d2,d3,d4` (imagens da capa), `node g.cjs 1024 1024 i d1` (ícone) e `node g.cjs 960 540 x d0,d1,d2,d3,d4` (prévias)
2. `node c.cjs` cria `capa.png`, `icone.png` e `hud.png`

A luz e o céu daqui imitam o jogo; não são capturas do Roblox.

Miniaturas extras: `node t.cjs 1920 1080` (`t_d.png` virou `miniatura-2.png` e `t_a.png`, `miniatura-3.png`). O script também pede `antes.txt`; use uma cópia de `depois.txt`.
