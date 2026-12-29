#!/usr/bin/env python3
"""Gera um vídeo vertical 1080x1920 a partir de um roteiro JSON.

Uso: python3 gerar_short.py roteiro.json saida.mp4
Cena: texto, segundos e, opcionalmente, arquivo (vídeo ou imagem), inicio (s) e cor (#rrggbb).
Opcionais no topo: narracao, musica. Caminhos relativos ao JSON.
O som dos vídeos das cenas não é usado.
"""
import json, re, subprocess, sys, tempfile
from pathlib import Path

W, H, FPS = 1080, 1920, 30
IMAGENS = {".png", ".jpg", ".jpeg", ".webp"}


def erro(msg):
    sys.exit("Erro: " + msg)


def tempo(s):
    cs = round(s * 100)
    return f"{cs//360000}:{cs//6000%60:02}:{cs//100%60:02}.{cs%100:02}"


def main():
    if len(sys.argv) != 3:
        erro("uso: gerar_short.py roteiro.json saida.mp4")
    roteiro, saida = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve()
    if saida.exists():
        erro(f"{saida} já existe; escolha outro nome")
    dados = json.loads(roteiro.read_text(encoding="utf-8"))
    cenas = dados.get("cenas") or erro("o roteiro não tem cenas")

    def caminho(nome):
        p = (roteiro.parent / nome).resolve()
        return p if p.is_file() else erro(f"arquivo não encontrado: {p}")

    entradas, filtros, falas, t = [], [], [], 0.0
    for i, cena in enumerate(cenas):
        # arredonda para quadros inteiros, para o texto não sair de sincronia
        quadros = round(float(cena["segundos"]) * FPS)
        if quadros < 1:
            erro(f"cena {i+1}: segundos inválido")
        d = quadros / FPS
        if cena.get("arquivo"):
            p = caminho(cena["arquivo"])
            if p.suffix.lower() in IMAGENS:
                entradas += ["-loop", "1", "-framerate", str(FPS), "-t", str(d), "-i", str(p)]
            else:
                entradas += ["-ss", str(cena.get("inicio", 0)), "-t", str(d), "-i", str(p)]
            base = f"scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H}"
        else:
            cor = cena.get("cor", "#1b1f4b")
            if not re.fullmatch(r"#[0-9a-fA-F]{6}", cor):
                erro(f"cena {i+1}: cor deve ser #rrggbb")
            entradas += ["-f", "lavfi", "-t", str(d), "-i", f"color=0x{cor[1:]}:s={W}x{H}:r={FPS}"]
            base = "null"
        filtros.append(
            f"[{i}:v]{base},fps={FPS},setsar=1,format=yuv420p,"
            f"tpad=stop_mode=clone:stop_duration={d},trim=end_frame={quadros},setpts=PTS-STARTPTS[v{i}]"
        )
        texto = re.sub(r"[{}\\]", "", str(cena.get("texto", ""))).replace("\n", r"\N")
        if texto:
            falas.append(
                f"Dialogue: 0,{tempo(t)},{tempo(t+d)},T,,0,0,0,,"
                r"{\fad(120,80)\fscx85\fscy85\t(0,160,\fscx100\fscy100)}" + texto
            )
        t += d

    n = len(cenas)
    filtros.append("".join(f"[v{i}]" for i in range(n)) + f"concat=n={n}:v=1:a=0[j]")
    filtros.append("[j]ass=legenda.ass[v]")
    sons = {}
    for nome in ("narracao", "musica"):
        if dados.get(nome):
            sons[nome] = n + len(sons)
            entradas += (["-stream_loop", "-1"] if nome == "musica" else []) + ["-i", str(caminho(dados[nome]))]
    fmt = "aresample=48000,aformat=channel_layouts=stereo"
    fim = f"apad,atrim=0:{t},loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000[a]"
    if len(sons) == 2:
        filtros += [
            f"[{sons['narracao']}:a]{fmt},apad,asplit[f][k]",
            f"[{sons['musica']}:a]{fmt},volume=0.35[m]",
            "[m][k]sidechaincompress=threshold=0.03:ratio=8:attack=20:release=400[b]",
            f"[f][b]amix=inputs=2:duration=shortest:normalize=0,{fim}",
        ]
    elif sons:
        filtros.append(f"[{next(iter(sons.values()))}:a]{fmt},{fim}")
    else:
        entradas += ["-f", "lavfi", "-t", str(t), "-i", "anullsrc=r=48000:cl=stereo"]
        filtros.append(f"[{n}:a]anull[a]")

    ass = f"""[Script Info]
ScriptType: v4.00+
PlayResX: {W}
PlayResY: {H}
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, OutlineColour, BackColour, Bold, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: T,DejaVu Sans,92,&H00FFFFFF,&H00101010,&H00000000,1,1,7,0,5,130,130,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
""" + "\n".join(falas) + "\n"
    with tempfile.TemporaryDirectory() as pasta:
        Path(pasta, "legenda.ass").write_text(ass, encoding="utf-8")
        r = subprocess.run(
            ["ffmpeg", "-n", "-loglevel", "error", *entradas, "-filter_complex", ";".join(filtros),
             "-map", "[v]", "-map", "[a]", "-t", str(t), "-c:v", "libx264", "-crf", "20", "-pix_fmt", "yuv420p",
             "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", str(saida)],
            cwd=pasta,
        )
    if r.returncode:
        erro("o FFmpeg falhou; veja a mensagem acima")
    print(f"Pronto: {saida} ({t:g} s)")


if __name__ == "__main__":
    main()
