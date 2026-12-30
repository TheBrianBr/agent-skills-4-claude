---
name: ferramentas-roblox
description: Lista das ferramentas gratuitas que fazem o Claude criar, testar e corrigir um jogo Roblox no Studio, com links, licença e a ordem para instalar. Use para "conectar o Claude ao Roblox Studio", "o que instalar para fazer Roblox", Studio MCP, Rojo, ProfileStore, Wally, Rokit ou começar um jogo de um modelo profissional.
---
# Ferramentas de Roblox
Tudo aqui roda **no computador da pessoa**; pela nuvem dá para preparar os arquivos, não para abrir o Studio. A lista vem de um reel de superclaudee. Instale só o que o projeto pede e confira o link antes.

## Primeiro: conectar o Claude ao Studio
1. Abra o Roblox Studio atualizado e um lugar qualquer.
2. No **Assistant**, abra as configurações e entre em **MCP Servers**.
3. Em **Quick connect**, escolha **Claude Code** e clique em **Connect**.
4. Volte ao Claude Code e peça: "Mostre qual lugar está aberto no Studio".

Guia oficial: https://create.roblox.com/docs/studio/mcp. Os nomes dos botões podem mudar. Trabalhe em uma cópia do jogo: o Claude passa a editar o lugar aberto, e nem tudo dá para desfazer.

## Kit
| Ferramenta | Para quê | Licença | Quando |
|---|---|---|---|
| Studio MCP (dentro do Studio) | Claude edita, testa e lê erros | Roblox | sempre |
| [Rojo](https://github.com/rojo-rbx/rojo) | arquivos do computador entram no Studio | MPL-2.0 | projeto em arquivos |
| [Rokit](https://github.com/rojo-rbx/rokit) | instala as outras ferramentas na versão certa | MIT | junto com o Rojo |
| [Wally](https://github.com/UpliftGames/wally) | baixa bibliotecas | MPL-2.0 | se usar bibliotecas |
| [ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) | salva dados com trava, contra item duplicado | Apache-2.0 | jogo com moeda ou troca |
| [StyLua](https://github.com/JohnnyMorganz/StyLua) | arruma o código | MPL-2.0 | projeto em arquivos |
| [selene](https://github.com/Kampfkarren/selene) | aponta erros comuns | MPL-2.0 | projeto em arquivos |
| [Luau LSP](https://github.com/JohnnyMorganz/luau-lsp) | confere tipos | MIT | projeto em arquivos |
| [Fusion](https://github.com/dphfox/Fusion) | interface por código | MIT | menus complexos |
| [Blink](https://github.com/1Axen/blink) | rede rápida e com tipos | MIT | muitos jogadores e eventos |
| [Game Boilerplate](https://github.com/frrazer/roblox-game-boilerplate) | jogo-base com salvamento, compras e rede | domínio público | jogo novo e grande |
| Roblox Dev Skill | fatos atuais do Roblox | MIT | já incluída: `roblox-dev-skill` |

O reel cita ainda "Agent Skills" e "Roblox Brain". Há mais de um projeto com esses nomes, então eles não foram incluídos; `roblox-code`, `oficios-claudeblox` e as demais skills do estúdio cobrem o assunto.

## Biblioteca de efeitos, animações e miniaturas
[Virality Skills](https://github.com/Intelfy-Co/virality-skills) (código MIT) busca, no site NAAG Studio, milhares de efeitos e centenas de animações para Roblox, e mostra o que as miniaturas dos jogos mais jogados do gênero têm em comum. Não foi testada neste kit: o site é bloqueado na nuvem. No computador, com o sim da pessoa:
```text
/plugin marketplace add Intelfy-Co/virality-skills
/plugin install virality-skills@virality-skills
```
- A licença MIT é do código. Antes de vender algo no jogo, confira no site os termos de uso dos efeitos e das animações.
- As miniaturas são dos donos dos jogos: estude, não copie.
- As buscas vão para o site. Não escreva dados pessoais nem segredos do jogo.

## Qual caminho
- **Primeiro jogo ou obby:** só o Studio MCP e `modelos-prontos`.
- **Jogo com moedas, passes e muita gente:** Rojo, Rokit, Wally, ProfileStore e o jogo-base.

```bash
git clone https://github.com/frrazer/roblox-game-boilerplate meu-jogo
cd meu-jogo && git checkout 74ba12bd816eedeaa10f4c5a7928b91ca466e6c9
```
Leia `AGENTS.md` e `scripts/install.ps1` do projeto antes de rodar o instalador: ele pede PowerShell e [Aftman](https://github.com/LPGhatguy/aftman) e funciona no Windows e no Mac. Depois siga `roblox-studio-workflow`. O `roblox-skills-setup` confere o que já está instalado.
