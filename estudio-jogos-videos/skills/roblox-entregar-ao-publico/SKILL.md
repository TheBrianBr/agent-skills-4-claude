---
name: roblox-entregar-ao-publico
description: Prepara um jogo do Roblox para ser recomendado e alcançar o maior público possível, com regras oficiais, liberação para todas as idades, nome, descrição, ícone, miniaturas, convite de amigos e plano da primeira semana. Use para "ninguém entra no meu jogo", "fazer o Roblox entregar meu jogo", antes de publicar ou quando as visitas caem.
---
# Fazer o Roblox entregar o jogo
Ninguém consegue obrigar o Roblox a recomendar um jogo. Dá para tirar tudo o que bloqueia e melhorar o que ele mede. Diga isso em uma linha e trabalhe na ordem abaixo. Regras lidas na documentação oficial em 30/12/2026; confira de novo se passou mais de um mês.

## 1. Portas: sem isto o jogo não chega às pessoas
| Público | O que precisa |
|---|---|
| **16+** | conta com 2 dias ou mais e em dia, idade verificada, primeira pergunta do questionário respondida |
| **9 a 15 (Select)** | tudo acima + verificação da conta (rosto se menor de 18, documento se 18+) + verificação em 2 etapas + questionário **completo** com nota Minimal, Mild ou Moderate + 2 meses seguidos de Roblox Plus/Premium **ou** taxa reembolsável de 1.000 Robux por jogo + avaliação |
| **5 a 8 (Kids)** | igual ao Select, só com nota Minimal ou Mild |

**Avaliação:** 100 jogadas de pessoas diferentes, com idade verificada (16+) e "muito engajadas", em 60 dias. Acompanhe em Creator Hub > jogo > Publish Settings > Manage Audience. A taxa volta se o jogo mantiver 25 dessas pessoas por 60 dias sem punição.

**Miniatura própria é obrigatória** para aparecer nas recomendações da página inicial. A automática não conta. Em Audience > Advanced Settings, "Exclude from recommendations" fica desligado.

Quem verifica idade, paga e responde ao questionário é a pessoa dona da conta. Nunca faça por ela nem peça documento na conversa. Responda com a verdade: nota errada tira o jogo do ar.

## 2. Vitrine: a pessoa vê e clica
`python3 scripts/conferir_vitrine.py vitrine.json` confere nome, descrição, ícone, miniaturas e nota.
- **Nome:** curto, com o gênero ou a promessa; não mude toda hora.
- **Descrição:** a primeira frase diz o que se faz. Use palavras que as pessoas procuram, uma vez cada.
- **Ícone:** 512x512, legível pequeno. **Miniaturas:** 1920x1080, 2 ou mais, para o Roblox escolher por pessoa.
- **Vídeo na página:** só jogo real gravado. Prévia em 3D, voz e propaganda são recusadas.
- **Idiomas:** ligue a tradução automática e revise nome e descrição em inglês.

Reduz a entrega: Robux ou prêmio no nome, capa que não bate com o jogo, palavras repetidas, cópia de outro jogo.

## 3. O que o Roblox mede, em ordem
1. **Quantos jogam depois de ver** e **quantos saem logo** (até 3 minutos).
2. **Em quantos dias voltam** e **quanto tempo jogam** (dia 1, dias 2 a 7, dias 8 a 28; até 60 min por dia contam).
3. Dias jogando **com amigos**, sessões de verdade, dias em que compram e Robux gastos.

São médias por pessoa, então jogo pequeno não perde por ser pequeno. No ranking só contam as pessoas que chegaram pela página inicial. Anúncio, Short e amigos não melhoram essa nota, mas **trazem as primeiras jogadas**, que fazem o jogo ser testado. Começar mal não condena: arrume e ele é testado de novo.

## 4. O que mudar no jogo
| Número ruim | Mude |
|---|---|
| Veem e não jogam | ícone e miniatura |
| Saem no primeiro minuto | entrada mais rápida, diversão já, nada de texto longo |
| Saem até 3 minutos | primeira vitória antes de 60 s e próximo objetivo visível |
| Não voltam | progresso salvo, meta para amanhã, novidade toda semana |
| Jogam sozinhos | algo melhor em dupla e o botão de `modelos/Convite.client.luau` |

O convite usa a tela oficial do Roblox e só aparece para quem pode convidar. Não pague visitas, não use robôs e não prometa Robux por entrar.

## 5. Primeira semana
1. **Antes:** vitrine sem nada para arrumar, teste em celular e no Studio (`testador-de-jogos`), progresso salvando.
2. **Dia 0:** publicar de preferência para o fim de semana, com o link nos vídeos (`hashtags-que-ajudam`, `ganchos-virais`).
3. **Dias 1 a 3:** 10 a 20 pessoas de verdade; anote onde param.
4. **Dia 4:** uma melhoria, a do maior abandono.
5. **Dia 7:** Creator Hub > Analytics > Acquisition > Home Recommendations. Mude uma coisa por vez.

Anúncio só depois que as pessoas ficarem; mostre o custo e espere um sim. Para medir a fundo: `roblox-game-health` e `roblox-liveops`. Para saber se há procura: `roblox-market-research`.

## Entrega
Situação de cada porta (pronta, falta, só a pessoa pode fazer), textos e imagens prontos, resultado do conferidor, até 3 mudanças no jogo e **um** próximo passo. Diga o que não foi testado no Roblox. Não publique, pague nem mude configurações sem um sim.

Fontes: [descoberta](https://create.roblox.com/docs/discovery), [perguntas](https://create.roblox.com/docs/discovery-faq), [publicar](https://create.roblox.com/docs/production/publishing/publish-games-and-places), [Kids e Select](https://create.roblox.com/docs/production/publishing/kids-and-select), [miniaturas](https://create.roblox.com/docs/production/publishing/thumbnails). Cópia aberta da documentação: github.com/Roblox/creator-docs.
