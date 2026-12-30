---
name: filme-no-tempo
description: Transforma uma ideia em vídeo com o tempo calculado, conferindo se o texto cabe na duração, montando uma prévia animada por código e finalizando com volume e legenda conferidos. Use para "meu roteiro cabe em 30 segundos?", "o que eu corto?", teaser, vídeo de texto animado, contagem de números, gráfico animado ou lançamento de jogo.
---
# Filme no tempo
Primeiro o tempo, depois a prévia, só então o acabamento. Os guias estão em inglês, em `guias/NOME/GUIA.md`; responda no idioma da pessoa. Neles, troque `${CLAUDE_PLUGIN_ROOT}/skills` pelo caminho de `guias/` desta pasta.

| Etapa | Guia | Pronto quando |
|---|---|---|
| Pedido | `video-director` | o programa diz READY |
| Tempo de cada frase | `video-beat-board` | diz FITS; se não couber, corte o número de palavras indicado |
| Prévia animada | `video-animatic` | a pessoa viu e aprovou |
| Final | `video-conform` | diz PASS |

```bash
G=<caminho desta pasta>/guias
python3 $G/video-director/scripts/brief_gate.py --brief pedido.json --out pedido.json
python3 $G/video-beat-board/scripts/beat_board.py --brief pedido.json --beats frases.json --out cena.json
python3 $G/video-animatic/scripts/motion_linter.py --scene cena.json
python3 $G/video-animatic/scripts/timeline_compiler.py --scene cena.json --out previa.html
python3 $G/video-animatic/scripts/frame_renderer.py --html previa.html --fps 12 --mp4 previa.mp4
```
Modelos em `example-brief.json` e `example-beats.json`. Precisa de Python 3, FFmpeg e Playwright.

## Regras do estúdio
- `mode: greybox` é rascunho: use `final` com imagens e clipes próprios antes de publicar. Só texto sobre fundo liso não é vídeo pronto.
- O tempo de fala foi calculado para inglês, 150 palavras por minuto. Em português, leia em voz alta e confira.
- O volume padrão é -18 LUFS. Para Shorts e TikTok, use `nota_do_short.py`, da skill `edicao-viral`, e ajuste para perto de -14.
- Vídeo de IA pago só com o preço mostrado e o sim da pessoa.
- Para gameplay e corte na batida, use `edicao-viral`; para um estilo registrado, `estilos-de-edit`.
