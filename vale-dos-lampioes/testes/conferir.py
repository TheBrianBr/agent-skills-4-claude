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
# o que cada ponto do espaço é, lendo os terrenos na ordem em que foram colocados
T = [l.split("\t") for l in open(sys.argv[1], encoding="utf-8") if l.startswith("TERRA")]
T = [(l[1], *map(float, l[2:8]), l[8].strip()) for l in T]
def material(x, y, z):
    for f, cx, cy, cz, a, b, c, m in reversed(T):
        dx, dy, dz = x - cx, y - cy, z - cz
        dentro = (abs(dx) <= a / 2 and abs(dy) <= b / 2 and abs(dz) <= c / 2) if f == "B" else \
                 dx * dx + dy * dy + dz * dz <= a * a if f == "E" else (abs(dy) <= b / 2 and dx * dx + dz * dz <= a * a)
        if dentro: return m
    return "Air"
livre = lambda x, y, z: material(x, y, z) in ("Air", "Water")
def chao(x, z, de):
    y = de
    while y > -20 and livre(x, y, z): y -= 0.25
    return y
for lado in (-1, 1):
    deg = sorted((num(l, 7) + 0.55, num(l, 6), num(l, 8)) for l in P if l[1] == "Degrau" and num(l, 6) * lado > 0)
    ok(len(deg) == 28 and max(b[0] - a[0] for a, b in zip(deg, deg[1:])) < 2, "degraus baixos, dá para subir andando")
    ok(max(math.hypot(a[1] - b[1], a[2] - b[2]) for a, b in zip(deg, deg[1:])) < 6.6, "degraus encostados um no outro")
    y0 = chao(deg[0][1], deg[0][2], 12)
    ok(deg[0][0] - y0 < 5, f"primeiro degrau a {deg[0][0] - y0:.1f} studs do chão")
    preso = [d for d in deg if not livre(d[1], d[0] + 2.5, d[2])]
    ok(not preso, f"nenhum degrau dentro da pedra {preso[:3]}")
    ok(abs(deg[-1][0] - 44.7) < 1.6, "último degrau na altura da ponte")
esc = [l for l in P if l[2] == "Truss"]
ok(len(esc) == 8, "uma escada para cada casa")
for l in esc:
    x, y, z, h = num(l, 6), num(l, 7), num(l, 8), num(l, 4)
    a = math.atan2(x, -z); fx, fz = x - math.sin(a) * 1.8, z + math.cos(a) * 1.8
    pe = y - h / 2
    ruim = [round(k, 1) for k in (pe + 2 + i for i in range(int(h))) if not livre(fx, k, fz)]
    print("    escada", round(math.degrees(a)), "pé", round(pe, 1), "tapada em", ruim[:4], "chão", chao(fx, fz, y))
    ok(len(ruim) < 4, "escada livre para subir")
luz = [(num(l, 6), num(l, 8)) for l in P if l[1] == "Luz"]
ok(all(math.hypot(x - a, z - b) > r + 2 for x, z in luz[:46] for a, b, r in pedras), "nenhum lampião em cima do caminho")
ok(all(livre(x, 2.75, z) for x, z in luz), "todos os lampiões na água, fora da pedra")
import pathlib, re
linha = re.search(r"Vale\.VAGALUMES = (.*)", (pathlib.Path(__file__).resolve().parent.parent / "Vale.luau").read_text(encoding="utf-8")).group(1)
v = [tuple(map(float, p)) for p in re.findall(r"V3\(([-\d.]+), ([-\d.]+), ([-\d.]+)\)", linha)]
ok(len(v) == 5 and all(livre(*p) for p in v), f"5 vaga-lumes, todos fora da pedra {[material(*p) for p in v]}")
