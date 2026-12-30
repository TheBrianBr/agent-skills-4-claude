---
name: edicao-viral
description: Edita vídeos curtos com ritmo profissional, cortando na batida da música, tirando silêncios de vídeo falado, com legenda de poucas palavras, efeitos que reagem ao som e conferência final. Use para Shorts, montagem de gameplay, edit com música, cortar no beat, tirar pausas ou deixar um vídeo mais dinâmico.
---
# Edição viral

Adaptada de viral-video-edit-skills (BusyBee3333, MIT). Os programas ficam em `scripts/` e o método original, em inglês, em `guias/`.
Nenhuma edição garante viralizar. O que ela faz é tirar os motivos para a pessoa sair do vídeo.

## Escolha o caminho
| Pedido | Use |
|---|---|
| Vídeo falado ou gameplay narrada | `corte_fala.py` |
| Montagem de jogadas com música | `build_onset_cut.py` |
| Clipe com efeito na imagem inteira | `procedural/footage_fx.py` |
| Fundo ou portal animado que reage ao som | `procedural/render_*.py` |
| Efeito só no personagem | `procedural/subject_fx.py` (precisa de máscara) |
| Mapa bonito, cena emocionante | um plano só, sem cortes, com a luz mudando junto com a música |

Para o texto do começo, use antes a skill `ganchos-virais`.

## Preparar
FFmpeg para tudo. `corte_fala.py` não precisa de mais nada.
O resto pede `pip install -r scripts/requisitos.txt` (use um ambiente `venv`). No Linux sem tela, os efeitos também pedem `apt-get install libegl1 libegl-mesa0 libgl1-mesa-dri`.

## Vídeo falado
```
python3 scripts/corte_fala.py bruto.mp4 --so-plano
python3 scripts/corte_fala.py bruto.mp4 -o pronto.mp4 --srt fala.srt --musica tema.ogg --vertical --zoom
```
Corta as pausas, refaz os tempos da legenda, abaixa a música enquanto há voz e deixa o volume em −15 LUFS. A legenda (.srt) vem da skill `legendas-video`. `--vertical` corta o centro: confira se a ação não saiu da tela. Se comer palavras, aumente `--folga`; se cortar demais, aumente `--pausa`.

## Montagem na batida
1. `choose_viral_window.py --audio musica.wav --durations 15,22 --out janela/` sugere o melhor trecho da música. O programa `analyze_song_for_editing.py` faz o mapa completo de batidas.
2. Junte de 8 a 20 clipes curtos **sem texto na imagem**. `scan_shot_quality.py --root clipes/` rejeita os escuros, borrados ou com bordas.
3. Escreva `job.json` e rode `build_onset_cut.py --config job.json`:
```json
{"slug": "obby", "audio": "musica.wav", "window": [4, 16], "corte_minimo": 0.4,
 "hook_lines": ["Só 1 em 10 passa daqui", "Olha a fase 7"], "title": "Meu Obby", "artist": "Canal",
 "footage_files": ["c1.mp4", "c2.mp4", "c3.mp4", "c4.mp4"], "out_dir": "saida"}
```
Para antes e depois, ponha `"em_ordem": true` e os clipes na ordem da história.
A primeira linha aparece no quadro 0 e a segunda cai em uma batida. Números no texto têm de ser verdadeiros.
Para gameplay, use `corte_minimo` entre 0.35 e 0.6: abaixo disso ninguém entende a jogada.

## Regras
1. O efeito faz parte da cena: no personagem, no cenário ou nos próprios pixels. Nada de adesivo solto nem de trocar para um vídeo de efeito no meio.
2. Um estilo de efeito por vídeo, mais forte conforme a música cresce, com o maior guardado para a virada.
3. Corte onde a música bate. Se ela acalma, segure a imagem.
4. Gere o efeito com o mesmo `--start` e a mesma duração da edição, para bater junto.
5. Cor rica: preto de verdade, contraste e uma paleta só.
6. O fim emenda no começo.
7. Evite flashes fortes: no máximo 3 por segundo. O público de Roblox tem muita criança, e há risco para quem tem epilepsia fotossensível.

## Para poder monetizar
- Música: use as de `sons-do-estudio/musicas`, a Biblioteca de Áudio do YouTube ou uma com licença. Música famosa, mesmo por poucos segundos, pode desviar a receita ou bloquear o vídeo.
- Imagens: a sua gameplay. Clipes dos outros recortados com música contam como conteúdo reutilizado.
- Varie as edições. O mesmo molde repetido em série pode tirar a monetização do canal.

## Conferir antes de entregar
`python3 scripts/nota_do_short.py video.mp4` mede começo, trechos parados, clarões, volume e silêncios, e diz o que arrumar. É uma nota técnica: não prevê visualizações. Serviços que prometem "nota de viral" ou "mapa do cérebro", como o Virality Predictor da Higgsfield, são de outra empresa, podem ser pagos e recebem o seu vídeo; não use sem o usuário pedir.

`qa_video_edit.py video.mp4 --make-contact-sheet --out relatorio.md` mede formato, duração e som. Depois **olhe os quadros**: primeiro quadro com algo acontecendo, texto legível no celular, nada embaixo dos botões, sem tela preta. Diga que o som foi medido, não escutado.

## Guias (abra só o que precisar)
`metodo-completo.md`, `hooks-and-text.md`, `song-analysis.md`, `integrated-fx.md`, `procedural-renderers.md`, `cinematic-grade.md`, `footage-sourcing.md`, `design-docs.md`, `delivery-qa.md`, `generated-media.md` e `outras-ferramentas.md`.
Eles citam skills e caminhos do projeto original que podem não existir aqui.

## Limites
A máscara automática de pessoas (`matte/*.swift`) só roda em Mac e reconhece pessoas; boneco de Roblox pode falhar. Nos outros sistemas, grave o personagem em fundo verde ou use um efeito na imagem inteira.
