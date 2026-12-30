---
name: estilos-de-edit
description: Catálogo de estilos de edição que o usuário registrou, com receita e programa para repetir cada um. Use quando ele pedir "aquela edit", "estilo letra neon", "vermelho e preto e branco na batida", "de bloco a cinema", "antes e depois com linha de luz", "vitrine de poderes", "palavra gigante", "estilo mangá", "golpe de anime", J-cut, respiro e ritmo, ou mandar um vídeo para desmontar ou registrar como estilo novo.
---
# Estilos de edit

| Estilo | Como ele pode pedir | Serve para | Receita |
|---|---|---|---|
| Letra neon | "aquela edit da letra", vermelho e preto e branco na batida | clipe musical, montagem de gameplay | `estilos/letra-neon.md` |
| De bloco a cinema | "aquele da onda", linha de luz trocando a cena | evolução de mapa, boneco ou efeito | `estilos/de-bloco-a-cinema.md` |
| Vitrine de poderes | "aquele do gelo", mostrar magias | poderes, passes, itens, armas | `estilos/vitrine-de-poderes.md` |
| Palavra gigante | "aquele dos 12 funcionários" | vídeo falado, dica, bastidores | `estilos/palavra-gigante.md` |
| Mangá vermelho | "aquele do mangá", vermelho, preto e creme | aula, dica, história narrada | `estilos/manga-vermelho.md` |
| Golpe de anime | "aquele do céu rachando", espelhos, luta de espada | poder especial, chefe, trailer | `estilos/golpe-de-anime.md` |

## Usar um estilo
Letra neon e De bloco a cinema têm programa pronto. Os outros são montados com as skills citadas na receita.

1. Leia a receita. Pergunte só o que falta: clipes, música ou frase.
2. Faça o vídeo, **olhe os quadros** e corrija o que não der para ler no celular.
3. Rode `nota_do_short.py`, da skill `edicao-viral`, e mostre à pessoa. Publicar exige o sim dela.

## Registrar um estilo novo
1. Rode `python3 scripts/desmontar_video.py referencia.mp4 -o pasta` e olhe `folha.jpg` e `corte.jpg`. O programa mede cortes, cores, volume e batida; o resto só se vê olhando. A batida pode sair pela metade ou pelo dobro.
2. Anote formato, ritmo dos cortes, entrada e saída, texto (posição, tamanho, cor), cor da imagem, som e como começa e termina.
3. Escreva a receita em `estilos/`, acrescente a linha na tabela e teste com imagens próprias.

Alternativa mais completa, de terceiros: https://github.com/JuneYaooo/rea-video (Apache-2.0), que analisa plano por plano. Não foi instalada nem testada neste kit e baixa modelos na primeira vez; só instale se a pessoa pedir.

## Para poder ganhar dinheiro
Copie o jeito de editar, nunca as imagens, a música ou os textos de outra pessoa. Use gameplay e cenas próprias, e músicas próprias ou licenciadas (`sons-do-estudio`). No máximo 3 clarões fortes por segundo. Cena feita em 3D fora do Roblox leva "Prévia em 3D" e nunca é apresentada como jogo gravado.
