---
name: animacao-pixel
description: Cria animações em pixel art por código, com 9 cenas prontas e um projeto em branco, estúdio local para editar, música e efeitos sonoros próprios, em MP4 até 4K, GIF ou imagem. Use para animação, pixel art, vídeo de curiosidade, vídeo retrô, abertura de canal, história animada ou Short sem filmagem.
---
# Animação em pixel art

Requer Node.js 22 ou mais novo e FFmpeg. Não precisa instalar pacotes, usar API ou imagens prontas. Desenho, música e sons são gerados pelo código desta pasta. Guia para a pessoa: `COMECE-AQUI.html`. Pedidos prontos para copiar: `PROMPTS.md`.

## Fluxo
Rode os comandos pelo caminho completo de `animar.mjs`, a partir da pasta do usuário, para os arquivos ficarem lá.
```bash
node animar.mjs estudio                       # página local para editar, tocar e exportar
node animar.mjs lista
node animar.mjs novo barco projeto.json
node animar.mjs previa projeto.json folha.png
node animar.mjs video  projeto.json saida.mp4 # acrescente 4k no fim para vídeo 4K
node animar.mjs gif    projeto.json saida.gif
node animar.mjs imagem projeto.json capa.png 3
```
1. Escolha a cena pelo objetivo e crie o projeto. Edite `ajustes`: textos, cores (`#rrggbb`), falas, itens.
2. Gere a prévia, **olhe a imagem** e corrija textos cortados ou sobrepostos antes do vídeo.
3. Gere o vídeo. Um arquivo que já existe não é substituído; use outro nome.
4. Para comparar versões ("velas vermelhas, barco mais lento"), copie o projeto, mude só o pedido e exporte com outro nome.

| Cena | Serve para |
|---|---|
| `barco` | clima calmo, música, citação |
| `cidade` | abertura, anúncio |
| `corrida` | divulgar jogo |
| `dialogo` | história com personagens |
| `espaco` | revelar nome ou canal |
| `explicacao`, `fogos` | curiosidade e ciência em 4 etapas |
| `misterio` | suspense |
| `ranking` | listas e comparações |
| `livre` | projeto em branco, com formas, textos e desenhos |

| Campo | Valores |
|---|---|
| `formato` | `vertical` 1080x1920, `horizontal` 1920x1080, `quadrado` 1080x1080 |
| `duracao` | 4 a 60 s por cena |
| `clima` (música) | `aventura`, `arcade`, `ciencia`, `misterio`, `noite`, `tarde` ou `nenhum` |
| `semente` | outro número muda a melodia; em `ajustes`, muda o cenário |

Para juntar cenas, use `"cenas": [{ "cena": "...", "duracao": 7, "ajustes": {...} }, ...]`. Veja `exemplos/obby-4-mundos.json`.

## Fazer algo novo
**Sem programar:** use `livre`. Cada objeto tem `tipo` (`retangulo`, `circulo`, `texto`, `desenho`), posição `x` e `y` de 0 a 1, `de` e `ate` em segundos, `para` (destino), `tempo` e `movimento` (`linear`, `suave`, `saida`, `quique`). Em `desenho`, cada letra é um pixel e a `paleta` diz a cor; use `quadros` para animar.

**Cena própria:** crie `cenas/NOME.mjs` com `resumo`, `duracao`, `clima`, `padrao`, `sons(c, d)` e `desenhar(T, t, c, d)`; ela aparece sozinha na lista e no estúdio. Reaproveite `motor.mjs` (formas, texto com acentos, céu, personagem, `etapa`, `etiqueta`, movimentos e 22 sons).
- A tela vertical tem 270x480 pixels e é ampliada 4 vezes. Posicione por `T.w` e `T.h`, para servir aos três formatos.
- O desenho depende só de `t`; use `sorte(semente)`, nunca `Math.random()`. O código também roda no navegador: não use recursos do Node.
- Um som para cada ação visível, no mesmo instante. Evite piscar a tela mais de 3 vezes por segundo.

**Vídeo de curiosidade que prende:** uma pergunta no título, objeto comum primeiro, depois o corte mostrando o que há dentro, uma mudança por etapa e o resultado no fim. Confira os fatos em fonte confiável antes de publicar.

Para se destacar, mude história, cores e personagens, e crie ao menos uma cena própria. Não copie personagens, filmes ou projetos pagos de outros criadores.
Os números do ranking de exemplo são inventados: troque por dados reais e ajuste `nota`.
