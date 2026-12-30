# Vale dos Lampiões
O vento apagou o vale e a coruja dormiu. Acenda os 46 lampiões para ela acordar. Dá para jogar sozinho ou com amigos.

**Abrir:** `VALE-DOS-LAMPIOES.rbxlx` no Roblox Studio, depois Play.

- **Objetivo:** chegar perto acende. A vila, a ponte e as cores voltam no caminho. No fim, a coruja abre os olhos e começa a festa.
- **Segredo:** 5 vaga-lumes dourados escondidos.
- **Salva:** lampiões, despertares, melhor tempo e vaga-lumes. Precisa publicar o jogo e ligar Game Settings > Security > Enable Studio Access to API Services para testar no Studio.
- **Sons próprios:** envie os arquivos de `sons/` ao Roblox e coloque os números em ReplicatedStorage > Config. Sem isso, o jogo usa um som que já vem no Roblox e fica sem música.

`previa*.jpg`, `antes-e-depois.jpg`, `short.mp4` e `short-2.mp4` são prévias em 3D, não gravações do Roblox. `short-2.mp4` é o atual, com textos em `PUBLICACAO.md`; `short.mp4` mostra a versão antiga.
**Ainda não foi testado dentro do Roblox Studio nem em celular.** Os testes daqui rodam em um Roblox simulado.

## Vídeos
`short-2.mp4` (a coruja dormiu) e `short-3-guardiao.mp4` (a luta do guardião). Textos em `PUBLICACAO.md`.

## Para publicar
`vitrine.json` tem nome e descrição em português e inglês; `icone.png` e `miniatura-1.png`/`miniatura-2.png` são prévias em 3D: troque por capturas do Studio assim que tiver. `Convite.client.luau` mostra "Chamar amigos" depois de 25 segundos. Passo a passo em `PUBLICAR.md`.

## Para mexer
- `Vale.luau` monta o mapa; em `Jogo.server.luau`, `PASSO` de 0 a 5 mostra só as etapas.
- Testes: `python3 testes/partida.py luau`, `python3 testes/exportar.py luau 6 m6.txt` e `python3 testes/conferir.py m6.txt`. Telas: `python3 testes/tela.py luau 1280 720 pasta`.
- Montar de novo: `rojo build default.project.json -o VALE-DOS-LAMPIOES.rbxlx`. Sons: `python3 fontes/sons.py`.
