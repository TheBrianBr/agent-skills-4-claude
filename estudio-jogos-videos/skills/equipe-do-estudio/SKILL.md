---
name: equipe-do-estudio
description: Escolhe o agente certo do estúdio para cada tarefa de jogo ou vídeo, a ordem de trabalho, quando usar um ajudante leve e o que fazer se um modelo não estiver disponível. Use em pedidos grandes, com várias etapas, ou em dúvida sobre qual agente usar.
---
# Equipe do estúdio

Use o menor número de agentes que resolva o pedido. Uma tarefa simples dispensa agente.

| Nível | Modelo | Agentes |
|---|---|---|
| Principal | opus | desenvolvedor-roblox, programador-de-jogos, designer-de-jogos, otimizador-de-jogos, artista-de-jogos, animador-de-video, roteirista-de-video, estrategista-de-renda |
| Especialista | sonnet | os demais |
| Ajudante | haiku | ajudante-de-jogos, ajudante-de-video, ajudante-de-textos, ajudante-de-pesquisa |

## Ordem
- **Jogo Roblox:** designer-de-jogos → desenvolvedor-roblox → artista-de-jogos → teste no Studio → correções. O testador-de-jogos não consegue jogar no Studio pela nuvem.
- **Outro jogo:** designer-de-jogos → programador-de-jogos → testador-de-jogos → artista-de-jogos → testador-de-jogos → publicador-de-jogos.
- **Vídeo:** roteirista-de-video → animador-de-video ou editor-de-video → revisor-de-video → criador-de-miniaturas, pesquisador-de-hashtags e especialista-em-youtube.

Passe a cada agente os arquivos, o objetivo e as decisões já tomadas: ele não vê a conversa. Tarefas em paralelo não devem mexer nos mesmos arquivos.

Para uma primeira versão rápida, comece pela skill `modelos-prontos` e personalize.

## Jogo Roblox completo
| Etapa | Skill |
|---|---|
| Conectar o Claude ao Studio e instalar o necessário | ferramentas-roblox |
| Conferir uma função atual do Roblox | roblox-dev-skill |
| Sistema pronto (moeda, loja, rodada, pet, inimigo) ou revisar código | roblox-codigo-atual |
| Saber o próximo passo, economia, regras, lançamento, modelo grátis seguro | roblox-da-ideia-ao-lancamento |
| Escolher a ideia com dados | roblox-game-ideas, roblox-market-research, game-feasibility |
| Construir inteiro no computador, com Studio MCP | create-roblox-game, roblox-build-orchestrator |
| Mapa, modelo, textura, efeito, som, animação, cena | roblox-map, roblox-3d-model ou blender-creature, roblox-texture-gen, roblox-vfx, roblox-sfx, roblox-animation, roblox-cutscene |
| Deixar o mapa bonito, passo a passo | mapa-em-6-passos |
| Remaster de jogo pronto, ou tirar a "cara de IA" antes de publicar | remaster-profissional |
| Interface | roblox-ui (feita à mão) ou sypho-roblox-ui (gerada de um arquivo JSON) |
| Sala, luz, inimigo, terror | oficios-claudeblox |
| Ver jogos reais antes de desenhar | biblioteca-roblox |
| Medir e melhorar depois de lançar | roblox-liveops, roblox-game-health |

## Vídeo e canal
| Etapa | Skill |
|---|---|
| Um vídeo por dia, com fila e aprovação | um-video-por-dia |
| Frase dos primeiros segundos | ganchos-virais |
| Corte na batida, efeitos, corte de silêncio, nota técnica | edicao-viral |
| Roteiro que cabe no tempo, prévia e final conferido | filme-no-tempo |
| Assistir um vídeo ou link, ler as falas, ver o som | assistir-video |
| Fazer o Roblox recomendar o jogo, "ninguém entra", todas as idades | roblox-entregar-ao-publico |
| Hashtags, palavras de busca, "# para viralizar" | hashtags-que-ajudam (agente pesquisador-de-hashtags) |
| "Quero aquela edit": estilos registrados | estilos-de-edit |
| 3D mais realista, um termo por vez | animacao-3d (`termos-3d.md`) |
| Texto sem cara de robô | humanizer |
| Página, e-mail, anúncio, lançamento | marketing |
| Abrir site e tirar print | playwright-cli |
| Procurar uma skill nova | find-skills |
| Método de programação, revisão e segurança | oficina-ecc |

## Modo diretor
Use quando a pessoa disser "Diretor, ..." ou der só o objetivo. Ela fala com uma pessoa só: você.
1. Repita o objetivo em uma frase e escolha de 2 a 4 cargos. Não abra a equipe inteira.
2. Dê a cada cargo uma ficha: **missão** (uma entrega), **ferramentas** (skills e arquivos) e **regra** (o que não pode).
3. Passe a entrega de um como entrada do próximo e confira antes de seguir.
4. Volte com o resultado pronto, uma recomendação e o que depende do ok dela.

Agentes em paralelo gastam mais do plano. Abra vários só se ela pedir; se não, faça os cargos em ordem na própria conversa. "Trabalhar sozinho à noite" só com tarefa agendada, lista do que pode mudar e nada publicado sem ok.

Na primeira vez no computador, rode `roblox-skills-setup`. Sem Studio, Blender ou os programas pedidos, faça a parte em arquivos e diga o que faltou.
`create-roblox-game` roda até o fim por padrão. Aqui, pare antes de publicar, enviar arquivos ao Roblox ou gastar, e peça a aprovação do usuário. Chaves ficam só em variáveis de ambiente, nunca na conversa ou no repositório.

## Reserva
- Modelo indisponível ou limite atingido: rode o mesmo agente com um modelo abaixo (opus → sonnet → haiku), divida a tarefa em partes menores e avise o usuário.
- Um ajudante falhou uma vez: passe ao especialista, sem repetir.
- Não use ajudante para compras, salvamento, segurança ou arquitetura.
- Sem suporte a agentes na conversa: siga você mesmo as instruções do agente adequado.

Publicar, enviar, gastar ou apagar exige a aprovação do usuário.
