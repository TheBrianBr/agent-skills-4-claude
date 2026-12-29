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
- **Vídeo:** roteirista-de-video → animador-de-video ou editor-de-video → revisor-de-video → criador-de-miniaturas e especialista-em-youtube.

Passe a cada agente os arquivos, o objetivo e as decisões já tomadas: ele não vê a conversa. Tarefas em paralelo não devem mexer nos mesmos arquivos.

Para uma primeira versão rápida, comece pela skill `modelos-prontos` e personalize.

## Reserva
- Modelo indisponível ou limite atingido: rode o mesmo agente com um modelo abaixo (opus → sonnet → haiku), divida a tarefa em partes menores e avise o usuário.
- Um ajudante falhou uma vez: passe ao especialista, sem repetir.
- Não use ajudante para compras, salvamento, segurança ou arquitetura.
- Sem suporte a agentes na conversa: siga você mesmo as instruções do agente adequado.

Publicar, enviar, gastar ou apagar exige a aprovação do usuário.
