"""Mede um Short antes de postar e diz o que arrumar. Só precisa de Python e FFmpeg.

  python3 nota_do_short.py video.mp4

A nota conta itens técnicos que passaram. Não prevê visualizações: nenhum programa consegue garantir isso.
"""
import json, re, subprocess, sys

L, A = 90, 160


def ff(*a, txt=True):
    r = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", *a], capture_output=True)
    if r.returncode:
        sys.exit("Não consegui ler o vídeo:\n" + r.stderr.decode("utf-8", "replace")[-500:])
    return r.stderr.decode("utf-8", "replace") if txt else r.stdout


def main():
    if len(sys.argv) != 2 or sys.argv[1] in ("-h", "--help"):
        sys.exit(__doc__)
    v = sys.argv[1]
    r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=codec_type,width,height:format=duration", "-of", "json", v], capture_output=True, text=True)
    if r.returncode:
        sys.exit("Não consegui abrir: " + v)
    d = json.loads(r.stdout); dur = float(d["format"]["duration"])
    im = next(s for s in d["streams"] if s["codec_type"] == "video"); som = any(s["codec_type"] == "audio" for s in d["streams"])
    F, n = 10, L * A
    bruto = ff("-i", v, "-an", "-vf", f"fps={F},scale={L}:{A},format=gray", "-f", "rawvideo", "-", txt=False)
    q = [bruto[i:i + n] for i in range(0, len(bruto) - n + 1, n)]
    # diferença média entre quadros vizinhos, de 0 a 255, e em quantas partes da tela houve mudança
    dif = [sum(abs(x - y) for x, y in zip(a[::3], b[::3])) / len(a[::3]) for a, b in zip(q, q[1:])]
    luz = [sum(a) / n for a in q]
    comeco = dif[:3 * F]
    parado = maior = fim = 0
    for i, x in enumerate(dif):
        parado = parado + 1 if x < 0.35 else 0
        if parado > maior:
            maior, fim = parado, i + 1
    cortes = [i / F for i, x in enumerate(dif, 1) if x > 24]
    # clarão: subida e descida fortes do brilho médio
    saltos = [i / F for i, (a, b) in enumerate(zip(luz, luz[1:]), 1) if abs(a - b) > 38]
    pior = max((sum(1 for y in saltos if x <= y < x + 1) for x in saltos), default=0)
    volta = sum(abs(x - y) for x, y in zip(q[0], q[-1])) / n
    itens = []
    def item(ok, nome, medida, conserto): itens.append((ok, nome, medida, conserto))
    item(im["height"] > im["width"] and im["height"] >= 1280, "Vertical e nítido", f"{im['width']}x{im['height']}", "exporte em 1080x1920")
    item(8 <= dur <= 60, "Duração", f"{dur:.1f} s", "tente ficar entre 8 e 60 s")
    item(luz[0] > 18, "Primeiro quadro visível", f"brilho {luz[0]:.0f} de 255", "comece direto na ação, sem tela preta")
    item(bool(dif) and max(dif[:5]) > 1.0, "Já começa em movimento", f"mudança {max(dif[:5], default=0):.1f} em 0,5 s", "corte o começo parado")
    item(bool(comeco) and max(comeco) > 8, "Algo forte antes de 3 s", f"maior mudança {max(comeco, default=0):.1f}", "traga a queda, a explosão ou o antes e depois para o começo")
    item(maior / F <= 1.5, "Sem trecho parado", f"maior {maior / F:.1f} s" + (f", perto de {fim / F:.0f} s" if maior > F else ""), "corte ou anime esse trecho")
    item(pior <= 3, "Sem excesso de clarões", f"até {pior} por segundo", "suavize os flashes; há risco para quem é sensível à luz")
    if som:
        e = ff("-i", v, "-vn", "-af", "ebur128=peak=true", "-f", "null", "-").split("Summary:")[-1]
        i, p = (float(re.search(rf"{k}:\s+(-?[\d.]+|-inf)", e)[1]) for k in ("I", "Peak"))
        s = [float(x) for x in re.findall(r"silence_duration: ([\d.]+)", ff("-i", v, "-vn", "-af", "silencedetect=noise=-45dB:d=0.7", "-f", "null", "-"))]
        item(-17 <= i <= -11 and p <= -0.5, "Volume", f"{i:.1f} LUFS, pico {p:.1f} dB", "deixe perto de -14 LUFS e pico até -1 dB")
        item(max(s, default=0) <= 1.0, "Sem buraco no som", f"maior silêncio {max(s, default=0):.1f} s", "corte a pausa ou ponha música")
    else:
        item(False, "Som", "não tem", "ponha música ou efeitos")
    bons = sum(1 for x in itens if x[0])
    print(f"{bons} de {len(itens)} itens técnicos passaram\n")
    for ok, nome, medida, conserto in itens:
        print(("OK       " if ok else "ARRUMAR  ") + f"{nome}: {medida}" + ("" if ok else f" -> {conserto}"))
    print(f"\nPara saber: {len(cortes)} cortes fortes" + (f", um a cada {dur / (len(cortes) + 1):.1f} s" if cortes else "") + f"; diferença entre o último e o primeiro quadro: {volta:.0f} (perto de 0 emenda sozinho).")
    print("Olhe também: a frase dá para ler no celular? O assunto é do jogador? O título diz a verdade?")
    print("A nota é técnica e não prevê visualizações.")


if __name__ == "__main__":
    main()
