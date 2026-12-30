"""Gera todos os sons do estúdio por síntese. Nada foi gravado ou copiado.
Uso: python3 gerar.py [efeitos|musicas|avisos|memes]   (precisa de numpy e ffmpeg)"""
import subprocess, sys, wave
from pathlib import Path
import numpy as np

R = 44100
RAIZ = Path(__file__).resolve().parent.parent
rng = np.random.default_rng(7)
hz = lambda nota: 440 * 2 ** ((nota - 69) / 12)
tempo = lambda d: np.arange(int(R * d)) / R


def tom(f, d, forma="seno", queda=6.0, ataque=0.004, fim=None, vibra=0.0):
    t = tempo(d)
    freq = np.full_like(t, f) if fim is None else f * (fim / f) ** (t / d)
    if vibra:
        freq = freq * (1 + vibra * np.sin(2 * np.pi * 6 * t))
    fase = 2 * np.pi * np.cumsum(freq) / R
    if forma == "seno":
        o = np.sin(fase)
    elif forma == "sino":
        o = np.sin(fase) + 0.45 * np.sin(2.76 * fase) * np.exp(-9 * t) + 0.25 * np.sin(5.4 * fase) * np.exp(-16 * t)
    else:  # soma de harmônicos abaixo de 9 kHz: sem chiado de serrilhado
        ks = range(1, 24, 2) if forma in ("quadrada", "triangulo") else range(1, 16)
        o = np.zeros_like(t)
        for k in ks:
            if k * max(f, fim or f) < 9000:
                o += np.sin(k * fase) * (1 / k**2 * (-1) ** (k // 2) if forma == "triangulo" else 0.6 / k)
    return o * np.exp(-queda * t) * np.minimum(1, t / ataque) * np.minimum(1, (d - t) / 0.01)


def ruido(d, queda=10.0, grave=200, agudo=6000, ataque=0.002):
    n = int(R * d)
    e = np.fft.rfft(rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1 / R)
    e *= 1 / (1 + (f / agudo) ** 4) * (f**2 / (f**2 + grave**2))
    o = np.fft.irfft(e, n)
    t = tempo(d)
    return o / (np.abs(o).max() + 1e-9) * np.exp(-queda * t) * np.minimum(1, t / ataque) * np.minimum(1, (d - t) / 0.01)


def juntar(*partes):
    """partes: (início em s, volume, som)"""
    n = max(int(i * R) + len(s) for i, _, s in partes)
    o = np.zeros(n)
    for i, v, s in partes:
        a = int(i * R)
        o[a : a + len(s)] += v * s
    return o


def sala(x, tamanho=0.5, quanto=0.18, volta=False):
    """Eco curto em estéreo. volta=True dobra a cauda sobre o começo, para o laço não falhar."""
    n = int(R * tamanho)
    t = np.arange(n) / R
    canais = []
    for _ in range(2):
        r = rng.standard_normal(n) * np.exp(-7 * t / tamanho)
        r = np.convolve(r, np.ones(6) / 6, "same")
        r /= np.sqrt((r**2).sum())
        m = len(x) + n
        c = np.fft.irfft(np.fft.rfft(x, m) * np.fft.rfft(r, m), m)
        if volta:
            c[:n] += c[len(x) : len(x) + n]
            c = c[: len(x)]
            canais.append(x + quanto * c)
        else:
            canais.append(np.pad(x, (0, n)) + quanto * c)
    return np.stack(canais, 1)


def salvar(pasta, nome, est, pico=0.8, wav=False):
    est = est / np.abs(est).max() * pico
    destino = RAIZ / pasta / (nome + (".wav" if wav else ".ogg"))
    destino.parent.mkdir(exist_ok=True)
    tmp = destino.with_suffix(".tmp.wav")
    with wave.open(str(tmp), "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(R)
        w.writeframes((est * 32767).astype("<i2").tobytes())
    if wav:
        tmp.replace(destino)
    else:
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", str(tmp), "-c:a", "libvorbis", "-q:a", "5", str(destino)], check=True)
        tmp.unlink()


def arpejo(notas, passo, d, forma="sino", queda=5, v=0.5):
    return [(i * passo, v, tom(hz(n), d, forma, queda)) for i, n in enumerate(notas)]


def efeitos():
    E = {
        "pulo": juntar((0, 0.8, tom(280, 0.2, "triangulo", 8, fim=720))),
        "pulo-duplo": juntar((0, 0.7, tom(380, 0.18, "triangulo", 8, fim=900)), (0.07, 0.6, tom(560, 0.2, "triangulo", 8, fim=1350))),
        "aterrissar": juntar((0, 0.9, tom(150, 0.16, "seno", 22, fim=70)), (0, 0.25, ruido(0.12, 35, 300, 2500))),
        "passo": juntar((0, 0.6, tom(120, 0.07, "seno", 45, fim=80)), (0, 0.35, ruido(0.06, 60, 500, 3500))),
        "fase-concluida": juntar(*arpejo([72, 76, 79], 0.08, 0.55)),
        "mundo-novo": juntar(*arpejo([67, 72, 76, 79, 84], 0.09, 0.9, v=0.45), (0, 0.18, ruido(0.6, 3, 2000, 9000, 0.35))),
        "estrela": juntar(*arpejo([79, 83, 86, 91, 95], 0.06, 0.8, queda=6, v=0.4)),
        "moeda": juntar((0, 0.5, tom(hz(83), 0.09, "quadrada", 8)), (0.075, 0.5, tom(hz(90), 0.42, "quadrada", 8))),
        "vitoria": juntar(*[(t, 0.32, tom(hz(n), d, "quadrada", 2.6)) for t, d, ac in [(0, .22, (67, 71, 74)), (.18, .22, (67, 71, 74)), (.36, .4, (69, 72, 76)), (.72, 1.5, (72, 76, 79, 84))] for n in ac], (0.72, 0.5, tom(hz(48), 1.2, "triangulo", 3)), *[(0.75 + i * 0.07, 0.2, tom(hz(n), 0.6, "sino", 6)) for i, n in enumerate([84, 88, 91, 96])]),
        "queda": juntar((0, 0.7, tom(780, 0.75, "triangulo", 1.8, fim=150, vibra=0.02))),
        "derrota": juntar(*[(i * 0.17, 0.5, tom(hz(n), 0.4, "triangulo", 5)) for i, n in enumerate([67, 65, 62, 57])]),
        "dano": juntar((0, 0.7, tom(260, 0.2, "quadrada", 13, fim=110)), (0, 0.4, ruido(0.12, 28, 400, 4000))),
        "gelo-quebrando": juntar(*[(float(rng.uniform(0, 0.28)), 0.35, tom(float(rng.uniform(1900, 5200)), 0.22, "sino", 22)) for _ in range(16)], (0, 0.6, ruido(0.3, 16, 1800, 9500))),
        "escorregar": juntar((0, 0.7, ruido(0.7, 2.5, 1600, 6500, 0.12)), (0, 0.12, tom(1500, 0.7, "seno", 2.5, 0.12, fim=1150))),
        "lava": juntar((0, 0.5, ruido(1.4, 1.5, 60, 420, 0.15)), *[(float(rng.uniform(0, 1.1)), 0.5, tom(float(rng.uniform(90, 170)), 0.13, "seno", 18, 0.02, fim=float(rng.uniform(220, 380)))) for _ in range(9)]),
        "trovao": juntar((0, 0.8, ruido(0.12, 28, 900, 8000)), (0.05, 1, ruido(2.2, 1.9, 25, 260, 0.03)), (0.35, 0.6, ruido(1.6, 2.4, 25, 180, 0.12))),
        "raio-eletrico": juntar((0, 0.55, ruido(0.4, 9, 1800, 9000) * np.sign(np.sin(2 * np.pi * 63 * tempo(0.4)))), (0, 0.35, tom(1500, 0.35, "quadrada", 11, fim=180))),
        "explosao": juntar((0, 1, ruido(1.1, 4.5, 30, 900)), (0, 0.9, tom(110, 0.6, "seno", 6, fim=32))),
        "vento-rapido": juntar((0, 0.8, ruido(0.38, 3, 700, 3200, 0.16))),
        "portal": juntar((0, 0.35, tom(220, 1.1, "triangulo", 2, 0.1, fim=880, vibra=0.03)), (0, 0.3, tom(331, 1.1, "seno", 2, 0.1, fim=1320, vibra=0.03)), (0.55, 0.2, ruido(0.6, 4, 3000, 9000, 0.2))),
        "poder": juntar(*[(i * 0.045, 0.35, tom(hz(60 + n), 0.2, "quadrada", 9)) for i, n in enumerate([0, 4, 7, 12, 5, 9, 12, 17, 7, 11, 14, 19])]),
        "botao": juntar((0, 0.6, tom(620, 0.07, "seno", 30, fim=880))),
        "botao-voltar": juntar((0, 0.6, tom(700, 0.08, "seno", 28, fim=430))),
        "compra": juntar((0, 0.4, ruido(0.05, 60, 2500, 9000)), (0.05, 0.45, tom(hz(88), 0.5, "sino", 7)), (0.13, 0.45, tom(hz(95), 0.7, "sino", 6))),
        "negado": juntar((0, 0.55, tom(196, 0.13, "quadrada", 5)), (0.15, 0.55, tom(147, 0.24, "quadrada", 6))),
        "contagem": juntar((0, 0.6, tom(660, 0.16, "quadrada", 12))),
        "valendo": juntar((0, 0.5, tom(1320, 0.55, "quadrada", 4.5)), (0, 0.4, tom(1980, 0.5, "seno", 6))),
        "surpresa": juntar((0, 0.45, tom(hz(75), 0.7, "quadrada", 4)), (0, 0.45, tom(hz(81), 0.7, "quadrada", 4)), (0, 0.5, tom(70, 0.5, "seno", 7))),
    }
    for nome, x in E.items():
        salvar("efeitos", nome, sala(x, 0.35, 0.12))


def avisos():
    A = {
        "comecou": juntar(*arpejo([64, 69, 71, 76], 0.11, 0.9, queda=4)),
        "terminou": juntar(*arpejo([72, 76, 79, 84], 0.09, 1.0, queda=4)),
        "preciso-de-voce": juntar(*[(t, 0.5, tom(hz(n), 0.5, "sino", 6)) for t, n in [(0, 81), (0.14, 76), (0.42, 81), (0.56, 76)]]),
        "enviado": juntar((0, 0.25, ruido(0.45, 4, 900, 5000, 0.2)), *[(0.12 + i * 0.07, 0.45, tom(hz(n), 0.8, "sino", 5)) for i, n in enumerate([67, 74, 79, 86])]),
        "ate-logo": juntar(*arpejo([76, 72, 67], 0.14, 0.9, queda=4)),
        "ajudante-terminou": juntar(*arpejo([79, 84], 0.09, 0.5, queda=7)),
    }
    for nome, x in A.items():
        salvar("avisos", nome, sala(x, 0.5, 0.16), 0.55, wav=True)


def deslizar(notas, forma, vibra=0.0, queda=0.6):
    """notas: (hz inicial, hz final, duração), uma depois da outra"""
    t, partes = 0, []
    for f, g, d in notas:
        partes.append((t, 0.5, tom(f, d, forma, queda, 0.03, fim=g, vibra=vibra)))
        t += d * 0.96
    return juntar(*partes)


def palmas(n, d):
    return juntar(*[(float(rng.uniform(0, d)), float(rng.uniform(0.1, 0.35)), ruido(0.05, 70, 700, float(rng.uniform(2500, 5500)))) for _ in range(n)])


def memes():
    """Reações para cortes de vídeo. Melodias próprias: nada imita uma gravação conhecida."""
    prato = lambda d, q: ruido(d, q, 3500, 11000)
    caixa = juntar((0, 0.7, ruido(0.16, 24, 900, 7000)), (0, 0.6, tom(210, 0.12, "seno", 26, fim=150)))
    trombone = lambda f, g, d, v=0.0: deslizar([(f, g, d)], "serra", v, 0.7)
    M = {
        "impacto-grave": sala(juntar((0, 1, tom(92, 1.5, "seno", 2.6, fim=34)), (0, 0.45, tom(184, 0.5, "triangulo", 8, fim=60)), (0, 0.35, ruido(0.09, 45, 100, 1800))), 1.6, 0.35),
        "trombone-triste": sala(juntar((0, 0.5, trombone(294, 288, 0.38)), (0.42, 0.5, trombone(277, 271, 0.38)), (0.84, 0.5, trombone(262, 256, 0.38)), (1.26, 0.6, trombone(247, 208, 1.25, 0.022))), 0.5, 0.15),
        "corneta": sala(juntar(*[(t, 0.33, tom(f, d, "serra", 0.8, 0.012, fim=f * 0.97)) for t, d in [(0, 0.13), (0.17, 0.13), (0.34, 0.13), (0.52, 0.85)] for f in (466, 587, 698)]), 0.4, 0.15),
        "bateria-de-piada": sala(juntar((0, 0.8, caixa), (0.17, 0.9, tom(120, 0.3, "seno", 12, fim=62)), (0.44, 0.6, prato(1.1, 4)), (0.44, 0.7, tom(75, 0.25, "seno", 14, fim=45))), 0.4, 0.15),
        "grilos": sala(juntar(*[(b + i * 0.045, 0.4, tom(4300 + 90 * (i % 2), 0.034, "seno", 8, 0.008)) for b in (0, 0.62, 1.24, 1.86) for i in range(5)]), 0.8, 0.12),
        "disco-riscado": sala(juntar((0, 0.8, ruido(0.16, 5, 900, 4200, 0.02) * np.sin(2 * np.pi * 260 * tempo(0.16))), (0.15, 1, ruido(0.42, 5, 500, 3800, 0.03)), (0.15, 0.4, tom(1500, 0.4, "serra", 6, fim=180))), 0.3, 0.1),
        "suspense": sala(juntar(*[(t, 0.42, tom(hz(n), d, "serra", 1.6, 0.02)) for t, d, ac in [(0, 0.45, (43, 50, 55, 58)), (0.5, 0.45, (43, 50, 55, 58)), (1.0, 1.9, (39, 46, 51, 57))] for n in ac], *[(t, 0.7, tom(62, 0.6, "seno", 5, fim=40)) for t in (0, 0.5, 1.0)]), 1.2, 0.3),
        "subida-de-tensao": sala(juntar((0, 0.5, ruido(2.2, 0.01, 900, 7000, 2.0)), (0, 0.3, tom(140, 2.2, "serra", 0.01, 1.8, fim=1120)), (0, 0.2, tom(210, 2.2, "serra", 0.01, 1.8, fim=1690))), 0.4, 0.12),
        "mola": sala(juntar((0, 0.8, tom(170, 0.75, "triangulo", 4.5, fim=330, vibra=0.22))), 0.3, 0.1),
        "estalo": sala(juntar((0, 0.9, tom(420, 0.07, "seno", 26, 0.002, fim=1250))), 0.2, 0.06),
        "certo": sala(juntar((0, 0.5, tom(hz(88), 0.35, "sino", 6)), (0.11, 0.55, tom(hz(93), 0.8, "sino", 5))), 0.4, 0.12),
        "errado": sala(juntar(*[(t, 0.4, tom(f, 0.3, "serra", 0.8, 0.01)) for t in (0, 0.36) for f in (110, 117)]), 0.2, 0.08),
        "violino-triste": sala(deslizar([(hz(76), hz(76), 0.75), (hz(76), hz(74), 0.4), (hz(72), hz(72), 0.75), (hz(71), hz(71), 0.4), (hz(69), hz(69), 1.5)], "serra", 0.009, 0.5), 1.4, 0.4),
        "plateia-palmas": sala(palmas(420, 2.4), 0.7, 0.25),
        "coral-uau": sala(juntar(*[(0.02 * i, 0.3, tom(hz(n), 2.0, "triangulo", 0.9, 0.18, vibra=0.006)) for i, n in enumerate([60, 64, 67, 72, 76, 79])], (0.1, 0.08, ruido(1.6, 1.5, 3000, 9000, 0.3))), 1.6, 0.45),
        "camera-lenta": sala(juntar((0, 0.8, tom(420, 1.5, "serra", 1.2, 0.02, fim=48)), (0, 0.3, ruido(1.4, 2, 100, 900, 0.1))), 0.8, 0.25),
    }
    for nome, est in M.items():
        salvar("memes", nome, est)


# nome: (bpm, acordes por compasso, escala da melodia, timbres, balanço)
MUSICAS = {
    "mundo-1-escola": (126, [(48, 4, 7), (45, 3, 7), (53, 4, 7), (55, 4, 7)], [0, 2, 4, 7, 9], "quadrada", "sino", 1),
    "mundo-2-doces": (112, [(53, 4, 7), (50, 3, 7), (58, 4, 7), (48, 4, 7)], [0, 2, 4, 7, 9], "triangulo", "sino", 2),
    "mundo-3-vulcao": (138, [(45, 3, 7), (45, 3, 7), (53, 4, 7), (52, 4, 7)], [0, 3, 5, 7, 10], "serra", "quadrada", 3),
    "mundo-4-espaco": (98, [(50, 3, 7), (46, 4, 7), (53, 4, 7), (48, 4, 7)], [0, 2, 3, 7, 10], "triangulo", "sino", 4),
    "mundo-5-gelo": (104, [(52, 3, 7), (48, 4, 7), (55, 4, 7), (50, 4, 7)], [0, 3, 5, 7, 10], "seno", "sino", 5),
}


def musicas():
    for nome, (bpm, acordes, escala, base, solo, sem) in MUSICAS.items():
        g = np.random.default_rng(100 + sem)
        batida = 60 / bpm
        compassos = 16
        n = round(R * batida * 4 * compassos)
        o = np.zeros(n)

        def por(t, v, s):  # o que passa do fim volta ao começo: laço perfeito
            np.add.at(o, (int(t * R) + np.arange(len(s))) % n, v * s)

        calmo = sem in (4, 5)
        raiz = 57 if sem == 3 else 60 + (acordes[0][0] % 12)
        motivos = [[(p, int(g.integers(0, 5))) for p in sorted(g.choice(8, 5 if not calmo else 3, replace=False))] for _ in range(3)]
        bumbo = tom(130, 0.22, "seno", 16, fim=45)
        for c in range(compassos):
            t0 = c * 4 * batida
            fund, ter, qui = acordes[c % 4]
            notas = [fund, fund + ter, fund + qui, fund + 12]
            for i in range(8):  # baixo
                if not calmo or i in (0, 3, 6):
                    por(t0 + i * batida / 2, 0.3, tom(hz(fund - 12 + (12 if i % 4 == 3 and not calmo else 0)), batida * (0.45 if not calmo else 1.2), "triangulo", 4))
            for x in notas[:3]:  # cama
                por(t0, 0.055 if base == "serra" else 0.085, tom(hz(x + 12), batida * 4, "triangulo" if base == "quadrada" else base, 0.35, 0.25))
            for i in range(16 if not calmo else 8):  # arpejo
                passo = batida / 4 if not calmo else batida / 2
                por(t0 + i * passo, 0.06, tom(hz(notas[[0, 2, 1, 3][i % 4]] + 24), 0.22, base if base != "serra" else "quadrada", 11))
            if 2 <= c % 16 < 14:  # melodia: motivo A, A, B, C
                for p, grau in motivos[[0, 0, 1, 2][c % 4]]:
                    alvo = raiz + 12 + escala[grau]
                    if p in (0, 4):  # tempo forte cai em nota do acorde
                        alvo = min((m + 12 * k for m in notas for k in range(0, 4)), key=lambda q: abs(q - alvo))
                    por(t0 + p * batida / 2, 0.17 if solo == "sino" else 0.1, tom(hz(alvo), 0.7, solo, 4.5))
            for i in range(4):
                if i % 2 == 0 or (not calmo and sem == 3):
                    por(t0 + i * batida, 0.45, bumbo)
                if i % 2 == 1:
                    por(t0 + i * batida, 0.16 if not calmo else 0.07, ruido(0.16, 22, 900, 7000))
            for i in range(8):
                por(t0 + i * batida / 2, 0.05 if i % 2 else 0.03, ruido(0.05, 60, 6000, 12000))
        salvar("musicas", nome, sala(o, 0.9 if calmo else 0.5, 0.3 if calmo else 0.15, volta=True), 0.7)


if __name__ == "__main__":
    for parte in sys.argv[1:] or ["efeitos", "avisos", "musicas", "memes"]:
        {"efeitos": efeitos, "avisos": avisos, "musicas": musicas, "memes": memes}[parte]()
