# Mangá vermelho
Referência: reel de carlobyfilm sobre ritmo na edição (48,9 s, horizontal).

- **Só três cores:** vermelho vivo (`#F0001E`), quase preto (`#0A0F12`) e creme (`#FFF8EF`). O fundo troca entre as três a cada ideia.
- Um personagem desenhado a traço preto, recortado, com **sombra vermelha deslocada** para o lado. Sobre o fundo escuro, ele vira silhueta.
- Letra feita à mão, em tamanhos diferentes na mesma frase. As palavras entram **uma a uma, junto com a voz**. A palavra que importa vem enorme, em letra de pincel, passando por trás ou pela frente do personagem.
- Cada tema abre com um cartão de número gigante: "1 RESPIRO".
- Troca de cena por inversão de cores, com o mesmo desenho no lugar. Um defeito digital rápido só na virada.

Para fazer: `video-remotion`, com personagens próprios em PNG transparente e fonte com licença aberta. Na referência, os desenhos são de um mangá famoso; não use personagens de outros em vídeo monetizado.

# Três regras de ritmo da mesma aula
1. **Respiro:** não corte todo silêncio. Deixe de 0,4 a 1 s depois da frase forte, da piada ou do susto. No `corte_fala.py`, aumente a pausa mínima ou proteja esse trecho.
2. **J-cut e L-cut:** no J, o som da próxima cena entra antes da imagem. No L, o som da cena atual continua sobre a próxima imagem. Comece com 0,3 a 0,6 s.
3. **B-roll:** imagem de apoio para esconder um corte e mostrar o que está sendo dito. Mostre a coisa no momento em que a palavra é falada.

J-cut de 0,4 s entre `a.mp4` (usa 4 s) e `b.mp4` (com pelo menos 0,4 s antes da imagem que entra), ambos do mesmo tamanho e com som:
```bash
ffmpeg -i a.mp4 -i b.mp4 -filter_complex "[0:v]trim=0:4,setpts=PTS-STARTPTS[va];[1:v]trim=0.4,setpts=PTS-STARTPTS[vb];[va][vb]concat=n=2:v=1[v];[0:a]atrim=0:4,afade=t=out:st=3.6:d=0.4[aa];[1:a]afade=t=in:d=0.1,adelay=3600:all=1[ab];[aa][ab]amix=inputs=2:duration=longest:normalize=0[s]" -map "[v]" -map "[s]" jcut.mp4
```
