#!/usr/bin/env python3
"""Onset-locked cutter v2 — cut on EVERY moment the song enables.

Differences from a marker/priority-based builder:
  - Cut grid = librosa onset grid (every audible hit/transient), not just
    beat-tracker beats filtered by priority. Nothing is skipped.
  - Cuts NEVER land off-grid: sparse passages hold; busy passages burst
    (floor 0.13s ~= 4 frames, keep-the-stronger merge below that).
  - All boundaries quantized to exact 30fps frame indices (zero drift).
  - Top-quartile onsets get a punch-in accent (subtle zoom) on the new shot.
  - Segment picking rotates a footage pool, avoiding the same source
    back-to-back, optionally restricted to accepted shots from a
    shot_map.json produced by scan_shot_quality.py (recommended — needs
    ~60+ usable shots for a dense high-energy window).

Usage:
  build_onset_cut.py --config job.json [--shot-map assets/sourced_footage/shot_map.json]

job.json:
  {
    "slug": "my_edit_01",
    "audio": "path/to/song.wav",
    "window": [81.92, 103.92],
    "hook_lines": ["line one", "line two"],
    "title": "song title",
    "artist": "artist name",
    "footage_files": ["path/to/clip1.mp4", "path/to/clip2.mp4", ...],
    "out_dir": "outputs/my_edit",
    "footage_credit": "optional footage credit line",
    "album_line": "optional album/context line",
    "formato": "cheio",          # tela cheia (padrão) ou "moldura"
    "corte_minimo": 0.35,        # segundos entre cortes; padrão 0.13
    "em_ordem": false,           # true = usa os clipes na ordem da lista, para antes e depois
    "texto_ate": 3.5             # quando o texto some, em segundos
  }

Needs a deep footage pool (60+ usable shots) for dense high-energy windows —
a shallow pool makes the rotation repeat visibly. Run scan_shot_quality.py
first to build the shot_map.json; without --shot-map, every file in
footage_files is treated as fully usable and random offsets are picked.
"""
from __future__ import annotations

import argparse
import json
import random
import subprocess
from pathlib import Path

import numpy as np

FONT = (Path(__file__).resolve().parents[0] / "fonte.ttf").as_posix().replace(":", "\\:")

FPS = 30
FRAME = 1.0 / FPS
W, H, WIN, WIN_X, WIN_Y = 1080, 1920, 1000, 40, 470
MIN_GAP = 0.13            # perceptual floor between cuts (~4 frames)
ONSET_DELTA = 0.02        # librosa onset sensitivity (low = catch everything)


def run(cmd):
    subprocess.run(cmd, check=True, capture_output=True)


def clip_seconds(clip):
    r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(clip)],
                       check=True, capture_output=True, text=True)
    return float(r.stdout.strip())


def onset_grid(audio: Path, a: float, b: float, min_gap: float = MIN_GAP):
    import librosa
    y, sr = librosa.load(str(audio), sr=22050, mono=True)
    env = librosa.onset.onset_strength(y=y, sr=sr, hop_length=512)
    tt = librosa.times_like(env, sr=sr, hop_length=512)
    onsets = librosa.onset.onset_detect(onset_envelope=env, sr=sr, hop_length=512,
                                        backtrack=False, delta=ONSET_DELTA, units="time")
    pts = [(t, float(np.interp(t, tt, env))) for t in onsets if a <= t <= b]
    # merge under the perceptual floor, keeping the stronger onset
    kept = []
    for t, s in pts:
        if kept and t - kept[-1][0] < min_gap:
            if s > kept[-1][1]:
                kept[-1] = (t, s)
        else:
            kept.append((t, s))
    # quantize to frame indices relative to window start; dedupe
    frames = sorted({int(round((t - a) / FRAME)) for t, _ in kept if t - a >= 0})
    if not frames or frames[0] != 0:
        frames.insert(0, 0)
    strengths = {}
    for t, s in kept:
        strengths[int(round((t - a) / FRAME))] = s
    total_frames = int(round((b - a) / FRAME))
    folga = max(2, int(round(min_gap / FRAME)) if min_gap > MIN_GAP else 2)
    # sem pedaço curto no começo nem no fim
    frames = [f for f in frames if f == 0 or folga <= f <= total_frames - folga]
    bounds = frames + [total_frames]
    segs = [(bounds[i], bounds[i + 1]) for i in range(len(bounds) - 1)]
    thr = np.percentile(list(strengths.values()), 75) if strengths else 0
    return segs, strengths, thr


