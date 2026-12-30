# 3D bonito: diga o que tem de mudar
"Deixa mais realista" não diz nada. Peça **uma** mudança por vez, com o nome da técnica, e compare na mesma câmera. A lista de 8 termos vem de um reel de gabriellasmar_; as explicações, os pedidos e a parte de Roblox são próprios.

| Termo | O que muda | Pedido pronto | No Roblox |
|---|---|---|---|
| Deslocamento de vértices | a forma se dobra de verdade | "Desloque os vértices de [superfície] com ondas somadas de 3 tamanhos e recalcule as normais" | malha feita no Blender ou EditableMesh; Terrain para água |
| Cinemática inversa | pé e mão encostam no lugar certo | "Fixe os pés em [chão] e a mão em [objeto]; joelho e cotovelo se ajustam" | IKControl |
| Reflexo de Fresnel | a borda reflete mais que o centro | "Aumente o reflexo do céu quando o olhar é rasante; de frente, mostre a cor do material" | Reflectance e SurfaceAppearance com aspereza baixa |
| Mapa de fluxo | espuma ou lava corre no sentido certo | "Mova a textura por um mapa de direção, com duas fases misturadas para não esticar" | Texture com OffsetStudsU/V, Beam com TextureSpeed |
| Dispersão de subsuperfície | a luz atravessa folha, gelo, pele | "Onde [objeto] é fino e está contra a luz, some um brilho da cor de dentro" | aproximação: Glass ou Neon por dentro e luz atrás |
| Sistema de partículas | gotas, poeira, faíscas | "Solte partículas só em [ponto], com gravidade, tamanhos variados e vida curta" | ParticleEmitter |
| Espalhamento atmosférico | o longe fica claro e tinge de sol | "Misture os objetos distantes com a cor do céu e aqueça a cor perto do sol" | Atmosphere, Sky e ColorCorrection |
| Câmera com mola | a câmera persegue com peso | "A câmera segue [alvo] com mola amortecida, atrasa na curva e não atravessa objetos" | mola no RenderStepped com CurrentCamera |

## Ordem
Forma, pose, material, movimento da superfície, luz por dentro, partículas, ar e, por último, câmera. Forma ruim com luz boa continua ruim.

## Pedido completo
> Tenho esta cena simples: [arquivo]. Não refaça tudo. Melhore em etapas, nesta ordem: [termos]. Em cada etapa mude só uma coisa, mantenha a mesma câmera e salve um clipe de 3 s com o nome da etapa. Olhe o resultado antes de seguir e desfaça se piorou.

Os clipes entram direto no estilo "de bloco a cinema", da skill `estilos-de-edit`.
Em `animar3d.mjs`, tudo depende só de `t`: calcule a mola da câmera desde o início ou use uma fórmula fechada, e use `sorte(semente)` nas partículas.
