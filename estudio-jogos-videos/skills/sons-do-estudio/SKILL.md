---
name: sons-do-estudio
description: Pacote próprio com 28 efeitos sonoros, 5 músicas em laço e 4 avisos para o Claude Code, sem direitos de terceiros, para jogos e vídeos que ganham dinheiro. Use para pôr som ou música em jogo, Roblox, Short ou vídeo, criar um som novo ou avisar com som quando o Claude terminar.
---
# Sons do estúdio

Tudo foi criado por código em `scripts/gerar.py`, sem gravações nem trechos de outras obras. O usuário pode usar em jogos e vídeos com monetização.

## O que tem
- `efeitos/` (ogg): pulo, pulo-duplo, aterrissar, passo, fase-concluida, mundo-novo, estrela, moeda, vitoria, queda, derrota, dano, gelo-quebrando, escorregar, lava, trovao, raio-eletrico, explosao, vento-rapido, portal, poder, botao, botao-voltar, compra, negado, contagem, valendo, surpresa.
- `musicas/` (ogg, 28 a 39 s, repetem sem falha): escola (alegre), doces (leve), vulcao (tensa), espaco (calma), gelo (calma e fria).
- `avisos/` (wav): comecou, terminou, preciso-de-voce, ajudante-terminou.

## Em vídeo
Use com `editar-video-ffmpeg`. Música perto de 15% a 25% do volume da voz; efeito no quadro exato da ação.

## No Roblox
O Roblox só toca áudio enviado para a conta do jogo. O usuário envia em create.roblox.com > Creations > Development Items > Audio e passa os números; use `rbxassetid://NÚMERO`. Confira o limite de envios mostrado na página. Enquanto não houver número, use um som `rbxasset://` que já vem no Roblox.

## Som novo
Acrescente uma linha em `efeitos()` ou `MUSICAS` no `gerar.py` e rode `python3 scripts/gerar.py efeitos` (precisa de numpy e FFmpeg). Confira duração e volume; você não consegue ouvir, então peça a opinião do usuário.

## Avisos do Claude Code
Só no computador do usuário, porque a nuvem não tem alto-falante. Rode lá `python3 scripts/avisos.py ligar` (no Windows, `python`). `testar` toca um som e `desligar` remove. Outros hooks são mantidos e o arquivo antigo fica em `settings.antes-dos-sons.json`. Não ligue junto com outro plugin de sons, como o game-sounds: tocariam dois.

## Nunca use
Sons de jogos, filmes ou desenhos conhecidos (Mario, Sonic, Warcraft, Star Wars, Disney) em jogo ou vídeo do usuário, mesmo que o repositório diga MIT: a licença vale para o código, não para o som. Pode render remoção do jogo ou perda de monetização.
