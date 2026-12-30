# Obby dos 4 Mundos: publicar e divulgar

**Resumo:** abra `MEU-OBBY.rbxlx` no Roblox Studio, aperte **Play**, jogue. Se gostou, *File > Publish to Roblox*. O resto deste guia é para consultar quando precisar.

## 1. Abrir no Roblox Studio (computador)
1. Baixe `MEU-OBBY.rbxlx` e abra com dois cliques. Já vem com os dois scripts, a luz e o visual. O mapa só aparece ao apertar **Play**.
2. **Play**. Teste: pular, cair, tocar no vermelho, pegar a estrela, passar de fase.
   - Para testar só o gelo: no **Play**, abra Explorer > Workspace > Obby, veja a posição do `Checkpoint21` e mova seu personagem para lá. O progresso não conta assim, mas dá para sentir o chão.
   - Escorregou demais ou de menos? No script `Obby`, mude o `0.02` da linha `local LISO`. Número maior escorrega menos.
3. Teste no celular: aba **Test** > **Device**. Se ficar lento, em Lighting troque `LightingStyle` para `Soft`.
4. *File > Publish*: preencha nome, descrição e imagens e clique em **Save**. Assim o jogo fica salvo, mas só você entra. Se o jogo já existe, use *Publish As* e escolha o jogo, para não criar outro.
5. *File > Publish* de novo > **Continue** > responda **No** à pergunta sobre conteúdo restrito > **Publish**. Agora ele abre para maiores de 16. A conta precisa ter 2 dias ou mais e a idade verificada.
6. Entre pelo app do Roblox, passe algumas fases, saia e volte: a fase deve continuar salva. Não ligue *Enable Studio Access to API Services* no jogo público; o Roblox recomenda isso só numa cópia de teste.

**Prefere colar?** `1-COLE-NO-ROBLOX.txt` vai em ServerScriptService > Script e já funciona sozinho. Para ter um céu por mundo, cole também `Visual.client.luau` em StarterPlayer > StarterPlayerScripts > **LocalScript**.

**Sons (opcional, pode ser depois):** o jogo já toca melodias com um som do próprio Roblox. Para ter as músicas e os efeitos próprios, envie os arquivos da pasta `sons/` em create.roblox.com > Creations > Development Items > Audio e mande os números para o Claude, que coloca no lugar certo.

## 2. Página do jogo
**Nome:** Obby dos 4 Mundos

**Descrição:**
> Passe por 21 fases: Escola, Doces, Vulcão, Espaço e uma fase final no gelo, onde o chão escorrega!
> Cada mundo é mais longo que o anterior.
> Encontre as 4 estrelas escondidas.
> Seu progresso fica salvo.
> Jogue no celular, tablet ou computador.

**Imagens:** `icone.png` (512x512) e `capa.png` (1920x1080). São desenhos em 3D feitos a partir do mapa, com luz parecida com a do jogo; troque por capturas do jogo no Studio assim que tiver.

**Classificação:** responda ao questionário com sinceridade. O jogo não tem violência, sangue, compras nem itens aleatórios.

**Público:** no começo, o jogo aparece só para maiores de 16 com idade verificada. Para 5 a 15 anos: conta verificada, verificação em 2 etapas, questionário completo, 2 meses de Roblox Plus/Premium ou taxa reembolsável de 1.000 Robux, e 100 jogadas de pessoas engajadas em 60 dias. Acompanhe em Creator Hub > Publish Settings > Manage Audience.

**Em inglês:** nome e descrição estão em `vitrine.json`. Envie `capa.png`, `miniatura-2.png` e `miniatura-3.png` como miniaturas: sem miniatura própria, o jogo não entra nas recomendações.

**Amigos:** `Convite.client.luau` já vem no `MEU-OBBY.rbxlx` e mostra o botão "Chamar amigos" depois de 25 segundos.

## 3. Primeiro Short
`short.mp4` está pronto: 17 segundos, vertical, com música e sons originais. É uma animação feita a partir do mapa, e não uma gravação de partida; o próprio vídeo avisa. Poste só depois de publicar o jogo, para ter o link.

**Títulos:**
1. O gelo SOME quando você pisa 😱 (meu obby no Roblox)
2. Tem 4 estrelas escondidas neste obby
3. Fiz meu primeiro jogo no Roblox

**Descrição:**
> Meu obby no Roblox tem 21 fases: Escola, Doces, Vulcão, Espaço e uma final no gelo. Em qual você caiu?
> Jogue: [cole aqui o link de compartilhamento do jogo]
> #Roblox #Obby #RobloxStudio

## 4. Próximos 6 vídeos (grave você jogando)
| # | Ideia | Gancho |
|---|---|---|
| 1 | Primeira tentativa do começo ao fim | "Fiz o jogo e não consigo passar dele" |
| 2 | Um amigo testando | "Ele nunca tinha visto meu jogo" |
| 3 | Onde estão as estrelas | "Você passou direto por esta estrela" |
| 4 | Como a lava funciona no Studio | "Isto é só uma peça vermelha" |
| 5 | Sem cair nenhuma vez | "Se eu cair, volto ao começo" |
| 6 | Fase criada por um comentário | "Você pediu, eu fiz" |

## 5. O que olhar depois de 7 dias
- Em que fase as pessoas param: facilite essa primeiro.
- Tempo médio de jogo e quantos voltam no dia seguinte.
- No vídeo: quantos continuam depois de 3 segundos.

Passes pagos só depois que as pessoas estiverem voltando. Primeira ideia: um rastro colorido, só visual.

## Short 2: "5 jeitos de cair" (`short-2.mp4`)
**Título:** 5 jeitos de CAIR no meu obby 😂

**Descrição:** Qual foi o seu? Conta nos comentários! Prévia em 3D do meu Obby dos 4 Mundos. #shorts #roblox #obby
