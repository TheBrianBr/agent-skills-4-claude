"""Estilo "letra neon": janela 3:4 em fundo preto, título em cima, corte na batida, clarão vermelho que vira cor,
preto e branco com tranco na batida seguinte e uma palavra por vez, com a sílaba da vez acesa.

  python3 letra_neon.py --clipes a.mp4 b.mp4 c.mp4 --musica tema.wav --inicio 4 --duracao 12 \
      --titulo "Meu Mapa Ganhou Vida 😳" --letra letra.txt -o edit.mp4

letra.txt: palavras em ordem, com hífen entre as sílabas (a-go-ra o-lha is-so). Elas caem de meia em meia batida.
Para marcar o tempo exato, ponha uma por linha com os segundos na frente, contados do início do vídeo:  1.35 a-go-ra
Precisa de FFmpeg, numpy e Pillow; e de librosa, se você não passar --bpm.
"""
import argparse, re, subprocess, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H, FPS = 1080, 1920, 30
JX, JY, JW, JH = 92, 376, 896, 1192            # janela, medida na referência
CORES = [(255, 28, 40), (40, 255, 50), (255, 240, 30), (50, 235, 225)]
AQUI = Path(__file__).resolve().parent
EMOJI = [("/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf", 109), ("C:/Windows/Fonts/seguiemj.ttf", 96), ("/System/Library/Fonts/Apple Color Emoji.ttc", 96)]


def batidas(musica, ini, dur, bpm, primeira):
    if bpm:
        p = 60 / bpm
        return [t for t in np.arange(primeira % p, dur, p)]
    import librosa
    y, sr = librosa.load(musica, sr=22050, mono=True, offset=ini, duration=dur + 1)
    andamento, b = librosa.beat.beat_track(y=y, sr=sr, units="time", trim=False)
    print(f"andamento: {float(np.atleast_1d(andamento)[0]):.0f} batidas por minuto")
    b = [float(t) for t in b if t < dur - 0.1]
    if len(b) < 2:
        sys.exit("Não achei a batida. Passe --bpm.")
    while np.median(np.diff(b)) > 0.7:              # o rastreador às vezes conta metade das batidas
        b = sorted(b + [(x + y) / 2 for x, y in zip(b, b[1:])])
    # completa o começo, que o rastreador costuma perder
    p = float(np.median(np.diff(b)))
    while b[0] - p > -0.02:
        b.insert(0, max(0.0, b[0] - p))
    return b


def ler_letra(arq, bts, dur):
    texto = Path(arq).read_text(encoding="utf-8-sig").strip()
    com_tempo = re.findall(r"^\s*(\d+(?:\.\d+)?)\s+(\S+)\s*$", texto, re.M)
    if com_tempo and len(com_tempo) == len([l for l in texto.splitlines() if l.strip()]):
        pal = [(float(t), p) for t, p in com_tempo]
        fins = [t for t, _ in pal[1:]] + [dur]
        return [(t, min(f, t + 1.6), p.split("-")) for (t, p), f in zip(pal, fins)]
    grade = sorted({round(x, 3) for a, b in zip(bts, bts[1:] + [dur]) for x in (a, (a + b) / 2)})
    saida, i = [], 0
    for p in texto.split():
        sil = [s for s in p.split("-") if s]
        n = max(1, round(len(sil) / 2 + 0.1))       # palavra longa ganha mais tempo
        if i >= len(grade):
            print("A letra não coube na duração; parei em:", p); break
        fim = grade[i + n] if i + n < len(grade) else dur
        saida.append((grade[i], fim, sil)); i += n
    return saida


