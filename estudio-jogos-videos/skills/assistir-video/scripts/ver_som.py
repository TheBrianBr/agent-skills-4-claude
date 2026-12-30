"""Mostra o som em imagem e em números. Uso: python3 ver_som.py ARQUIVO [PASTA]   (precisa só do ffmpeg)
Cria som.png (onda em cima, espectro embaixo) e imprime volume, pico, silêncios e trechos altos."""
import re, subprocess, sys
from pathlib import Path
arq = sys.argv[1]; pasta = Path(sys.argv[2] if len(sys.argv) > 2 else "."); pasta.mkdir(parents=True, exist_ok=True)
def ff(*a):
    r = subprocess.run(["ffmpeg", "-hide_banner", "-nostdin", "-i", arq, *a], capture_output=True, text=True)
    if r.returncode: sys.exit("ffmpeg falhou: " + r.stderr[-400:])
    return r.stderr
if "Audio:" not in subprocess.run(["ffmpeg", "-hide_banner", "-i", arq], capture_output=True, text=True).stderr:
    sys.exit("Este arquivo não tem som.")
ff("-filter_complex", "[0:a:0]aformat=channel_layouts=mono,asplit[a][b];[a]showwavespic=s=1400x220:colors=orange[o];[b]showspectrumpic=s=1400x440:legend=0:scale=log:fscale=log[e];[o][e]vstack", "-frames:v", "1", "-y", str(pasta / "som.png"))
t = ff("-map", "0:a:0", "-af", "silencedetect=n=-45dB:d=0.35,ebur128=peak=true", "-f", "null", "-")
fim = t[t.rfind("Summary:"):]
pega = lambda n: re.search(rf"\b{n}:\s+(-?[\d.]+|-inf)", fim).group(1)
print(f"volume {pega('I')} LUFS | pico {pega('Peak')} dB | variação {pega('LRA')} LU")
ini = [float(x) for x in re.findall(r"silence_start: (-?[\d.]+)", t)]; fi = [float(x) for x in re.findall(r"silence_end: ([\d.]+)", t)]
for i, a in enumerate(ini): print(f"silêncio de {max(0, a):.1f}s até {f'{fi[i]:.1f}s' if i < len(fi) else 'o fim'}")
m = [(float(a), float(b)) for a, b in re.findall(r"t:\s*([\d.]+)\s+.*?M:\s*(-?[\d.]+)", t)]
seg = {}
for a, b in m: seg[int(a)] = max(seg.get(int(a), -99), b)
print("mais altos:", ", ".join(f"{s}s ({v:.0f})" for s, v in sorted(seg.items(), key=lambda x: -x[1])[:5]))
print("imagem:", pasta / "som.png")
