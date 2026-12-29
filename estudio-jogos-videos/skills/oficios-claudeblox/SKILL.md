---
name: oficios-claudeblox
description: Guias de 15 ofícios para construir um jogo Roblox bonito no Studio, como arquitetura, cenário, interiores, detalhes, objetos, luz, som, efeitos, inimigos com IA, narrativa, interface, revisão de código e testes. Use para montar ou melhorar um mapa, sala, clima, inimigo ou jogo de terror no Roblox.
---
# Ofícios do Claudeblox

Leia só o guia do ofício que a tarefa pede. São longos: procure antes o trecho com grep.

| Preciso de | Guia em `references/` |
|---|---|
| Planejar o jogo e a ordem de construção | `roblox-architect.md` |
| Escrever scripts pelo Studio MCP | `luau-scripter.md` |
| Revisar segurança, memória e desempenho | `luau-reviewer.md` |
| Salas, prédios e portas | `world-builder.md` |
| Planejar uma sala antes de montar | `interior-designer.md` |
| Rodapés, canos, molduras e desgaste | `detail-architect.md` |
| Objetos de decoração | `set-dresser.md` |
| Luz e pós-processamento | `lighting-director.md` |
| Composição e cores da cena | `art-director.md` |
| Partículas e clima | `vfx-designer.md` |
| Som ambiente e espacial | `sound-designer.md` |
| Inimigos e perseguição | `enemy-designer.md` |
| História contada pelo cenário | `story-teller.md` |
| Visual da interface | `ui-designer.md` |
| Testes de estrutura | `roblox-playtester.md` |

Ordem comum: arquitetura → scripts e salas → detalhes e objetos → som → efeitos → luz → composição → inimigos → história → revisão → interface → testes.

## Como usar aqui
- Os guias vêm de outro sistema. Troque caminhos `C:/claudeblox/...` pelos do projeto e ignore "Game Master", "computer-player" e ciclos sem fim: termine quando o pedido estiver pronto.
- Não instale no jogo `GameStateBridge` nem `AgentControl`: servem para um robô jogar, não para o jogador.
- Construir pelo Studio exige o Studio MCP ligado no computador do usuário. Sem ele, entregue scripts ou um arquivo `.rbxlx`.
- Muitos exemplos são de terror. Adapte cores, luz e som ao gênero do jogo.
- Em dúvida sobre uma API, valem as skills `roblox-*` do estúdio.
- Publicar exige a aprovação do usuário.

Fonte: https://github.com/Claudeblox/claudeblox (commit 8c40e49), licença MIT em `LICENSE`. Alterado aqui: ficaram de fora o modo sem parada, o controle do teclado, a publicação automática e os scripts de robô. `scripts/` traz dois LocalScripts prontos: Studio claro ao construir e câmera em primeira pessoa.