def shot_pool(files, shots):
    pool = []
    for f in files:
        info = shots.get(str(f))
        if info and info.get("accepted"):
            for s in info["accepted"]:
                if s["end"] - s["start"] >= 0.45:
                    pool.append((Path(f), s))
        else:
            pool.append((Path(f), None))   # unscanned: random offsets
    return pool


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--config", required=True, type=Path)
    ap.add_argument("--shot-map", type=Path, default=None,
                    help="shot_map.json from scan_shot_quality.py (optional)")
    args = ap.parse_args()
    job = json.loads(args.config.read_text(encoding="utf-8"))
    a, b = job["window"]
    cheio = job.get("formato", "cheio") == "cheio"      # "moldura" = janela quadrada em fundo preto
    alto, largo = (H, W) if cheio else (WIN, WIN)
    out_dir = Path(job["out_dir"])
    work = out_dir / "work_onset" / job["slug"]
    segdir = work / "segments"
    segdir.mkdir(parents=True, exist_ok=True)
    rng = random.Random(job["slug"] + "-onset-v2")

    shots = json.loads(args.shot_map.read_text()) if args.shot_map else {}

    segs, strengths, thr = onset_grid(Path(job["audio"]), a, b, float(job.get("corte_minimo", MIN_GAP)))
    print(f"{len(segs)} segments, avg {np.mean([ (e-s)*FRAME for s,e in segs]):.3f}s")

    pool = shot_pool(job["footage_files"], shots)
    if len(pool) < 4:
        raise SystemExit("pool too shallow for rapid cutting")
    em_ordem = bool(job.get("em_ordem"))                # segue a lista, para antes e depois
    if not em_ordem:
        rng.shuffle(pool)
    pi = 0
    tamanho = {str(f): clip_seconds(f) for f in job["footage_files"]}
    last_file = None
    timeline = []
    for i, (f0, f1) in enumerate(segs):
        dur = (f1 - f0) * FRAME
        # rotate pool; avoid same file back-to-back when possible
        for attempt in range(len(pool)):
            cand_file, cand_shot = pool[(pi + attempt) % len(pool)]
            if cand_file != last_file or len(pool) == 1:
                pi = (pi + attempt + 1) % len(pool)
                break
        if em_ordem:
            cand_file, cand_shot = pool[min(i, len(pool) - 1)]
        clip, shot = cand_file, cand_shot
        last_file = clip
        if shot:
            smax = max(shot["start"], shot["end"] - dur - 0.1)
            start = rng.uniform(shot["start"], smax) if smax > shot["start"] else shot["start"]
        else:
            # nunca passa do fim do clipe
            start = 0.0 if em_ordem else rng.uniform(0.0, max(0.0, tamanho[str(clip)] - dur - 0.1))
        accent = strengths.get(f0, 0) >= thr
        z = 1.1 if accent else 1.0
        zoom = (f"scale={round(largo * z / 2) * 2}:{round(alto * z / 2) * 2}:force_original_aspect_ratio=increase"
                f":flags=lanczos,crop={largo}:{alto}")
        vf = (f"{zoom},tpad=stop_mode=clone:stop_duration={dur + 0.5:.3f},"
              f"eq=contrast=1.07:saturation=1.12:brightness=0.004,fps={FPS},setsar=1")
        seg = segdir / f"seg_{i:03d}.mp4"
        run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error",
             "-ss", f"{start:.3f}", "-t", f"{dur + 0.5:.3f}", "-i", str(clip), "-an",
             "-vf", vf + ",setpts=PTS-STARTPTS", "-frames:v", str(f1 - f0),
             "-c:v", "libx264", "-preset", "veryfast", "-crf", "20",
             "-pix_fmt", "yuv420p", "-threads", "2", str(seg)])
        timeline.append({"i": i, "t": round(f0 * FRAME, 3), "dur": round(dur, 3),
                         "src": clip.name, "accent": bool(accent)})

    concat = work / "concat.txt"
    concat.write_text("".join(f"file '{(segdir / f'seg_{i:03d}.mp4').resolve()}'\n"
                              for i in range(len(segs))))
    silent = work / "silent.mp4"
    run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-f", "concat", "-safe", "0",
         "-i", str(concat), "-c:v", "libx264", "-preset", "veryfast", "-crf", "20",
         "-pix_fmt", "yuv420p", str(silent)])
    aud = work / "audio.wav"
    run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error",
         "-ss", f"{a:.3f}", "-t", f"{b - a:.3f}", "-i", job["audio"],
         "-af", f"afade=t=in:st=0:d=0.05,afade=t=out:st={b - a - 0.25:.3f}:d=0.25", str(aud)])

    draw = [] if cheio else [f"pad={W}:{H}:{WIN_X}:{WIN_Y}:color=black"]
    hook = job["hook_lines"]
    if cheio:
        # a linha 1 já está no primeiro quadro; a 2 cai na batida mais forte entre 0,8 e 1,3 s
        perto = [(v, f * FRAME) for f, v in strengths.items() if 0.8 <= f * FRAME <= 1.3]
        entra = max(perto)[1] if perto else 1.0
        fim = min(b - a, float(job.get("texto_ate", 3.5)))
        for i, l in enumerate(hook[:2]):
            tf = work / f"h{i}.txt"
            tf.write_text(l, encoding="utf-8")
            tam = min(104, int(1500 / max(len(l), 1)))
            draw.append(f"drawtext=fontfile='{FONT}':textfile='{tf.as_posix()}':fontsize={tam}:fontcolor={'white' if i == 0 else '0xFFD84D'}:"
                        f"borderw={max(6, tam // 9)}:bordercolor=0x160D28:x=(w-text_w)/2:y={400 + i * 130}:"
                        f"enable='between(t,{0 if i == 0 else entra:.3f},{fim:.3f})'")
    hs = 52
    first_y = (WIN_Y - len(hook) * (hs + 18)) // 2 + 40
    specs = [(l, hs, "white", first_y + i * (hs + 18)) for i, l in enumerate(hook)]
    cy = WIN_Y + WIN + 60
    artist = job.get("artist", "artist")
    specs.append((f"música | {artist} ~ {job['title']}", 30, "white@0.85", cy))
    if job.get("album_line"):
        specs.append((job["album_line"], 26, "white@0.55", cy + 48))
    if job.get("footage_credit"):
        specs.append((job["footage_credit"], 22, "white@0.40", cy + 92))
    if cheio:
        specs = []
    for ti, (line, size, color, y) in enumerate(specs):
        tf = work / f"t{ti}.txt"
        tf.write_text(line, encoding="utf-8")
        draw.append(f"drawtext=fontfile='{FONT}':textfile='{tf}':fontsize={size}:"
                    f"fontcolor={color}:x=(w-text_w)/2:y={y}")
    final = out_dir / f"{job['slug']}_1080x1920.mp4"
    run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-i", str(silent),
         "-i", str(aud), "-vf", ",".join(draw) or "null", "-map", "0:v:0", "-map", "1:a:0",
         "-c:v", "libx264", "-preset", "medium", "-crf", "19", "-pix_fmt", "yuv420p",
         "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", str(final)])
    run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-i", str(final),
         "-vf", "fps=2,scale=270:-1,tile=6x5", "-frames:v", "1",
         str(out_dir / f"{job['slug']}_contact.jpg")])
    (work / "timeline.json").write_text(json.dumps(timeline, indent=1))
    print(f"BUILT {final} ({len(segs)} cuts)")


if __name__ == "__main__":
    main()