def borrar(img, forca, eixo):
    """Borrão de movimento em uma direção."""
    if forca < 2:
        return img
    a = np.asarray(img, dtype=np.float32); n = int(forca)
    pad = [(0, 0)] * a.ndim; pad[eixo] = (n // 2 + 1, n - n // 2)
    c = np.cumsum(np.pad(a, pad, mode="edge"), axis=eixo)
    T = a.shape[eixo]
    r = (np.take(c, range(n, n + T), eixo) - np.take(c, range(0, T), eixo)) / n
    return Image.fromarray(np.clip(r, 0, 255).astype(np.uint8), img.mode)


def desenhar_titulo(base, titulo):
    d = ImageDraw.Draw(base); x, y = JX, JY - 82
    f = ImageFont.truetype(str(AQUI / "LiberationSans-Bold.ttf"), 58)
    partes = [p for p in re.split(r"([\U0001F000-\U0001FAFF\u2600-\u27BF]\uFE0F?)", titulo) if p]
    larg = sum(66 if re.match(r"[\U0001F000-\U0001FAFF\u2600-\u27BF]", p) else d.textlength(p, font=f) for p in partes)
    if larg > JW:
        f = ImageFont.truetype(str(AQUI / "LiberationSans-Bold.ttf"), int(58 * JW / larg))
    for p in partes:
        if re.match(r"[\U0001F000-\U0001FAFF\u2600-\u27BF]", p):
            for arq, t in EMOJI:
                if Path(arq).exists():
                    e = Image.new("RGBA", (t * 2, t * 2)); ImageDraw.Draw(e).text((10, 10), p[0], font=ImageFont.truetype(arq, t), embedded_color=True)
                    if e.getbbox():
                        e = e.crop(e.getbbox()); e.thumbnail((62, 62), Image.LANCZOS); base.paste(e, (int(x), y + 2), e); x += 66
                    break
        else:
            d.text((x, y), p, font=f, fill="white"); x += d.textlength(p, font=f)


def palavra(sil, ativa, cor, idade, tam):
    """Camada com a palavra: sílaba da vez em cor viva com brilho, o resto em branco."""
    f = ImageFont.truetype(str(AQUI / "LiberationSans-Regular.ttf"), tam)
    larg = [f.getlength(s) for s in sil]; w, h = int(sum(larg)) + 160, tam * 3
    cam = Image.new("RGBA", (w, h), (0, 0, 0, 0)); luz = Image.new("RGBA", (w, h), cor + (0,))
    d, dl, x = ImageDraw.Draw(cam), ImageDraw.Draw(luz), 80
    for i, s in enumerate(sil):
        c = cor if i == ativa else (255, 255, 255)
        d.text((x, tam * 0.9), s, font=f, fill=c + (255,))
        if i == ativa:
            dl.text((x, tam * 0.9), s, font=f, fill=cor + (255,))
        x += larg[i]
    brilho = luz.filter(ImageFilter.GaussianBlur(13))
    brilho.putalpha(brilho.getchannel("A").point(lambda v: min(170, int(v * 1.25))))
    sombra = Image.new("RGBA", (w, h), (0, 0, 0, 0)); sombra.putalpha(cam.getchannel("A").filter(ImageFilter.GaussianBlur(4)).point(lambda v: int(v * .7)))
    r = Image.alpha_composite(Image.alpha_composite(brilho, sombra), cam)
    return borrar(r, [34, 14][idade], 0) if idade < 2 else r


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--clipes", nargs="+", required=True); p.add_argument("--musica", required=True)
    p.add_argument("--letra"); p.add_argument("--titulo", default="")
    p.add_argument("--inicio", type=float, default=0); p.add_argument("--duracao", type=float, default=12)
    p.add_argument("--bpm", type=float); p.add_argument("--primeira-batida", type=float, default=0)
    p.add_argument("--altura-letra", type=float, default=0.5, help="0 = topo da janela, 1 = base")
    p.add_argument("--ordem", action="store_true", help="não volta ao primeiro clipe no fim")
    p.add_argument("-o", "--saida", default="edit.mp4")
    a = p.parse_args()
    total = int(round(a.duracao * FPS))
    bts = batidas(a.musica, a.inicio, a.duracao, a.bpm, a.primeira_batida)
    letra = ler_letra(a.letra, bts, a.duracao) if a.letra else []
    # cada plano dura duas batidas: a primeira é a troca (vermelha), a segunda é o tranco em preto e branco
    q = [int(b * FPS + 1e-6) for b in bts]          # o quadro que contém a batida
    ini = [0] + [x for x in q[2::2] if x < total - 8]
    planos = []
    for i, x in enumerate(ini):
        fim = ini[i + 1] if i + 1 < len(ini) else total
        meio = next((y for y in q if x + 5 < y < fim - 3), None)
        planos.append((x, fim, meio))
    if len(planos) > 40:
        sys.exit("Muitos cortes; diminua a duração.")
    base = Image.new("RGB", (W, H)); desenhar_titulo(base, a.titulo)
    cod = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
                            "-ss", str(a.inicio), "-t", str(a.duracao), "-i", a.musica, "-map", "0:v", "-map", "1:a",
                            "-af", f"loudnorm=I=-14.5:TP=-1.5,aresample=48000,afade=t=in:d=0.03,afade=t=out:st={a.duracao - 0.12}:d=0.12",
                            "-c:v", "libx264", "-crf", "17", "-preset", "fast", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", a.saida], stdin=subprocess.PIPE)
    usados = {}
    for n, (x, fim, meio) in enumerate(planos):
        c = a.clipes[n % len(a.clipes)]
        if n == len(planos) - 1 and n > 1 and not a.ordem:
            c = a.clipes[0]                       # termina no plano do começo, para o vídeo emendar
        dur = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", c], capture_output=True, text=True, check=True).stdout)
        precisa = (fim - x) / FPS
        de = usados.get(c, 0.0)
        if de + precisa > dur:
            de = 0.0
        usados[c] = de + precisa
        bruto = subprocess.run(["ffmpeg", "-loglevel", "error", "-ss", f"{de:.3f}", "-i", c, "-an", "-vf",
                                f"fps={FPS},scale={JW}:{JH}:force_original_aspect_ratio=increase:flags=lanczos,crop={JW}:{JH},tpad=stop_mode=clone:stop_duration={precisa:.2f}",
                                "-frames:v", str(fim - x), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True, check=True).stdout
        tam = JW * JH * 3
        for k in range(fim - x):
            f = x + k; im = Image.frombytes("RGB", (JW, JH), bruto[k * tam:(k + 1) * tam] or bytes(tam))
            pb = meio is not None and f >= meio; kk = f - meio if pb else k
            # tranco: entra perto e assenta, com borrão vertical nos primeiros quadros
            z = 1 + (0.10 if pb else 0.20) * np.exp(-kk / 2.2) + 0.0012 * k
            w, h = JW / z, JH / z
            im = im.resize((JW, JH), Image.BILINEAR, ((JW - w) / 2, (JH - h) / 2, (JW + w) / 2, (JH + h) / 2))
            forca = ([58, 40, 20, 8] if not pb else [30, 38, 14])
            if kk < len(forca) and (n or pb):
                im = borrar(im, forca[kk], 0)
            if fim - f <= 2 and n < len(planos) - 1:
                im = borrar(im, 26 if fim - f == 2 else 60, 1)   # saída correndo para o lado
            g = np.asarray(im, dtype=np.float32) / 255
            g = np.clip((g - 0.5) * 1.12 + 0.485, 0, 1)
            cinza = (g @ np.array([.3, .59, .11], dtype=np.float32))[..., None]
            if pb:
                v = float(np.exp(-max(0, kk - 5) / 6))           # volta aos poucos para uma cor contida
                g = cinza * (1 + .06 * v) * (.45 + .55 * v) + g * (.55 - .55 * v)
            elif n:
                v = float(np.exp(-k / 4.5))                      # vermelho que vira cor
                g = g * (1 - v) + cinza * np.array([1.18, .03, .05], dtype=np.float32) * v
            quadro = base.copy(); quadro.paste(Image.fromarray((np.clip(g, 0, 1) * 255).astype(np.uint8)), (JX, JY))
            t = f / FPS
            for i, (t0, t1, sil) in enumerate(letra):
                if t0 <= t + 1e-6 < t1:
                    u = (t - t0) / max(t1 - t0, .01); s = min(len(sil) - 1, int(u * len(sil)))
                    ni = sum(len(x[2]) for x in letra[:i]) + s
                    q0 = t0 + (t1 - t0) * s / len(sil); idade = int((t - q0) * FPS + .5)
                    corpo = 84 if len("".join(sil)) <= 11 else 66
                    cam = palavra(sil, s, CORES[ni % 4], idade, corpo)
                    quadro.paste(cam, ((W - cam.width) // 2, int(JY + JH * a.altura_letra - cam.height / 2)), cam)
                    break
            cod.stdin.write(quadro.tobytes())
    cod.stdin.close()
    if cod.wait():
        sys.exit("O FFmpeg não conseguiu gravar.")
    print(f"Pronto: {a.saida}, {len(planos)} planos, {len(letra)} palavras")


if __name__ == "__main__":
    main()
