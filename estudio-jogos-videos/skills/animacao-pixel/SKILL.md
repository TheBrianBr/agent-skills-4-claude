---
name: animacao-pixel
description: Cria animações em pixel art por código, com 6 cenas prontas (cidade, corrida, diálogo, espaço, ranking e mistério), música e efeitos sonoros próprios, em MP4 vertical, horizontal ou quadrado. Use para animação, pixel art, vídeo retrô, abertura de canal, história animada ou Short sem filmagem.
---
# Animação em pixel art

Requer Node.js 22 ou mais novo e FFmpeg. Não precisa instalar pacotes, usar API ou imagens prontas. Todo o desenho e o som são gerados pelo código desta pasta.

## Fluxo
Os comandos rodam a partir da pasta desta skill; salve projetos e vídeos na pasta do usuário.
```bash
node animar.mjs lista
node animar.mjs novo corrida projeto.json
node animar.mjs previa projeto.json folha.png
node animar.mjs video projeto.json saida.mp4
```
1. Escolha a cena pelo objetivo e crie o projeto. Edite `ajustes`: textos, cores (`#rrggbb`), falas, itens.
2. Gere a prévia, **olhe a imagem** e corrija textos cortados ou sobrepostos antes do vídeo.
3. Gere o vídeo. Um arquivo que já existe não é substituído; use outro nome.

| Campo | Valores |
|---|---|
| `formato` | `vertical` 1080x1920, `horizontal` 1920x1080, `quadrado` 1080x1080 |
| `duracao` | 4 a 60 s por cena |
| `clima` (música) | `aventura`, `noite`, `misterio`, `arcade` ou `nenhum` |
| `semente` | outro número muda a melodia; em `ajustes`, muda o cenário |

Para juntar cenas, use `"cenas": [{ "cena": "...", "duracao": 7, "ajustes": {...} }, ...]`. Veja `exemplos/obby-4-mundos.json`.

## Fazer algo novo
Crie `cenas/NOME.mjs` com `resumo`, `duracao`, `clima`, `padrao`, `sons(c, d)` e `desenhar(T, t, c, d)`; ela aparece sozinha na lista. Reaproveite `motor.mjs` (formas, texto com acentos, céu, personagem, movimentos e sons).
- A tela tem 270x480 pixels e é ampliada 4 vezes. Posicione por `T.w` e `T.h`, para servir aos três formatos.
- O desenho depende só de `t`; use `sorte(semente)`, nunca `Math.random()`.
- Um som para cada ação visível, no mesmo instante. Evite piscar a tela mais de 3 vezes por segundo.

Para um vídeo se destacar, mude história, cores e personagens, e crie ao menos uma cena própria. Não copie personagens, projetos pagos ou o estilo de um criador específico.
Os números do ranking de exemplo são inventados: troque por dados reais e ajuste `nota`.
