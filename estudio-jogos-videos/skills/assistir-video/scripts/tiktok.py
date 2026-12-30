"""Lê autor, legenda, números e falas de um vídeo público do TikTok, sem baixar o vídeo. Uso: python3 tiktok.py LINK"""
import html, json, re, subprocess, sys
from urllib.parse import urlparse
def baixar(u):
    p = urlparse(u); h = p.hostname or ""
    if p.scheme != "https" or not any(h == d or h.endswith("." + d) for d in ("tiktok.com", "tiktokcdn-us.com", "tiktokcdn.com")): sys.exit(f"Endereço que não é do TikTok: {h}")
    r = subprocess.run(["curl", "-sSL", "--compressed", "--max-time", "30", "-A", "Mozilla/5.0", "-e", "https://www.tiktok.com/", "-w", "\n%{http_code}", "--", u], capture_output=True, text=True)
    corpo, _, cod = r.stdout.rpartition("\n")
    return corpo if cod == "200" else sys.exit(f"{h} não abriu ({cod or r.stderr.strip()}). Na nuvem, o endereço pode precisar ser liberado na rede.")
m = re.search(r'<script id="__UNIVERSAL_DATA_FOR_REHYDRATION__"[^>]*>(.*?)</script>', baixar(sys.argv[1]), re.S)
i = (json.loads(m[1])["__DEFAULT_SCOPE__"].get("webapp.video-detail", {}).get("itemInfo", {}).get("itemStruct") if m else None) or sys.exit("O TikTok não mostrou os dados (vídeo privado, removido ou bloqueio).")
v = i.get("video", {}); print("autor: @" + i["author"]["uniqueId"], "| duração:", v.get("duration"), "s"); print("legenda:", html.unescape(i.get("desc", "")))
s = i.get("stats", {}); print("números:", {k: s.get(k) for k in ("playCount", "diggCount", "commentCount", "shareCount")})
l = v.get("subtitleInfos") or sys.exit("Sem falas transcritas.")
l = next((x for x in l if x.get("LanguageCodeName", "").startswith("por")), l[0])
print("falas (automáticas, podem ter erro):")
for a, f in re.findall(r"(\d\d:\d\d:\d\d)\.\d+ --> [^\n]+\n(.+)", baixar(l["Url"])): print(a[3:], f)
