"""Confere o mapa exportado (passo 6). Uso: python3 conferir.py m6.txt"""
import math, sys
P = [l.split("\t") for l in open(sys.argv[1], encoding="utf-8") if l.startswith("PECA")]
num = lambda l, i: float(l[i])
def ok(c, t):
    print("ok " if c else "ERRO", t)
    if not c: sys.exit(1)
ok(len(P) < 3000, f"{len(P)} peças, abaixo de 3000")
ok(all(math.isfinite(float(v)) for l in P for v in l[3:9]), "todas as posições são números válidos")
ok(all(0.05 <= float(v) <= 2048 for l in P for v in l[3:6]), "tamanhos que o Roblox aceita")
pedras = [(num(l, 6), num(l, 8), num(l, 4) / 2) for l in P if l[17] == "Caminho" and num(l, 3) == 3]
ok(len(pedras) == 5, "5 pedras no caminho")
vaos = [42.1 - (pedras[0][1] + pedras[0][2])]
vaos += [math.hypot(a[0] - b[0], a[1] - b[1]) - a[2] - b[2] for a, b in zip(pedras, pedras[1:])]
vaos.append(math.hypot(pedras[-1][0] - 37, pedras[-1][1]) - pedras[-1][2] - 13)
ok(max(vaos) < 7, f"maior pulo do cais até a ilha: {max(vaos):.1f} studs (limite 7)")
tab = sorted((num(l, 6), num(l, 7)) for l in P if l[17] == "Ponte" and l[12] == "WoodPlanks")
ok(max(b[0] - a[0] for a, b in zip(tab, tab[1:])) - 1.75 < 1 and max(abs(b[1] - a[1]) for a, b in zip(tab, tab[1:])) < 1, "ponte sem buracos nem degraus")
esc = [l for l in P if l[2] == "Truss"]
ok(len(esc) == 2 and all(num(l, 7) + 25 > 44 for l in esc), "2 escadas chegam na ponte")
luz = [(num(l, 6), num(l, 8)) for l in P if l[1] == "Luz"]
ok(all(math.hypot(x - a, z - b) > r + 2 for x, z in luz[:46] for a, b, r in pedras), "nenhum lampião em cima do caminho")
