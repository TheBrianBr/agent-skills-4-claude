---
name: video-remotion
description: Cria vídeos animados por código com Remotion e React, como intros, textos animados, explicações, gráficos e vídeos de produto. Use para gerar um vídeo do zero ou mexer em um projeto Remotion.
---
# Vídeo com Remotion

Remotion é gratuito para pessoas e empresas pequenas; empresas maiores podem precisar de licença. Confirme em https://www.remotion.dev/docs/license.

As skills oficiais trazem a API completa e atual. Se faltarem, ofereça instalá-las e só rode com a aprovação do usuário:
```bash
npx skills add remotion-dev/skills
```
Projeto novo: `npx create-video@latest`. Em projeto existente, mantenha a versão e todos os pacotes `remotion` e `@remotion/*` iguais.

## Regras
- A animação depende só do quadro: `useCurrentFrame()` com `interpolate()` ou `spring()`. Não use animação CSS, `setTimeout`, `Date.now()` nem `Math.random()`; use `random('semente')`.
- Em `interpolate`, limite com `extrapolateLeft: 'clamp'` e `extrapolateRight: 'clamp'`.
- Duração em quadros = segundos × fps. Cenas em `<Sequence>` ou `<Series>`.
- Arquivos locais em `public/` com `staticFile()`; use os componentes de mídia do Remotion, não `<img>` ou `<video>`.

```tsx
import {AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig} from 'remotion';

export const Titulo: React.FC<{texto: string}> = ({texto}) => {
  const frame = useCurrentFrame();
  const {fps} = useVideoConfig();
  const entrada = spring({frame, fps, config: {damping: 200}});
  const y = interpolate(entrada, [0, 1], [60, 0]);
  return (
    <AbsoluteFill style={{background: '#101828', justifyContent: 'center', alignItems: 'center'}}>
      <h1 style={{color: 'white', fontSize: 96, opacity: entrada, transform: `translateY(${y}px)`}}>{texto}</h1>
    </AbsoluteFill>
  );
};
```

## Fluxo
1. Roteiro com tempos, depois uma composição 1920x1080 ou 1080x1920 a 30 fps.
2. Imagem de teste por cena: `npx remotion still src/index.ts NomeDaComposicao teste.png --frame=45`. Olhe e corrija.
3. Vídeo: `npx remotion render src/index.ts NomeDaComposicao video.mp4`.
4. Confira com a skill editar-video-ffmpeg.
