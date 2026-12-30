# Letra neon
Medido em um reel de 14,6 s, a 129 batidas por minuto.

- Fundo preto. Janela 3:4 no centro; título curto em negrito com emoji em cima, à esquerda.
- Troca de clipe a cada **2 batidas**. O clipe novo entra **vermelho**, com borrão vertical, e a cor volta em meio segundo.
- Na batida do meio, o mesmo clipe dá um soco e fica **preto e branco**; a cor retorna aos poucos.
- Borrão para o lado nos 2 últimos quadros antes do corte.
- Uma palavra por vez no centro. A sílaba cantada acende em vermelho, verde, amarelo ou ciano; as outras ficam brancas.
- Termina na mesma cena do começo, para repetir sem emenda.

```bash
python3 scripts/letra_neon.py --clipes a.mp4 b.mp4 c.mp4 --musica tema.wav --inicio 0 --duracao 12 \
  --titulo "O Mapa Ganhou Vida 😳" --letra letra.txt -o short.mp4
```
Em `letra.txt`, separe as sílabas com hífen: `co-ru-ja a-cor-dou`. O padrão é uma sílaba por meia batida; para acertar uma voz cantada, veja as opções de tempo em `--help`. Repita o primeiro clipe no fim. Requisitos em `../edicao-viral/scripts/requisitos.txt`.

Use de 5 a 7 clipes com o assunto no terço de cima ou de baixo, porque a palavra ocupa o meio. A letra também precisa ser própria ou licenciada.
