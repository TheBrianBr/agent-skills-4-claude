"""Corta os silêncios de um vídeo falado ou gameplay narrada, põe legenda curta e mistura música que abaixa sozinha na voz.
Só precisa de Python e FFmpeg (com libass, se usar --srt).

  python3 corte_fala.py bruto.mp4 -o pronto.mp4
  python3 corte_fala.py bruto.mp4 -o pronto.mp4 --srt fala.srt --musica tema.ogg --vertical --zoom
  python3 corte_fala.py bruto.mp4 --so-plano        mostra o que sairia, sem gravar

O .srt tem os tempos do vídeo BRUTO (veja a skill legendas-video); os tempos são refeitos depois dos cortes.
"""
import argparse, json, re, subprocess, sys, tempfile
from pathlib import Path

# área livre dos botões do aplicativo, em 1080x1920: a legenda fica centrada nesta altura
ALTURA_LEGENDA = 0.60


def rodar(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r.returncode:
        sys.exit("FFmpeg falhou:\n" + r.stderr[-1200:])
    return r


def dados(video):
    j = json.loads(rodar(["ffprobe", "-v", "error", "-show_entries", "stream=codec_type,width,height,r_frame_rate:format=duration", "-of", "json", video]).stdout)
    v = next((s for s in j["streams"] if s["codec_type"] == "video"), None)
    if not v or not any(s["codec_type"] == "audio" for s in j["streams"]):
        sys.exit("O arquivo precisa ter imagem e som.")
    a, b = map(int, v["r_frame_rate"].split("/"))
    return float(j["format"]["duration"]), min(a / b if b else 30, 60)


def trechos(video, dur, corte_db, pausa, folga):
    """Partes com fala. O limite acompanha o volume do vídeo, para funcionar com microfone baixo."""
    vol = rodar(["ffmpeg", "-hide_banner", "-i", video, "-af", "volumedetect", "-vn", "-f", "null", "-"]).stderr
    media = float(re.search(r"mean_volume: (-?[\d.]+)", vol)[1])
    limite = corte_db if corte_db is not None else max(-55, min(-24, media - 14))
    log = rodar(["ffmpeg", "-hide_banner", "-i", video, "-af", f"silencedetect=noise={limite}dB:d={pausa}", "-vn", "-f", "null", "-"]).stderr
    ini = [max(0, float(x)) for x in re.findall(r"silence_start: (-?[\d.]+)", log)]
    fim = [float(x) for x in re.findall(r"silence_end: ([\d.]+)", log)] + [dur]
    fala, t = [], 0.0
    for a, b in zip(ini, fim):
        if a - t > 0.12:
            fala.append((t, a))
        t = b
    if dur - t > 0.12:
        fala.append((t, dur))
    juntos = []
    for a, b in fala:
        a, b = max(0, a - folga), min(dur, b + folga * 1.5)  # o fim da palavra some mais devagar
        if juntos and a <= juntos[-1][1] + 0.05:
            juntos[-1] = (juntos[-1][0], b)
        else:
            juntos.append((a, b))
    return juntos, limite


def novo_tempo(t, partes):
    soma = 0.0
    for a, b in partes:
        if t < a:
            return soma
        if t <= b:
            return soma + t - a
        soma += b - a
    return soma


def ler_srt(arquivo):
    seg = lambda s: sum(float(x) * m for x, m in zip(re.split("[:]", s.replace(",", ".")), (3600, 60, 1)))
    for bloco in re.split(r"\r?\n\r?\n", Path(arquivo).read_text(encoding="utf-8-sig").strip()):
        m = re.search(r"([\d:,.]+)\s*-->\s*([\d:,.]+)[^\n]*\n(.+)", bloco, re.S)
        if m:
            yield seg(m[1]), seg(m[2]), " ".join(m[3].split())


def legendas(srt, partes, saida, w, h, por_vez):
    """Quebra cada fala em cartões de poucas palavras, com o tempo dividido pelo tamanho delas."""
    tam = round(min(w, h) * 0.1)
    hora = lambda t: f"{int(t // 3600)}:{int(t // 60 % 60):02d}:{t % 60:05.2f}"
    linhas = []
    for a, b, texto in ler_srt(srt):
        pal, cartoes = texto.split(), []
        while pal:
            n = next((i + 1 for i, p in enumerate(pal[:por_vez]) if p[-1] in ".!?,"), por_vez)
            cartoes.append(" ".join(pal[:n])); pal = pal[n:]
        total, t = sum(len(c) + 2 for c in cartoes), a
        for c in cartoes:
            d = (b - a) * (len(c) + 2) / total
            x, y = novo_tempo(t, partes), novo_tempo(t + d, partes)
            t += d
            if y - x > 0.08:
                limpo = c.replace("{", "(").replace("}", ")").replace("\\", "/")
                linhas.append(f"Dialogue: 0,{hora(x)},{hora(y)},L,,0,0,0,,{{\\pos({w // 2},{round(h * ALTURA_LEGENDA)})\\fscx88\\fscy88\\t(0,90,\\fscx100\\fscy100)}}{limpo}")
    cab = f"[Script Info]\nScriptType: v4.00+\nPlayResX: {w}\nPlayResY: {h}\n\n[V4+ Styles]\nFormat: Name, Fontname, Fontsize, PrimaryColour, OutlineColour, BackColour, Bold, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV\nStyle: L,Fredoka,{tam},&H00FFFFFF,&H00280D16,&H00000000,1,1,{max(3, tam // 11)},0,5,{w // 9},{w // 9},0\n\n[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
    Path(saida).write_text(cab + "\n".join(linhas) + "\n", encoding="utf-8")
    return len(linhas)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("video"); p.add_argument("-o", "--saida", default="pronto.mp4")
    p.add_argument("--srt"); p.add_argument("--musica")
    p.add_argument("--volume-musica", type=float, default=0.22)
    p.add_argument("--vertical", action="store_true", help="recorta o centro para 1080x1920")
    p.add_argument("--zoom", action="store_true", help="aproxima um pouco em um corte sim, outro não, para esconder o pulo")
    p.add_argument("--pausa", type=float, default=0.38, help="silêncio mínimo para cortar, em segundos")
    p.add_argument("--folga", type=float, default=0.09, help="respiro antes e depois da fala")
    p.add_argument("--silencio", type=float, help="limite em dB; sem isso, é calculado")
    p.add_argument("--palavras", type=int, default=3, help="palavras por legenda")
    p.add_argument("--so-plano", action="store_true")
    a = p.parse_args()
    if Path(a.saida).resolve() == Path(a.video).resolve():
        sys.exit("A saída não pode ser o próprio vídeo original.")
    dur, fps = dados(a.video)
    partes, limite = trechos(a.video, dur, a.silencio, a.pausa, a.folga)
    if not partes:
        sys.exit("Não achei fala. Tente --silencio -45.")
    if len(partes) > 400:
        sys.exit("Muitos cortes. Aumente --pausa.")
    fica = sum(y - x for x, y in partes)
    print(f"{dur:.1f}s -> {fica:.1f}s em {len(partes)} trechos (silêncio abaixo de {limite:.0f} dB)")
    if a.so_plano:
        print("\n".join(f"  {x:.2f} a {y:.2f}" for x, y in partes)); return
    info = json.loads(rodar(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height", "-of", "json", a.video]).stdout)["streams"][0]
    w, h = (1080, 1920) if a.vertical else (info["width"] // 2 * 2, info["height"] // 2 * 2)
    f = []
    for i, (x, y) in enumerate(partes):
        z = 1.08 if a.zoom and i % 2 else 1
        f.append(f"[0:v]trim={x:.3f}:{y:.3f},setpts=PTS-STARTPTS,fps={fps:.3f},scale={round(w * z / 2) * 2}:{round(h * z / 2) * 2}:force_original_aspect_ratio=increase,crop={w}:{h},setsar=1[v{i}]")
        f.append(f"[0:a]atrim={x:.3f}:{y:.3f},asetpts=PTS-STARTPTS,aresample=48000,aformat=channel_layouts=stereo,afade=t=in:d=0.012,afade=t=out:st={max(0, y - x - 0.012):.3f}:d=0.012[a{i}]")
    f.append("".join(f"[v{i}][a{i}]" for i in range(len(partes))) + f"concat=n={len(partes)}:v=1:a=1[vj][fala]")
    cmd = ["ffmpeg", "-y", "-loglevel", "error", "-i", a.video]
    with tempfile.TemporaryDirectory() as d:
        if a.srt:
            n = legendas(a.srt, partes, Path(d) / "l.ass", w, h, a.palavras); print(n, "legendas")
            esc = lambda c: Path(c).as_posix().replace(":", "\\:").replace("'", "")
            f.append(f"[vj]subtitles='{esc(Path(d) / 'l.ass')}':fontsdir='{esc(Path(__file__).resolve().parent)}'[v]")
        else:
            f.append("[vj]null[v]")
        limpa = "highpass=f=75,acompressor=threshold=0.1:ratio=3:attack=8:release=160:makeup=1.6"
        if a.musica:
            cmd += ["-stream_loop", "-1", "-i", a.musica]
            f.append(f"[fala]{limpa},asplit[f1][f2];[1:a]aresample=48000,aformat=channel_layouts=stereo,atrim=0:{fica:.3f},volume={a.volume_musica},afade=t=out:st={max(0, fica - 0.8):.3f}:d=0.8[m];[m][f2]sidechaincompress=threshold=0.03:ratio=7:attack=30:release=350[mb];[f1][mb]amix=2:normalize=0:duration=first[mix]")
        else:
            f.append(f"[fala]{limpa}[mix]")
        f.append("[mix]loudnorm=I=-15:TP=-1.5:LRA=11,aresample=48000[a]")
        g = Path(d) / "filtro.txt"; g.write_text(";\n".join(f), encoding="utf-8")
        # o FFmpeg 7 trocou o nome desta opção, e o 8 tirou o antigo
        v = re.search(r"ffmpeg version n?(\d+)", rodar(["ffmpeg", "-version"]).stdout)
        opcao = "-filter_complex_script" if v and int(v[1]) < 7 else "-/filter_complex"
        rodar(cmd + [opcao, str(g), "-map", "[v]", "-map", "[a]", "-c:v", "libx264", "-crf", "18", "-preset", "fast", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", a.saida])
    print("Pronto:", a.saida)


if __name__ == "__main__":
    main()
