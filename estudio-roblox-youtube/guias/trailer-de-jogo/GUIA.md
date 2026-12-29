---
name: trailer-de-jogo
description: Planeja, grava e monta trailers e clipes de divulgação de um jogo para Steam, itch.io, YouTube e redes sociais. Use quando quiserem mostrar ou divulgar um jogo em vídeo.
---
# Trailer de jogo

Mostre jogabilidade real desde os primeiros segundos; logotipo fica para o fim. Não mostre recursos que o jogo não tem.

| Tempo (45 s) | Conteúdo |
|---|---|
| 0 a 4 s | A ação mais marcante |
| 4 a 15 s | O que o jogador faz, em 2 ou 3 clipes |
| 15 a 35 s | Variedade: inimigos, fases, poderes, em ritmo crescente |
| 35 a 41 s | O momento mais impressionante, cortado antes do desfecho |
| 41 a 45 s | Nome, plataforma e chamada |

## Gravar
- Jogo de navegador: Playwright com `recordVideo: {dir, size}` no contexto e ações de teclado roteirizadas. Feche o contexto para salvar o WebM. Ele não grava som; acrescente depois.
- Godot: `godot --write-movie saida.avi` grava em taxa fixa.
- Unity: pacote Recorder. Outros: OBS no computador do usuário.
- Grave sem menus de depuração nem cursor, na resolução final, com 2 s de sobra em cada lado.

## Montar
Corte e junte com editar-video-ffmpeg, com cortes na batida da música. Textos curtos: verbo e benefício. Faça também uma versão vertical de 15 s, reenquadrada cena a cena.
Confira as exigências atuais da loja antes de exportar.
