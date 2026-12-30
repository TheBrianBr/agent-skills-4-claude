"""Junta quadros do vídeo em uma imagem só, com o tempo escrito. Uso: python3 painel.py VIDEO SAIDA.jpg [INICIO FIM] [QUADROS=20]"""
import json, math, subprocess, sys
v, saida, *r = sys.argv[1:]
d = json.loads(subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height:format=duration", "-of", "json", v], capture_output=True, text=True, check=True).stdout)
dur = float(d["format"]["duration"]); w, h = d["streams"][0]["width"], d["streams"][0]["height"]
a, b = (float(r[0]), min(float(r[1]), dur)) if len(r) >= 2 else (0, dur)
if b <= a: sys.exit("O fim precisa vir depois do início.")
n = int(r[2] if len(r) > 2 else r[0] if len(r) == 1 else 20)
col = min(n, 7 if h > w else 4); lin = math.ceil(n / col); larg = 210 if h > w else 380; passo = (b - a) / n
f = f"fps={1/passo:.6f}:start_time=0:round=down:eof_action=pass,scale={larg}:-2,drawtext=text='%{{pts\\:hms\\:{a:.3f}}}':x=6:y=6:fontsize=18:fontcolor=white:box=1:boxcolor=black@0.6,tile={col}x{lin}:padding=4"
x = subprocess.run(["ffmpeg", "-v", "error", "-nostdin", "-ss", str(a), "-t", str(b - a), "-i", v, "-vf", f, "-frames:v", "1", "-q:v", "3", "-y", saida], capture_output=True, text=True)
sys.exit(x.stderr[-400:]) if x.returncode else print(f"{saida}: {n} quadros de {a:.1f}s a {b:.1f}s, um a cada {passo:.2f}s")
