"""Estilo "de bloco a cinema": mostra o final, volta à versão feia e melhora uma etapa por vez, com uma linha de luz
varrendo a tela a cada troca, título grande e legenda curta.

  python3 bloco_a_cinema.py projeto.json -o short.mp4

projeto.json:
{"musica": "tema.wav", "inicio": 0,
 "cenas": [
  {"clipe": "final.mp4", "dur": 1.8, "titulo": "É tudo bloco", "sub": "Este mapa é só código"},
  {"clipe": "feio.mp4",  "dur": 1.8, "titulo": "Ele nasceu assim", "sub": "Uma caixa cinza"},
  {"clipe": "feio.mp4",  "dur": 1.8, "titulo": "\\"deixa mais bonito\\"", "riscar": true},
  {"clipe": "luz.mp4",   "dur": 2.6, "titulo": "Luz de recorte", "sub": "A borda acende", "varrer": true}],
 "contador": {"de": 0, "ate": 120, "texto": "blocos"}}

Grave todas as etapas com a MESMA câmera e a mesma duração: cada clipe continua do ponto em que o vídeo está,
e só o visual muda. "congelar": true recomeça o clipe do zero. O contador é opcional e o número tem de ser verdadeiro.
Precisa de FFmpeg, numpy e Pillow.
"""
import argparse, json, subprocess, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H, FPS, VARRE = 1080, 1920, 30, 0.42
AQUI = Path(__file__).resolve().parent


def fonte(t):
    return ImageFont.truetype(str(AQUI / "Fredoka-Bold.ttf"), t)


