# De bloco a cinema
Referência: reel de gabriellasmar_, uma onda feita em código que melhora em 8 etapas (40 s).

1. **0 a 2 s:** o resultado final, com uma frase que surpreende.
2. **2 a 4 s:** corte seco para a versão feia: "Ele nasceu assim".
3. O pedido vago aparece entre aspas e é **riscado de vermelho**: "deixa mais bonito".
4. **Uma melhoria por vez**, cerca de 2 a 4 s cada. Uma linha de luz varre a tela e troca a imagem e o título juntos. Título é o nome da técnica; a legenda diz o que mudou em até 5 palavras.
5. Volta rápida ao feio e de novo ao final, com uma frase de fechamento.

A câmera e o movimento são iguais em todas as etapas; só o visual muda. É isso que faz a comparação funcionar. Um número pequeno embaixo (blocos, velocidade) dá vida, se for verdadeiro.

```bash
python3 scripts/bloco_a_cinema.py projeto.json -o short.mp4
```
O formato do projeto está no começo do programa. Para as etapas de um mapa, use a skill `mapa-em-6-passos`; para pedir cada melhoria em 3D, `../animacao-3d/termos-3d.md`.
