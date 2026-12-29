---
name: natureza-e-raios
description: Kit próprio de natureza em estilo anime (árvores, cerejeira, pinheiro com neve, arbusto, flores, tronco, ilhas flutuantes) e efeitos de raio, em Luau para Roblox e em GLB para Unity, Godot, Unreal e three.js. Use para enfeitar mapas, criar florestas, jardins, ilhas, raios, tempestade, poder elétrico ou efeito de vitória.
---
# Natureza e raios

Arte original do estúdio, sem uso de arquivos de terceiros. Os caminhos são relativos a esta pasta. Veja `vitrine.png` e `raios.png` antes de escolher.

## Roblox: `KitVisual.luau`
Ponha como ModuleScript `KitVisual` em ReplicatedStorage.

```lua
local Kit = require(game:GetService("ReplicatedStorage"):WaitForChild("KitVisual"))
Kit.criar("cerejeira", Vector3.new(0, 10, 0), { pai = workspace, escala = 1.2, semente = 3 })
Kit.ilha(Vector3.new(30, 0, 0), 7.5, { { "carvalho", 0, 1 }, { "arbusto", 4, -3 } }, { semente = 5 })
Kit.raio.queda(alvo, { aviso = 1, aoCair = function() end })
```

- **Peças:** carvalho, cerejeira, betula, pinheiro, salgueiro, arbusto, samambaia, margaridas, capim, tronco, caminho, pedra, cogumelos.
- **Opções:** `pai`, `escala`, `semente` (muda a forma), `paleta`, `neve` (pinheiro), `flor` (margaridas, arbusto), `cor` (pedra, cogumelos).
- **Paletas** em `Kit.PALETAS`: verde, limao, rosa, outono, frio, magico. Uma nova tem três tons: sombra, meio e luz.
- **Raios:** `queda(onde)`, `explosao(onde)`, `corrente({pontos})`, `aura(onde)`. Opções: `cor`, `grossura`, `duracao`, `raio`, `quantos`, `pai`.

## Regras
1. A posição é a do chão. As peças não têm colisão: se o jogador deve bater no tronco, crie uma peça invisível só para isso.
2. Raio que machuca precisa de `aviso` e o dano fica no servidor, dentro de `aoCair`. O kit só desenha.
3. Cada raio acende uma vez e apaga aos poucos. Não repita mais de 3 por segundo no mesmo lugar e desligue os de enfeite quando `GuiService.ReducedMotionEnabled` for verdadeiro.
4. Uma árvore tem de 17 a 31 peças. Para floresta grande, crie uma e use `:Clone()`, espalhe poucas perto do jogador e meça no celular.
5. Para vento, mova as peças chamadas `Folha` no lado do jogador, só as próximas, com `workspace:BulkMoveTo`. Exemplo pronto: `Visual.client.luau`, na pasta `meu-obby` do repositório.
6. Mantenha a decoração fora do caminho e tire uma captura antes de entregar.

## Outros programas: `glb/`
Um arquivo por peça, com cor por vértice e origem no chão. No Godot o material precisa de "Vertex Color > Use as Albedo"; na Unity, de um shader que leia cor de vértice. Os raios existem só em Luau: refaça a lógica de `ziguezague` no motor usado.

Testado em simulação e em imagens geradas do mapa; não testado dentro do Roblox Studio, Unity, Unreal ou Godot.
