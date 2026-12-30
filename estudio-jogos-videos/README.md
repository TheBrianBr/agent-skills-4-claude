# Estúdio de Jogos e Vídeos

## Agentes
| Jogos | Vídeos |
|---|---|
| designer-de-jogos | roteirista-de-video |
| programador-de-jogos | editor-de-video |
| artista-de-jogos | animador-de-video |
| testador-de-jogos | revisor-de-video |
| criador-de-fases | cortador-de-shorts |
| escritor-de-historias | criador-de-miniaturas |
| compositor-de-som | especialista-em-youtube, pesquisador-de-hashtags |
| otimizador-de-jogos | editor-de-audio |
| publicador-de-jogos | tradutor-de-video-e-jogo |
| desenvolvedor-roblox | estrategista-de-renda |

**Ajudantes leves:** ajudante-de-jogos, ajudante-de-video, ajudante-de-textos e ajudante-de-pesquisa.

**Linha de montagem Roblox (SyphoDev):** roblox-asset-map, roblox-asset-mesh, roblox-asset-ui, roblox-asset-anim, roblox-asset-vfx, roblox-asset-sfx e roblox-market-scout. Quem os chama é a skill `roblox-build-orchestrator`.

A skill `equipe-do-estudio` escolhe o agente, a ordem e a reserva.

Peça em português, por exemplo:
- "Use o designer-de-jogos para planejar um jogo de plataforma e depois o programador-de-jogos para criar a primeira versão."
- "Use o editor-de-video para transformar video.mp4 em um Short com legenda."

## Skills
- **Jogos:** seleção do projeto awesome-gamedev-agent-skills (em inglês, sem alterações).
- **Vídeos:** roteiro-video, animacao-pixel, animacao-3d, empresa-de-ias, editar-video-ffmpeg, legendas-video, video-remotion, trailer-de-jogo, natureza-e-raios, sons-do-estudio, mapa-em-6-passos e renda-roblox-youtube, escritas para este pacote.

- **Vídeo curto e canal:** assistir-video, edicao-viral, hashtags-que-ajudam, roblox-entregar-ao-publico, filme-no-tempo, estilos-de-edit, ganchos-virais, um-video-por-dia, humanizer e marketing.
- **Acabamento de estúdio:** remaster-profissional, escrita para este pacote.
- **Ferramentas:** find-skills, playwright-cli e oficina-ecc.
- **Modelos prontos:** `modelos-prontos` traz um obby de Roblox, um jogo de navegador e um gerador de Shorts.

- **Roblox, da ideia ao lançamento (SyphoDev):** create-roblox-game, roblox-game-ideas, game-feasibility, roblox-market-research, roblox-build-orchestrator, roblox-code, sypho-roblox-ui, roblox-map, roblox-3d-model, roblox-texture-gen, roblox-vfx, roblox-sfx, roblox-animation, roblox-cutscene, roblox-liveops, roblox-game-health, obsidian-brain e roblox-skills-setup.
- **Ferramentas de Roblox:** ferramentas-roblox (lista e conexão com o Studio), roblox-dev-skill, roblox-codigo-atual (23 guias) e roblox-da-ideia-ao-lancamento (36 roteiros e o RBSmithy).
- **Criaturas 3D no Blender (UIverse):** blender-creature.
- **Ofícios (Claudeblox):** oficios-claudeblox, com 15 guias.
- **Biblioteca:** biblioteca-roblox baixa um guia por gênero e artes de jogos reais, direto da fonte.

Construir no Studio, usar o Blender e enviar arquivos ao Roblox só funciona no seu computador. Comece lá com `/roblox-skills-setup`.

## Usar no computador
Descompacte e rode `claude --plugin-dir ./estudio-jogos-videos`.
Para edição de vídeo, instale o FFmpeg; para animação, o Node.js.

## Créditos
Skills de jogos: https://github.com/gamedev-skills/awesome-gamedev-agent-skills (Apache-2.0, commit 07bce98). Licença e aviso na pasta `licencas`.

Roblox AI Skills, do canal **SyphoDev**: https://www.youtube.com/@SyphoDev (código em https://github.com/SyphoDev-yt/roblox-ai-skills, commit cf6891a). Uso livre em jogos próprios, inclusive comerciais. **É proibido vender estas skills ou colocá-las em pacote pago.** Alterações feitas aqui: a skill `roblox-ui` virou `sypho-roblox-ui`, para não conflitar com a outra, e dez descrições foram encurtadas em português.

blender-creature: https://github.com/uiverse-dev/claude-roblox-blender-skill-uiverse (MIT, commit cbead15). O Hunyuan3D-2 tem licença própria: confira antes de vender algo feito com ele.

oficios-claudeblox: https://github.com/Claudeblox/claudeblox (MIT, commit 8c40e49), adaptado.

Vídeo, texto e ferramentas, todos MIT salvo indicação, com ajustes e textos em português:
- edicao-viral: https://github.com/BusyBee3333/viral-video-edit-skills (commit c397ea8); `corte_fala.py` e `nota_do_short.py` são próprios.
- assistir-video: scripts de https://github.com/bradautomates/claude-video, pela cópia https://github.com/Aiworksolutions/claude-video-skill (commit 755c157); `painel.py`, `ver_som.py` e `tiktok.py` são próprios.
- filme-no-tempo: https://github.com/alirezarezvani/claude-skills, pasta `video` (commit 40b19f3).
- ganchos-virais: https://github.com/ootto-ai/claude-virality-skill (commit 542ed54).
- humanizer: https://github.com/blader/humanizer (commit 897c4c2).
- marketing: https://github.com/coreyhaines31/marketingskills (commit 47035bb).
- oficina-ecc: https://github.com/affaan-m/everything-claude-code (commit b5aa19e).
- playwright-cli: https://github.com/microsoft/playwright-cli (Apache-2.0, commit 030f1f2).
- RBSmithy Free, dentro de roblox-da-ideia-ao-lancamento: https://github.com/gogolumo/rbsmithy-roblox-claude-skill (commit bee6014).
- roblox-codigo-atual: https://github.com/EL4CTEO/roblox-skills (commit 1cf65e4).
- roblox-da-ideia-ao-lancamento: https://github.com/AshExplained/roblox-skills (commit a3a7b94).
- roblox-dev-skill: https://github.com/MSayib/roblox-dev-skill (commit 46cc55d).
- find-skills: https://github.com/vercel-labs/skills (commit d39719a).

estilos-de-edit: programas e receitas próprios, com o criador da referência citado em cada receita quando conhecido. Fontes Fredoka e Liberation, com licença OFL.
