---
name: mapa-em-6-passos
description: Transforma um mapa simples de blocos em um cenário bonito, em 6 passos com um pedido pronto para cada um (formas, materiais, natureza, água, céu e luzes), no Roblox ou no Blender, com um mapa original completo de exemplo. Use quando o mapa está feio, vazio ou com cara de bloco, para criar cenário, lobby ou vale, ou para fazer um vídeo de antes e depois do mapa.
---
# Mapa em 6 passos

Faça um passo por vez, sempre no mesmo mapa e com a mesma câmera. Depois de cada passo, gere uma imagem, olhe e corrija antes do próximo. Assim o erro aparece cedo e as imagens já servem para o vídeo.

## Antes: blocos (passo 0)
Monte só com blocos: chão, paredões, um marco grande (estátua, torre, árvore gigante), o caminho do jogador e algo que se repete e leva o olhar. Confira os pulos e o tamanho perto de um personagem. Se não funciona em blocos, não enfeite.

## Os 6 pedidos
Troque o que está entre [colchetes].

1. **Formas:** "Troque os blocos de [mapa] por formas de verdade, sem mudar posição nem tamanho. Paredões com saliências e topo irregular, [marco] com partes reconhecíveis de longe, objetos pequenos com estrutura (moldura, base, tampa). Deixe tudo cinza para eu julgar só a forma."
2. **Materiais:** "Dê material a cada parte: pedra com rachaduras e tons diferentes, madeira com veio, papel fosco. No máximo 3 famílias de cor. Nada pode parecer plástico, e o marco precisa se destacar do fundo."
3. **Natureza:** "Cubra o topo e a margem com capim, arbustos e árvores em grupos, com tamanhos variados. Musgo só onde a água pararia. Deixe o caminho e a vista do marco livres."
4. **Água:** "Troque o azul liso por água com ondas pequenas e reflexo. Espuma e névoa onde a água cai, plantas boiando na borda."
5. **Céu:** "Mude para [pôr do sol: laranja no horizonte virando roxo]. Sol baixo e de lado, sombras longas, neblina da cor do céu. O personagem e o caminho têm que continuar visíveis."
6. **Luzes:** "Acenda [lampiões, cordão de lâmpadas, olhos do marco] em uma só cor quente contra o céu frio. Ponha partículas poucas e lentas. Nada pode estourar em branco."

## No Roblox
- **Formas:** `Terrain` para rocha e margem, `Part` e `SpecialMesh` esférica para o marco. Para malhas esculpidas, use `roblox-3d-model`.
- **Natureza:** `natureza-e-raios`. O material Grass do terreno já cria capim quando `Decoration` está ligado.
- **Céu:** `ClockTime`, `Atmosphere`, `Clouds`, `ColorCorrection`, `Bloom`.
- **Luzes:** `Neon` mais `PointLight` sem sombra e com alcance curto.
- **Limite do estúdio para celular:** cerca de 3 mil peças visíveis e 50 luzes pequenas. Meça no aparelho e corte primeiro luzes e plantas distantes.

## No Blender
Serve para imagem e vídeo. Use os mesmos pedidos, com escultura, texturas procedurais, capim por instâncias e render em Cycles ou EEVEE. Uma cena assim pode ter milhões de triângulos: não vai inteira para o Roblox. Refaça no jogo com terreno e peças.

## Exemplo pronto: `exemplo/`
"Vale dos Lampiões", mapa original com coruja gigante, cachoeiras, ponte e lago. `Vale.montar(0)` a `Vale.montar(6)` mostram cada passo. Precisa do `KitVisual.luau` de `natureza-e-raios`. `previa/` gera as imagens e o vídeo fora do Roblox (leia o `LEIA.md` de lá).

Ao criar um mapa novo, mude o tema e o marco. Não entregue o Vale com outro nome.

## Vídeo de antes e depois
Comece com os dois lados na tela (0 a 1,7 s), mostre os blocos, passe um passo a cada 1,2 s e segure o final por 3 a 4 s. Escreva "Prévia em 3D" se não for gravação do jogo. Efeitos e música: `sons-do-estudio`.

A ideia de mostrar o mapa em 6 etapas veio de um reel de @ibr4him_rblxdev. Os textos, o código e o mapa daqui são próprios; os prompts dele não foram usados.
