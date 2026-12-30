"""Gera a trilha e os sons do vale por síntese (nada gravado ou copiado). Uso: python3 sons.py   (numpy e ffmpeg)"""
import sys
from pathlib import Path
import numpy as np
A = Path(__file__).resolve().parent
sys.path.insert(0, str(A.parents[1] / "estudio-jogos-videos/skills/sons-do-estudio/scripts"))
import gerar as g
g.RAIZ = A.parent
t, R, hz = g.tom, g.R, g.hz
def corda(n, d=2.2, v=1.0): # corda pinçada: harmônicos que somem em tempos diferentes
    x = g.tempo(d); f = hz(n)
    return v * sum(np.sin(2*np.pi*f*k*x) / k**1.3 * np.exp(-(1.6 + 1.1*k)*x) for k in range(1, 7)) * np.minimum(1, x/0.004) * np.minimum(1, (d-x)/0.02)
# lampião: nota em lá 5 (o jogo muda a altura)
g.salvar("sons", "lampiao", g.sala(g.juntar((0, .8, corda(81, 1.4)), (0, .25, t(hz(93), .9, "sino", 6)), (0, .1, g.ruido(.18, 25, 900, 5000))), .6, .25))
def pio(f1, f2, d):
    x = g.tempo(d); e = np.sin(np.pi*np.minimum(1, x/d))**.7
    f = f2 + (f1-f2)*np.exp(-9*x)
    return e*(np.sin(2*np.pi*np.cumsum(f)/R) + .18*np.sin(4*np.pi*np.cumsum(f)/R)) + e*.05*g.ruido(d, 1, 300, 900)
g.salvar("sons", "coruja", g.sala(g.juntar((0, .7, pio(330, 300, .28)), (.42, .75, pio(330, 300, .22)), (.8, 1, pio(360, 285, 1.0))), 1.2, .45))
g.salvar("sons", "vagalume", g.sala(g.juntar(*[(i*.09, .6, t(hz(n), .8, "sino", 6)) for i, n in enumerate([81, 88, 93, 100])]), .7, .3))
# trilha: 24 compassos, 76 bpm, escala pentatônica de lá (combina com as notas dos lampiões), laço perfeito
b, comp = 60/76, 24
n = round(R*b*4*comp); o = np.zeros(n); r = np.random.default_rng(46)
def por(ti, v, s): np.add.at(o, (int(ti*R) + np.arange(len(s))) % n, v*s)
AC = [(45, 52, 57), (50, 57, 62), (42, 49, 57), (40, 47, 56), (45, 52, 61), (50, 57, 66), (47, 54, 62), (40, 52, 59)]
E = [69, 71, 73, 76, 78, 81, 83, 85, 88]
FR = [[(0, 3), (1.5, 4), (2, 5)], [(0, 4), (2, 3), (3, 1)], [(0, 2), (1, 3), (2.5, 4)], [(0, 1), (2, 0)], [(0, 5), (1.5, 7), (2, 6), (3, 5)], [(0, 4), (2, 5)], [(0, 3), (1, 4), (2, 3), (3, 2)], [(0, 1), (1.5, 2)]]
for c in range(comp):
    T, ac, parte = c*4*b, AC[c % 8], c // 8
    for i, k in enumerate([0, 1, 2, 1, 2, 1]): por(T + i*b*.66, .2*(1 if i == 0 else .7), corda(ac[k], 2.6))
    for k in ac:
        x = g.tempo(4.6*b); env = np.sin(np.pi*x/x[-1])**.8
        por(T, .035, env*(np.sin(2*np.pi*hz(k+12)*x) + np.sin(2*np.pi*hz(k+12)*1.004*x)))
    if parte != 0 or c % 2 == 0:
        for q, k in FR[c % 8]: por(T + q*b + r.normal(0, .008), .2*r.uniform(.8, 1.05), corda(E[k], 2.4))
    if parte == 2:
        for q, k in FR[c % 8][:2]: por(T + q*b, .05, t(hz(E[k]+12), 1.6, "sino", 3))
    if parte: por(T, .16, t(74, .5, "seno", 9, fim=52))
g.salvar("sons", "vale-musica", g.sala(o, 1.4, .4, volta=True), .7)
