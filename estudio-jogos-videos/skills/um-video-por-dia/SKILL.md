---
name: um-video-por-dia
description: Monta e toca uma rotina de vídeos para YouTube Shorts e TikTok, com pesquisa do que está em alta, roteiros, produção da semana, aprovação do usuário, agendamento pelo Metricool e melhoria pelos resultados. Use para postar todo dia, criar calendário, agendar vídeos ou automatizar o canal.
---
# Um vídeo por dia

O usuário só aprova. O resto segue este ciclo semanal, com um arquivo `fila.md` guardando o estado.

## 1. Pesquisar (30 min no máximo)
Busque o que está em alta em Roblox agora com as skills `roblox-game-ideas` e `roblox-market-research` e com os números do próprio canal (passo 6). Anote a fonte e a data de cada ideia. Traga 10 ideias e fique com as que dá para mostrar com imagem **própria**: gameplay, mapa, bastidor ou animação.

## 2. Roteirizar
Para cada vídeo use `ganchos-virais` (3 segundos iniciais) e `roteiro-video`. Reveze os formatos. Uma semana possível:

| Dia | Formato |
|---|---|
| Seg | Antes e depois de um mapa |
| Ter | Um pulo ou fase difícil |
| Qua | Bastidor: como algo foi feito |
| Qui | Montagem na batida |
| Sex | Novidade do jogo |
| Sáb | Resposta a um comentário |
| Dom | História curta animada |

## 3. Produzir
Edição: `edicao-viral`. Animação: `animacao-pixel`, `animacao-3d` ou `video-remotion`. Som: `sons-do-estudio`. Confira com o agente `revisor-de-video` e olhe os quadros.
Sete vídeos bons não saem se a semana só tem material para três. Nesse caso, faça três.

## 4. Pedir aprovação
Mostre cada vídeo com título, descrição, dia e hora. **Só agende depois de um "sim" do usuário para aqueles vídeos.** Um sim de uma semana não vale para a outra. O silêncio não é sim.

## 5. Agendar no Metricool
1. `getBrandSettings`: ache a marca e confira se YouTube e TikTok aparecem em `networksData`. Se faltarem, mande o link de `getConnectionsUrl`.
2. `getBestTimeToPostByNetwork`: escolha o horário. Use o fuso do usuário e confirme se o da marca está certo.
3. `getScheduledPosts`: confira se o dia já tem post, para não repetir.
4. `createScheduledPost`: o vídeo precisa de um **endereço público** (o repositório público do GitHub serve; não coloque lá nada particular). Envie `draft: true` se o usuário quiser rever no aplicativo.
5. Guarde o `plannerUrl` em `fila.md`.

Campos do YouTube: `type: "short"`, `title`, `category: "GAMING"`, `madeForKids` e `isAiGeneratedContent`.
- `madeForKids`: quem decide é o dono do canal, uma vez, pela regra do YouTube. Pergunte; não escolha sozinho. Marcar errado traz problema com a lei, e marcar como infantil desliga comentários e anúncios personalizados.
- `isAiGeneratedContent`: verdadeiro para cena **realista** criada ou alterada por IA. Desenho e bloco em 3D normalmente não precisam, mas na dúvida declare.
- No TikTok, `isAigc` segue a mesma ideia. O título deve dizer a verdade: prévia em 3D não é "gameplay".

## 6. Aprender
Uma vez por semana leia os números com `getAnalyticsAvailableMetrics` e `getAnalyticsDataByMetrics`. Compare só vídeos com pelo menos 7 dias. Anote em `fila.md` os dois melhores, os dois piores e **uma** mudança para testar. Com menos de 10 vídeos, trate como pista, não como prova.

## fila.md
```
| Dia | Ideia e fonte | Situação | Arquivo | Link do agendamento | Resultado em 7 dias |
```
Situações: ideia, roteiro, pronto, aprovado, agendado, publicado.

## Rodar sozinho
Se o usuário pedir, crie uma tarefa agendada semanal que faça os passos 1 a 3 e **pare para pedir aprovação**. Ela não deve publicar sozinha.

## Dinheiro e segurança
- O YouTube não paga canal com vídeo repetitivo ou feito em série no mesmo molde. Postar todo dia ajuda só se cada vídeo tiver algo próprio.
- Sem música famosa, clipe dos outros, comentário falso, compra de visualização ou promessa de Robux.
- Nunca peça senha. A conta se liga pelo próprio Metricool.
