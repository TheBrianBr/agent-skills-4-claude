---
name: remaster-profissional
description: Refaz um jogo que já existe, ou dá acabamento a um novo, para parecer feito por um estúdio e não por IA, com diagnóstico em imagem, ordem de trabalho, testes e antes e depois. Use para "remaster", "melhora meu jogo", "deixa profissional", "parece feito pelo Claude", "está com cara de amador" ou antes de publicar um jogo.
---
# Remaster profissional
Vale para jogo pronto e para jogo novo. O que faz um jogo parecer de estúdio são decisões repetidas em tudo: um tema, um marco, uma cor que manda, um motivo para jogar e nada quebrado.

## 1. Receber o jogo
- Aceite `.rbxl`, `.rbxlx`, scripts, link ou prints. Trabalhe em uma **cópia**; guarde o original intocado.
- Anote o que os jogadores já têm: nome do DataStore, chaves, passes, produtos, moedas. **Isso não muda**, ou eles perdem o progresso.
- Liste o que funciona e a pessoa gosta. Remaster melhora o jogo, não troca por outro.
- `.rbxl` é binário: peça para salvar como `.rbxlx`, ou abra com Studio MCP ou Lune.

## 2. Diagnóstico
Veja o jogo em imagem, na altura do jogador, antes de mexer. Dê de 3 a 5 problemas, do pior para o menor. O que denuncia:

| Sinal | Conserto |
|---|---|
| Mapa bonito sem nada para fazer | um objetivo em uma frase, que o jogador entende em 10 segundos |
| Formas soltas: poste gigante, árvore de caixas, montanha em pirâmide | cada coisa com motivo: a ponte se apoia na rocha, a escada leva a algum lugar |
| Tudo com o mesmo brilho | uma luz quente contra ambiente frio; o resto fica quieto |
| Lugar vazio | sinais de vida: casa acesa, barril, lampião na trilha |
| Tela com emoji, arco-íris, brilho em volta de tudo | 1 fonte de título, 1 de texto, 3 cores, ícone desenhado |
| Começa jogando o jogador no nada | abertura curta com câmera, título e um botão |
| Ação sem resposta | luz, som e movimento juntos, em até 0,1 s |
| Fim sem recompensa | cena final, tempo, recorde e motivo para mais uma |
| Texto genérico ("Welcome to the game!") | frase do mundo do jogo, curta |
| Nome, marco ou personagem que serve em qualquer jogo | uma coisa que só este tem |

## 3. Decidir em uma página
**Tema** (uma frase), **marco** (visto do início), **contraste** (o que muda na tela quando o jogador acerta), **objetivo**, **3 cores**, **som principal**. Mostre só se a decisão mudar o jogo; senão, siga.

## 4. Ordem de trabalho
1. **Consertar** erros, travas e salvamento.
2. **Objetivo e recompensa.** Jogo feio com objetivo segura mais que bonito sem.
3. **Mapa:** silhueta, marco, caminho, sinais de vida (`mapa-em-6-passos`, `natureza-e-raios`).
4. **Luz e cor**, com um estado antes e outro depois do progresso.
5. **Interface:** abertura, painel, avisos, final (`roblox-ui`).
6. **Resposta e som** (`game-feel`, `sons-do-estudio`).
7. **Detalhe escondido** para quem explora.
8. **Peso no celular** (`performance-optimization`).

## 5. Só entregue se
- [ ] Uma partida inteira roda em teste, incluindo salvar, sair no meio e servidor de dados fora do ar.
- [ ] O servidor decide recompensas; nada do que o cliente envia vale dinheiro ou ponto.
- [ ] Dados antigos dos jogadores continuam abrindo.
- [ ] Todo lugar importante é alcançável; nada preso dentro de pedra.
- [ ] Tela conferida em computador, celular deitado e em pé. Texto não tapa o marco.
- [ ] Menos de ~3 mil peças à vista e ~50 luzes pequenas, ou medido no aparelho.
- [ ] Movimento reduzido respeitado; sem pisca-pisca.
- [ ] Imagens abertas e olhadas uma a uma, com a mesma câmera no antes e no depois.
- [ ] Dito com clareza o que não foi testado no Studio. Imagem de fora do Roblox leva "Prévia em 3D".

## Exemplo: Vale dos Lampiões (`exemplo/`)
Era um mapa sem jogo. Virou "acorde a coruja": o vale começa apagado e frio, cada lampião aceso dá uma nota e devolve cor, a vila e a ponte acendem no caminho, e no fim a coruja abre os olhos.

- `Regras.luau`: contas separadas, fáceis de testar. `Jogo.server.luau`: rodada e salvamento que soma ganhos. `Cliente.client.luau`: abertura, painel, clima, câmera e festa.
- `simulado.luau` e `partida.py`: jogam uma partida fora do Roblox. `conferir.py`: procura peça presa e caminho quebrado. `tela.py`: desenha a interface real em HTML para olhar em cada tamanho.

Os testes esperam estar em `testes/`, ao lado dos scripts do jogo; ajuste nomes e caminhos. Reaproveite o método e a estrutura, nunca o tema: dois jogos da mesma pessoa não podem parecer o mesmo com outra cor.
