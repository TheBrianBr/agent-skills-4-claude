---
name: biblioteca-roblox
description: Baixa e consulta duas bibliotecas de Roblox, um guia com modelos por gênero (simulator, tycoon, obby, RPG, terror, battle royale) e artes de 257 jogos reais para referência de interface, ícones, miniaturas e mapas. Use antes de desenhar um visual, miniatura ou loja, ou ao começar um jogo de um desses gêneros.
---
# Biblioteca Roblox

Rode o script desta pasta. Ele mostra onde os arquivos ficaram e não baixa de novo na mesma máquina.

## Guia de jogos
`bash scripts/baixar.sh guia`

- `templates/genre-*.md`: código base por gênero. Comece também por `templates/game-scaffold.md`.
- `references/*.md`: combate, inventário, salvamento, segurança, interface e mais.
- `workflows/*.md`: novo jogo, correção de erros, desempenho, segurança, publicação e monetização.

Foi escrito em março de 2026. Confira APIs nas skills `roblox-*` do estúdio, que são mais novas.
O autor não publicou licença: consulte para aprender e escreva código próprio. Não copie o texto para repositórios, produtos ou pacotes.

## Artes de jogos reais
`bash scripts/baixar.sh referencias`

- `game-refs/<gênero>/<jogo>/`: ícone, miniaturas e nota sobre o que funciona. O gênero do obby é `obby-and-platformer`.
- `ui-styles/`: menus, lojas e telas. `map-refs/`: mapas. `x-refs/*.md`: links de efeitos, animação e interface.

Olhe de 3 a 6 imagens do mesmo gênero. Anote cores, contraste, tamanho do texto e composição, e crie uma arte **original**. As imagens pertencem aos donos dos jogos: nunca use, publique ou copie personagens, logos e miniaturas.

Fontes: https://github.com/brockmartin/roblox-game-skill (sem licença) e https://github.com/isaiahagi/roblox-ai (MIT no código; as artes são de terceiros).
