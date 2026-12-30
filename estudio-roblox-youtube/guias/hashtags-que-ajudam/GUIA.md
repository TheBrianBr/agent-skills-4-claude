---
name: hashtags-que-ajudam
description: Pesquisa e escolhe as hashtags e palavras de busca com mais chance de ajudar um vídeo no YouTube Shorts, TikTok e Reels, com dados do dia e com os resultados do próprio canal. Use para "quais hashtags eu uso", "# para viralizar", título e legenda de postagem ou descobrir o que as pessoas procuram.
---
# Hashtags que ajudam
Hashtag não faz um vídeo viralizar. Ela diz à rede e à pessoa **sobre o que** é o vídeo. Quem segura é o começo (`ganchos-virais`) e o tempo assistido. Diga isso em uma linha e entregue o melhor conjunto possível; nunca prometa visualizações nem invente volume.

## Passo a passo
1. Veja o vídeo (`assistir-video`) ou leia o roteiro. Escreva em uma frase o assunto e quem quer ver.
2. Rode a pesquisa com 4 a 6 frases que essa pessoa digitaria:
   `python3 scripts/hashtags.py buscas "jogos de roblox" "criando jogo no roblox"`
   Sem sugestão nenhuma = quase ninguém procura assim. Para público em inglês: `--pais us --lingua en`.
3. Use WebSearch para o que mudou nesta semana (evento, atualização, tendência). Anote a data e a fonte.
4. Compare com o histórico do canal (abaixo).
5. Monte o conjunto e confira se cada uma descreve o que aparece no vídeo.

## O conjunto
| Lugar | Quantas | Exemplo |
|---|---|---|
| Tema grande | 1 | #roblox |
| Tipo de vídeo ou jogo | 1 | #obby, #robloxstudio |
| Público ou formato | 0 ou 1 | #robloxbrasil, #shorts |

As palavras mais procuradas vão no **título e na primeira linha**, em frase normal. Isso serve à busca melhor que uma pilha de #.

## Limites de cada rede (conferidos em 30/12/2026)
- **YouTube:** use 3. Até 3 aparecem junto do título. Acima de 60, a Ajuda do YouTube diz que ignora todas. Hashtag sem relação com o vídeo pode levar à remoção.
- **TikTok:** no máximo 5 por post. Use de 2 a 4.
- **Instagram:** no máximo 5. Use de 3 a 5.

Os estudos discordam sobre o ganho: a Buffer viu mais alcance com 5 no TikTok (9,5 milhões de posts); a Quso viu mediana maior sem nenhuma. São empresas que vendem ferramentas e mostram coincidência, não causa. O teste no próprio canal vale mais.

## Histórico do canal
Com o Metricool conectado, peça os vídeos do TikTok com `TKPO05` (legenda), `TKPO07` (visualizações), `TKPO16` (vindas do Para você), `TKPO18` (vindas de hashtag) e `TKPO21` (vindas da busca). No YouTube, `YTVV17` (título) e `YTVV06` (visualizações); as hashtags do YouTube vêm da legenda programada. Salve como lista de `{"texto","views"}` e rode `python3 scripts/hashtags.py historico videos.json`.
- Menos de 5 vídeos por hashtag não diz nada.
- `TKPO18` perto de zero: pare de gastar tempo com hashtag e melhore o começo.
- `TKPO21` alto: a busca está funcionando; faça mais vídeos com aquelas palavras.

**Teste simples:** mantenha 2 fixas e troque só a terceira por 5 vídeos do mesmo tema.

## Não use
#fyp, #viral e #foryou no lugar do assunto: não dizem nada sobre o vídeo. Também não use nome de jogo, marca ou famoso que não aparece no vídeo, nem hashtag sensível para pegar carona.

## Entrega
```
YOUTUBE  título | primeira linha | 3 hashtags
TIKTOK   legenda | 2 a 4 hashtags
POR QUÊ  uma linha por hashtag, com a busca ou número que a sustenta
IDEIA    uma busca forte que ainda não virou vídeo
```
O TikTok não mostra os números de uma hashtag sem login: se a pessoa quiser, ela olha no app e manda. Não publique nem agende sem um sim.

Fontes: [Ajuda do YouTube](https://support.google.com/youtube/answer/6390658), [Buffer](https://buffer.com/resources/tiktok-hashtags-data/), [Quso](https://quso.ai/research/do-hashtags-help), [limite do TikTok](https://searchengineland.com/tiktok-limits-hashtags-460894).
