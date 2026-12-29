---
name: modelos-prontos
description: Modelos prontos para começar rápido, com um obby de Roblox em um único script, um jogo de navegador em um único arquivo e um gerador de Shorts verticais. Use quando pedirem um jogo ou vídeo pronto, uma base, build, template ou primeira versão.
---
# Modelos prontos

Os caminhos são relativos à pasta desta skill. Copie o modelo para a pasta do usuário e mude a cópia, nunca o original.

| Modelo | Arquivo | Como usar |
|---|---|---|
| Obby Roblox | `obby-roblox/Obby.server.luau` | Um só Script em ServerScriptService. Instruções no topo do arquivo |
| Jogo de navegador | `jogo-navegador/index.html` | Abra o arquivo. Teclado, mouse e toque |
| Short vertical | `short-vertical/gerar_short.py` | `python3 gerar_short.py exemplo.json saida.mp4` (requer Python 3 e FFmpeg com libass) |

## Personalizar
1. Pergunte só o tema, se não estiver claro. Troque nome, cores e textos; depois acrescente uma mecânica própria. Um modelo sem mudança não se destaca e, repetido em vídeos, pode prejudicar a monetização.
2. **Obby:** ajuste `CONFIG`. Mantenha `vao` até 7 e `subida` até 4: o pulo padrão alcança 7,2 studs de altura e cerca de 8,7 de distância. Novos tipos de fase entram na tabela `TIPOS`.
3. **Navegador:** valores em `CFG`. Confira com web-game-playtest.
4. **Short:** cada cena tem `texto`, `segundos` e, opcionalmente, `arquivo` (vídeo ou imagem) ou `cor`. `narracao` e `musica` são opcionais. Use gravações próprias.

O modelo do obby não vende nada. Acrescente passes só depois de medir a retenção, com o agente desenvolvedor-roblox.
