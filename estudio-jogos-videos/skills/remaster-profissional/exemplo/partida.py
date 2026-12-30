"""Joga uma partida inteira em um Roblox simulado. Uso: python3 partida.py LUAU"""
import pathlib, subprocess, sys, tempfile
R = pathlib.Path(__file__).resolve().parent.parent
ler = lambda p: (R / p).read_text(encoding="utf-8")
s = "--!nonstrict\n" + ler("testes/simulado.luau")
for n, p in [("KitVisual", "../meu-obby/KitVisual.luau"), ("Regras", "Regras.luau"), ("Config", "Config.luau"), ("Vale", "Vale.luau")]:
    s += f"\nMODULOS.{n}=(function()\n{ler(p)}\nend)()\n"
s += f"\nSERVIDOR=function()\n{ler('Jogo.server.luau')}\nend\nCLIENTE=function()\n{ler('Cliente.client.luau')}\nend\n" + ler("testes/partida.luau")
with tempfile.TemporaryDirectory() as d:
    a = pathlib.Path(d) / "a.luau"; a.write_text(s, encoding="utf-8")
    r = subprocess.run([sys.argv[1], str(a)], capture_output=True, text=True)
print((r.stdout + r.stderr)[-3500:]); sys.exit(r.returncode)
