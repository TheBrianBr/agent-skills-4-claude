"""Desmonta um vídeo de referência para registrar o estilo: cortes, ritmo, cores, volume e folhas de quadros.

  python3 desmontar_video.py referencia.mp4 -o pasta

Gera folha.jpg (36 quadros do vídeo todo), corte.jpg (16 quadros seguidos no maior corte) e medidas.json.
Precisa de FFmpeg, numpy e Pillow. Com librosa, mede também as batidas da música.
"""
import argparse, json, re, subprocess, sys
from pathlib import Path
import numpy as np
from PIL import Image


def roda(*a):
    return subprocess.run(["ffmpeg", "-hide_banner", "-nostdin", *a], capture_output=True, text=True, errors="ignore").stderr


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("video"); p.add_argument("-o", "--saida", default="desmontado")
    a = p.parse_args(); v = str(Path(a.video).resolve()); s = Path(a.saida); s.mkdir(parents=True, exist_ok=True)
    r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=codec_type,width,height,avg_frame_rate:format=duration", "-of", "json", v], capture_output=True, text=True)
    if r.returncode:
        sys.exit("Não consegui abrir o vídeo.")
    j = json.loads(r.stdout); dur = float(j["format"]["duration"])
    vd = next(x for x in j["streams"] if x["codec_type"] == "video"); som = any(x["codec_type"] == "audio" for x in j["streams"])
    n, d = map(int, vd["avg_frame_rate"].split("/")); fps = n / d
    m = {"duracao_s": round(dur, 2), "tamanho": f"{vd['width']}x{vd['height']}", "fps": round(fps, 2)}
    # quadros pequenos do vídeo todo: diferença entre vizinhos mostra os cortes
    b = subprocess.run(["ffmpeg", "-loglevel", "error", "-nostdin", "-i", v, "-vf", f"fps={min(30, fps):.3f},scale=36:36", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True).stdout
    f = np.frombuffer(b, np.uint8).reshape(-1, 36, 36, 3).astype(np.float32); taxa = min(30, fps)
    dif = np.abs(np.diff(f, axis=0)).mean((1, 2, 3)); cortes = []
    for i in np.argsort(-dif):
        viz = np.median(dif[max(0, i - 8):i + 9])
        if dif[i] > 18 and dif[i] > 3 * viz + 4 and all(abs(i - c) > taxa * .2 for c in cortes):
            cortes.append(int(i))
    maior = int(np.argmax(dif)) if len(dif) else 0
    t = sorted(round((c + 1) / taxa, 2) for c in cortes)
    m["cortes_s"] = t
    m["segundos_por_plano"] = round(dur / (len(t) + 1), 2)
    m["diferenca_fim_comeco"] = round(float(np.abs(f[-1] - f[0]).mean()), 1)
    q = Image.fromarray(f[::max(1, len(f) // 40)].reshape(-1, 36, 3).astype(np.uint8)).quantize(6)
    pal = q.getpalette()[:18]; cont = sorted(q.getcolors(), reverse=True); tot = sum(c for c, _ in cont)
    m["cores"] = [{"cor": "#%02X%02X%02X" % tuple(pal[i * 3:i * 3 + 3]), "parte": round(c / tot, 2)} for c, i in cont]
    if som:
        e = roda("-i", v, "-af", "ebur128=peak=true", "-f", "null", "-")
        k = re.findall(r"I:\s+(-?[\d.]+) LUFS", e); m["volume_lufs"] = float(k[-1]) if k else None
        m["silencios_s"] = [round(float(x), 2) for x in re.findall(r"silence_start: ([\d.]+)", roda("-i", v, "-af", "silencedetect=n=-38dB:d=0.35", "-f", "null", "-"))]
        try:
            import librosa
            x = subprocess.run(["ffmpeg", "-loglevel", "error", "-nostdin", "-i", v, "-ac", "1", "-ar", "22050", "-f", "f32le", "-"], capture_output=True).stdout
            bpm, bat = librosa.beat.beat_track(y=np.frombuffer(x, np.float32), sr=22050); bat = librosa.frames_to_time(bat, sr=22050)
            m["bpm"] = round(float(np.atleast_1d(bpm)[0]), 1)
            if len(bat) and t:
                m["cortes_na_batida"] = f"{sum(np.abs(bat - c).min() < .08 for c in t)} de {len(t)}"
        except ImportError:
            m["bpm"] = "instale librosa para medir"
    roda("-y", "-i", v, "-vf", f"fps={36 / dur:.5f},scale=220:-2,tile=9x4", "-frames:v", "1", "-q:v", "3", str(s / "folha.jpg"))
    ini = max(0, (maior - 6) / taxa); m["corte_ampliado_s"] = round(ini, 2)
    roda("-y", "-ss", f"{ini:.3f}", "-i", v, "-vf", "scale=260:-2,tile=8x2", "-frames:v", "1", "-q:v", "3", str(s / "corte.jpg"))
    (s / "medidas.json").write_text(json.dumps(m, ensure_ascii=False, indent=1), encoding="utf-8")
    print(json.dumps(m, ensure_ascii=False)); print(f"Agora olhe {s}/folha.jpg e {s}/corte.jpg: texto, movimento e história só se vê olhando.")


if __name__ == "__main__":
    main()