class Clipe:
    """Lê os quadros em sequência; se o clipe acabar, recomeça."""
    def __init__(self, arq, de):
        d = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", arq], capture_output=True, text=True, check=True).stdout)
        self.p = subprocess.Popen(["ffmpeg", "-loglevel", "error", "-stream_loop", "-1", "-ss", f"{de % d:.3f}", "-i", arq, "-an", "-vf",
                                   f"fps={FPS},scale={W}:{H}:force_original_aspect_ratio=increase:flags=lanczos,crop={W}:{H}",
                                   "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
        self.ultimo = None

    def quadro(self):
        b = self.p.stdout.read(W * H * 3)
        if len(b) == W * H * 3:
            self.ultimo = Image.frombytes("RGB", (W, H), b)
        if self.ultimo is None:
            sys.exit("Um dos clipes não abriu.")
        return self.ultimo.copy()

    def fechar(self):
        self.p.stdout.close(); self.p.kill(); self.p.wait()


def camada(cena):
    """Título e legenda com sombra macia, prontos para colar."""
    c = Image.new("RGBA", (W, 330)); d = ImageDraw.Draw(c); t = 82
    while d.textlength(cena.get("titulo", ""), font=fonte(t)) > W - 190 and t > 44:
        t -= 2
    f = fonte(t); d.text((95, 60), cena.get("titulo", ""), font=f, fill="white")
    y = 60 + t * 1.22
    if cena.get("sub"):
        g = 52
        while d.textlength(cena["sub"], font=fonte(g)) > W - 190 and g > 32:
            g -= 2
        d.text((97, y), cena["sub"], font=fonte(g), fill="white")
    s = Image.new("RGBA", c.size, (8, 12, 28, 0)); s.putalpha(c.getchannel("A").filter(ImageFilter.GaussianBlur(9)).point(lambda v: min(235, int(v * 1.7))))
    return Image.alpha_composite(s, c), d.textlength(cena.get("titulo", ""), font=f), t


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("projeto"); p.add_argument("-o", "--saida", default="short.mp4")
    a = p.parse_args(); j = json.loads(Path(a.projeto).read_text(encoding="utf-8")); raiz = Path(a.projeto).resolve().parent
    cenas = j["cenas"]; dur = sum(c["dur"] for c in cenas)
    if not 3 <= dur <= 90:
        sys.exit("A soma das durações precisa ficar entre 3 e 90 s.")
    cam = lambda x: str(raiz / x)
    cmd = ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-"]
    if j.get("musica"):
        cmd += ["-stream_loop", "-1", "-ss", str(j.get("inicio", 0)), "-i", cam(j["musica"]), "-map", "0:v", "-map", "1:a", "-t", f"{dur:.3f}",
                "-af", f"loudnorm=I=-14.5:TP=-2,aresample=48000,alimiter=limit=0.75:level=false,afade=t=out:st={dur - 0.5:.2f}:d=0.5", "-c:a", "aac", "-b:a", "192k"]
    cod = subprocess.Popen(cmd + ["-c:v", "libx264", "-crf", "17", "-preset", "fast", "-pix_fmt", "yuv420p", "-movflags", "+faststart", a.saida], stdin=subprocess.PIPE)
    # sombra atrás do título, para ler em qualquer fundo
    y = np.arange(H, dtype=np.float32); esc = (np.exp(-((y - 400) / 210) ** 2) * .42)[:, None, None]
    # linha de luz da troca
    lx = np.abs(np.arange(-90, 90, dtype=np.float32)); luz = np.clip(np.exp(-lx / 5) * 1.3 + np.exp(-lx / 30) * .5, 0, 1)[None, :, None]
    antes, arq_antes, t0 = None, None, 0.0
    topo = (0, 270); f = 0
    for n, c in enumerate(cenas):
        arq = cam(c["clipe"]); fim = int(round((t0 + c["dur"]) * FPS)); troca = arq != arq_antes
        if troca or c.get("congelar"):
            atual = Clipe(arq, 0 if c.get("congelar") else t0)
        else:
            atual, antes = antes, None
        texto, larg, tam = camada(c); velho = camada(cenas[n - 1])[0] if n else None
        varre = bool(c.get("varrer")) and antes is not None
        k = 0
        while f < fim:
            u = k / FPS
            im = atual.quadro()
            g = np.asarray(im, dtype=np.float32)
            im = Image.fromarray((g * (1 - esc)).astype(np.uint8))
            # o texto sobe um pouco e assenta; na varredura ele vem junto com a imagem
            e = 1 if varre or n == 0 else 1 - (1 - min(1, u / .22)) ** 3
            tx = texto if e >= 1 else Image.merge("RGBA", (*texto.split()[:3], texto.getchannel("A").point(lambda v, e=e: int(v * e))))
            im.paste(tx, (topo[0], int(topo[1] + 26 * (1 - e))), tx)
            if c.get("riscar") and u > .7:
                r = min(1, (u - .7) / .25)
                ImageDraw.Draw(im).line([(88, topo[1] + 60 + tam * .66), (88 + (larg + 14) * r, topo[1] + 60 + tam * .60)], fill=(255, 62, 62), width=10)
            if varre and u < VARRE:
                q = u / VARRE; q = q * q * (3 - 2 * q); x = int(-60 + (W + 120) * q)
                a0 = Image.fromarray((np.asarray(antes.quadro(), dtype=np.float32) * (1 - esc)).astype(np.uint8)); a0.paste(velho, topo, velho)
                if x > 0:
                    a0.paste(im.crop((0, 0, min(x, W), H)), (0, 0))
                b = np.asarray(a0, dtype=np.float32).copy(); i0, i1 = max(0, x - 90), min(W, x + 90)
                if i1 > i0:
                    l = luz[:, i0 - (x - 90):i1 - (x - 90)]
                    b[:, i0:i1] = b[:, i0:i1] * (1 - l) + np.array([255, 250, 232], dtype=np.float32) * l
                im = Image.fromarray(np.clip(b, 0, 255).astype(np.uint8))
            if j.get("contador"):
                q = j["contador"]; v = q["de"] + (q["ate"] - q["de"]) * min(1, f / FPS / dur)
                d = ImageDraw.Draw(im); s = f"{v:.0f}"; F1 = fonte(84)
                d.text((95, 1390), s, font=F1, fill="white", stroke_width=4, stroke_fill=(10, 14, 30))
                d.text((108 + d.textlength(s, font=F1), 1428), q["texto"], font=fonte(42), fill="white", stroke_width=3, stroke_fill=(10, 14, 30))
            cod.stdin.write(im.tobytes()); f += 1; k += 1
        if antes:
            antes.fechar()
        antes, arq_antes, t0 = atual, arq, t0 + c["dur"]
    antes.fechar(); cod.stdin.close()
    if cod.wait():
        sys.exit("O FFmpeg não conseguiu gravar.")
    print(f"Pronto: {a.saida}, {dur:.1f} s, {len(cenas)} cenas")


if __name__ == "__main__":
    main()
