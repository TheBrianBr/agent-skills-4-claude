"""Confere nome, descrição, ícone e miniaturas antes de publicar no Roblox.
Uso: python3 conferir_vitrine.py vitrine.json
{"nome":"", "descricao":"", "icone":"icone.png", "miniaturas":["m1.png"], "classificacao":"Minimal", "traduzido":true}
Os caminhos são relativos ao JSON. Precisa do ffprobe. Não prevê jogadores: só acha o que impede ou reduz a entrega."""
import json, re, subprocess, sys
from collections import Counter
from pathlib import Path
if len(sys.argv) != 2: sys.exit(__doc__)
arq = Path(sys.argv[1]); v = json.loads(arq.read_text(encoding="utf-8")); erros = avisos = 0

def diz(nivel, frase):
    global erros, avisos
    erros += nivel == "ARRUMAR"; avisos += nivel == "ATENÇÃO"; print(f"{nivel:8} {frase}")

def tamanho(p):
    r = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height", "-of", "csv=p=0", str(p)], capture_output=True, text=True)
    n = re.findall(r"\d+", r.stdout); return (int(n[0]), int(n[1])) if len(n) >= 2 else None

nome, desc = v.get("nome", "").strip(), v.get("descricao", "").strip()
diz("OK" if nome else "ARRUMAR", f"nome: {nome or 'vazio'}")
emojis = len(re.findall(r"[\U0001F300-\U0001FAFF\u2600-\u27BF]", nome))
if emojis > 2: diz("ATENÇÃO", f"nome com {emojis} emojis; o Roblox recomenda 1 ou 2")
if not desc: diz("ARRUMAR", "descrição vazia")
elif len(desc) > 1000: diz("ARRUMAR", f"descrição com {len(desc)} letras; o limite é 1000")
else: diz("OK", f"descrição com {len(desc)} letras")
if desc: print(f"         primeira frase: {re.split(r'(?<=[.!?])', desc)[0].strip()[:140]}")
for campo, txt in (("nome", nome), ("descrição", desc)):
    if re.search(r"\brobux\b|gr[aá]tis|\bfree\b|\bgiveaway\b|sorteio", txt, re.I): diz("ARRUMAR", f"{campo} fala em Robux, grátis ou sorteio: isso reduz a entrega")
    if re.search(r"discord|https?://|\.gg/|youtube\.com|tiktok\.com", txt, re.I): diz("ARRUMAR", f"{campo} tem link ou rede social; use Social Links")
    rep = [(p, n) for p, n in Counter(re.findall(r"\w{4,}", txt.lower())).items() if n >= (3 if campo == "nome" else 6)]
    if rep: diz("ARRUMAR", f"{campo} repete demais: " + ", ".join(f"{p} ({n}x)" for p, n in rep))
ic = v.get("icone")
if not ic: diz("ARRUMAR", "sem ícone")
else:
    t = tamanho(arq.parent / ic)
    diz("ARRUMAR" if not t or t[0] != t[1] else "OK" if t[0] >= 512 else "ATENÇÃO", f"ícone {ic}: " + (f"{t[0]}x{t[1]} (ideal 512x512)" if t else "não abriu"))
m = v.get("miniaturas") or []
if not m: diz("ARRUMAR", "sem miniatura própria: o jogo não pode aparecer nas recomendações da página inicial")
for x in m:
    t = tamanho(arq.parent / x); bom = t and abs(t[0] / t[1] - 16 / 9) < 0.01
    diz("OK" if bom and t[0] >= 1920 else "ATENÇÃO" if bom else "ARRUMAR", f"miniatura {x}: " + (f"{t[0]}x{t[1]} (ideal 1920x1080)" if t else "não abriu"))
if len(m) == 1: diz("ATENÇÃO", "só 1 miniatura; com 2 ou mais o Roblox pode escolher a melhor para cada pessoa")
if len(m) > 10: diz("ARRUMAR", "mais de 10 miniaturas")
c = v.get("classificacao")
if not c: diz("ARRUMAR", "questionário de conteúdo não respondido")
elif c in ("Minimal", "Mild"): diz("OK", f"{c}: pode chegar a todas as idades, se passar pela avaliação")
elif c == "Moderate": diz("ATENÇÃO", "Moderate: só a partir de 9 anos")
elif c == "Restricted": diz("ATENÇÃO", "Restricted: só 18 anos ou mais")
else: diz("ATENÇÃO", f"{c}: só 16 anos ou mais")
if not v.get("traduzido"): diz("ATENÇÃO", "tradução não conferida; ligue a automática e revise nome e descrição em inglês")
print(f"\n{erros} para arrumar, {avisos} para olhar"); sys.exit(1 if erros else 0)
