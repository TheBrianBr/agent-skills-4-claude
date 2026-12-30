---
name: animacao-3d
description: Cria animação 3D só com código (three.js), sem IA de vídeo e sem programa de 3D, com cenas prontas, água, luz, câmera, música e sons, em MP4. Use para "animação 3D no Claude", Short 3D, historinha com personagens, criatura, barco, personagem de blocos ou divulgação de obby.
---
# Animação 3D por código

O Claude escreve a cena, e o computador desenha cada quadro. Requer Node.js 22 ou mais novo, FFmpeg e, uma única vez, nesta pasta:
```bash
npm install
npx playwright install chromium
```
A pasta `animacao-pixel` precisa ficar ao lado desta: a música e os sons vêm dela.

## Fluxo
Rode pelo caminho completo de `animar3d.mjs`, a partir da pasta do usuário.
```bash
node animar3d.mjs lista
node animar3d.mjs novo lago projeto.json
node animar3d.mjs previa projeto.json folha.jpg
node animar3d.mjs video  projeto.json teste.mp4 rapido
node animar3d.mjs video  projeto.json final.mp4
```
1. Entenda a história: quem aparece, onde está, o que se mexe, como é a luz e qual é a virada.
2. Sugira até três visuais e recomende um. Só pergunte se a escolha mudar o resultado.
3. Gere a prévia, **olhe os 8 quadros** e corrija. Depois use `rapido`, que faz metade do tamanho.
4. No teste, extraia quadros do momento principal e confira se dá para entender sem som. Só então faça o final. Sem placa de vídeo, o Full HD leva alguns minutos.

| Cena | História | Ajustes |
|---|---|---|
| `lago` | a ilha abre o olho para o barquinho | `visual`: `noite`, `entardecer`, `brinquedo`; cores do olho, barco e roupa; textos |
| `blocos` | personagem de blocos vence um obby sobre a lava | cores do personagem, plataformas, perigo e céu; textos |

`formato` é `vertical`, `horizontal` ou `quadrado`; `duracao`, de 6 a 60 s; `clima` usa as músicas da skill `animacao-pixel`.

## Criar uma cena nova
Copie a estrutura de `cenas/lago.js`: `resumo`, `duracao`, `clima`, `padrao`, `opcoes`, `sons(c, d)` e `montar({ c, w, h, d })`, que devolve `cena`, `cam`, `quadro(t, d)` e `texto(ctx, t, d)`. `motor3d.js` tem céu, água com reflexo, luzes, árvores, deformação de rocha, texto e movimentos.
- Tudo depende só de `t`. Use `sorte(semente)`, nunca `Math.random()` nem relógio.
- **Forma primeiro:** reconheça o personagem pela silhueta. Agrupe as peças e gire pelas juntas.
- **Luz:** uma principal com sombra, uma do céu e uma por trás para destacar o contorno. Use neblina para dar distância.
- **Câmera:** plano aberto para situar, aproximação antes da virada e plano fechado na virada. O assunto fica visível nos três formatos.
- **Atuação:** antecipação, ação, pausa e reação. A pausa depois do susto vale mais que outro movimento.
- **Som:** um para cada ação importante, no mesmo instante.

## Deixar mais realista
Leia `termos-3d.md`: 8 técnicas com pedido pronto e o equivalente no Roblox. Mude uma por vez.

## História curta que prende (10 a 15 s)
0 a 2 s: algo estranho já aparece. 2 a 6 s: o personagem se aproxima. 6 a 8 s: a virada. 8 a 10 s: pausa e reação. Final: uma frase curta ou piada. Crie personagens e histórias próprios.

## Biblioteca externa para inspiração
O repositório `petergpt/cpp-3d-styles` (licença MIT) reúne 630 estilos com vídeos e código em C++. É o que mais combina com os "630 estilos" citados em vídeos sobre o tema. Ele não faz parte deste kit nem foi testado aqui. Se a pessoa quiser usá-lo, explique que é código de terceiros e que será compilado e executado no computador dela, e espere o sim.
