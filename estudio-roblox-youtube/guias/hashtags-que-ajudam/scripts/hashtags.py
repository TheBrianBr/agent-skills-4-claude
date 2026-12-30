"""Hashtags com base em dados, sem chave de API.
  python3 hashtags.py buscas "roblox obby" "jogo de roblox" [--pais br --lingua pt-BR]
      mostra o que as pessoas digitam na busca do YouTube e as palavras que mais se repetem
  python3 hashtags.py historico videos.json
      compara as hashtags dos seus vídeos. O JSON é uma lista de {"texto": "... #roblox", "views": 123}"""
import json, re, statistics, sys, unicodedata, urllib.parse, urllib.request
from collections import Counter
VAZIAS = set("a o e de do da dos das em no na nos nas um uma para por com que como the of in to and for is my you me i on how it com os as meu seu".split())

def sem_acento(s): return "".join(c for c in unicodedata.normalize("NFD", s) if unicodedata.category(c) != "Mn")

def sugestoes(termo, pais, lingua):
    q = urllib.parse.urlencode({"client": "firefox", "ds": "yt", "hl": lingua, "gl": pais, "q": termo, "oe": "utf-8"})
    r = urllib.request.Request("https://www.google.com/complete/search?" + q, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(r, timeout=15) as f: return json.loads(f.read().decode("utf-8", "replace"))[1]

def buscas(args):
    op = {"--pais": "br", "--lingua": "pt-BR"}; termos = []
    it = iter(args)
    for a in it:
        if a in op: op[a] = next(it, op[a])
        else: termos.append(a)
    if not termos: sys.exit(__doc__)
    conta = Counter(); falhas = 0
    for t in termos:
        try: s = sugestoes(t, op["--pais"], op["--lingua"])
        except Exception as e: print(f"\n{t}: não consegui buscar ({e})"); falhas += 1; continue
        print(f"\n{t}" + ("" if s else ": nenhuma sugestão, sinal de que pouca gente procura assim"))
        for i, x in enumerate(s, 1): print(f"  {i:2}. {x}")
        for x in set(s):
            for p in set(re.findall(r"\w+", x.lower())) - VAZIAS:
                if len(p) > 2: conta[p] += 1
    if falhas == len(termos): sys.exit(1)
    print("\nPalavras que mais se repetem:")
    for p, n in conta.most_common(15): print(f"  #{sem_acento(p)}  em {n} buscas")
    print("\nA ordem é do Google. Isto mostra o que se procura, não quantas pessoas nem quantas visualizações.")

def historico(arq):
    v = [x for x in json.load(open(arq, encoding="utf-8")) if x.get("views") is not None]
    if not v: sys.exit("Nenhum vídeo com visualizações nesse arquivo.")
    geral = statistics.median(x["views"] for x in v); por = {}
    for x in v:
        for h in {sem_acento(h.lower()) for h in re.findall(r"#(\w+)", x.get("texto") or "")}: por.setdefault(h, []).append(x["views"])
    print(f"{len(v)} vídeos, mediana de {geral:.0f} visualizações\n\nhashtag | vídeos | mediana | leitura")
    for h, w in sorted(por.items(), key=lambda k: -statistics.median(k[1])):
        n, m = len(w), statistics.median(w)
        fora = len(v) - n
        nota = "poucos vídeos, ainda não diz nada" if n < 5 else "sem vídeos sem ela para comparar" if fora < 5 else "acima da sua mediana" if m > geral * 1.2 else "abaixo da sua mediana" if m < geral * .8 else "igual"
        print(f"#{h} | {n} | {m:.0f} | {nota}")
    print("\nIsto é coincidência, não prova: o assunto e o começo do vídeo pesam junto. Compare vídeos do mesmo tema e idade.")

if __name__ == "__main__":
    a = sys.argv[1:]
    if len(a) >= 2 and a[0] == "buscas": buscas(a[1:])
    elif len(a) == 2 and a[0] == "historico": historico(a[1])
    else: sys.exit(__doc__)
