"""Desenha a interface de verdade (lida do Cliente.client.luau) em HTML, para conferir sem abrir o Studio.
Uso: python3 tela.py LUAU LARGURA ALTURA PASTA_DE_SAIDA   -> abertura.html, jogo.html, fim.html"""
import json, pathlib, subprocess, sys, tempfile
luau, w, h, saida = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), pathlib.Path(sys.argv[4])
R = pathlib.Path(__file__).resolve().parent.parent
ler = lambda p: (R / p).read_text(encoding="utf-8")
s = "--!nonstrict\n" + ler("testes/simulado.luau")
for n, p in [("KitVisual", "../meu-obby/KitVisual.luau"), ("Regras", "Regras.luau"), ("Config", "Config.luau"), ("Vale", "Vale.luau")]:
    s += f"\nMODULOS.{n}=(function()\n{ler(p)}\nend)()\n"
s += f"\nSERVIDOR=function()\n{ler('Jogo.server.luau')}\nend\nCLIENTE=function()\n{ler('Cliente.client.luau')}\nend\n"
s += f"workspace.CurrentCamera.ViewportSize={{X={w},Y={h}}}\n" + r'''
local function j(v)
 if type(v)=="table" then if #v>0 then local l={} for i=1,#v do table.insert(l,j(v[i])) end return "["..table.concat(l,",").."]" end
  if v.X then return "["..v.X..","..v.Y.."]" end return "null" end
 if type(v)=="string" then local t=v:gsub('"',"'") return '"'..t..'"' end return tostring(v) end
local function no(o) local l={'"c":"'..o.ClassName..'"'}
 for _,k in {"Name","Position","Size","AnchorPoint","BackgroundColor3","BackgroundTransparency","GroupTransparency","Text","Font","TextSize","TextColor3","TextXAlignment","Visible","Rotation","CornerRadius","Color","Thickness","Transparency","Scale"} do if o[k]~=nil and type(o[k])~="function" then table.insert(l,'"'..k..'":'..j(o[k])) end end
 local f={} for _,x in o:GetChildren() do table.insert(f,no(x)) end table.insert(l,'"f":['..table.concat(f,",").."]") return "{"..table.concat(l,",").."}" end
local function foto(nome,a) print("TELA\t"..nome.."\t["..no(a.PlayerGui.ValeTela)..","..no(a.PlayerGui.ValeCinema).."]") end
task.spawn(SERVIDOR) avancar(4) BANCO.j_1={vagalumes=5,melhor=140}
local a=entrarJogador(1) task.spawn(CLIENTE) avancar(1) foto("abertura",a)
a.PlayerGui.ValeCinema.Abertura.Entrar.Activated:Fire() avancar(20)
local lago=MODULOS.Vale.grupo(workspace.Vale,"lago")
local function ate(q) for i=1,#lago do if workspace.Vale:GetAttribute("Acesos")>=q then break end
 if lago[i].Material~="Neon" then a.Character.HumanoidRootPart.Position=lago[i].Position avancar(2.2) end end end
ate(24) avancar(0.5) foto("jogo",a) ate(46) avancar(7) foto("fim",a)
'''
with tempfile.TemporaryDirectory() as d:
    a = pathlib.Path(d) / "a.luau"; a.write_text(s, encoding="utf-8")
    r = subprocess.run([luau, str(a)], capture_output=True, text=True)
if r.returncode: sys.exit((r.stdout + r.stderr)[-1500:])
def carregar(d):
    try: return json.loads(d)
    except json.JSONDecodeError as e: sys.exit(f"JSON ruim perto de: {d[max(0, e.pos-80):e.pos+60]}")
cor = lambda c, t=0: "rgba(%d,%d,%d,%.2f)" % (*c, 1 - (t or 0))
def html(o):
    c = o["c"]
    dentro = "".join(html(x) for x in o["f"] if not x["c"].startswith("UI") and x["c"] != "BillboardGui")
    if c == "ScreenGui": return f'<div style="position:absolute;inset:0">{dentro}</div>'
    if o.get("Visible") is False: return ""
    p, t, (ax, ay) = o.get("Position", [0] * 4), o["Size"], o.get("AnchorPoint") or (0, 0)
    e = [f"left:calc({p[0]*100}% + {p[1]}px);top:calc({p[2]*100}% + {p[3]}px);width:calc({t[0]*100}% + {t[1]}px);height:calc({t[2]*100}% + {t[3]}px);transform-origin:{ax*100}% {ay*100}%"]
    esc = 1
    for u in o["f"]:
        if u["c"] == "UIScale": esc = u["Scale"]
        if u["c"] == "UICorner": e.append(f"border-radius:{u['CornerRadius'][1] if not u['CornerRadius'][0] else 999}px;overflow:hidden")
        if u["c"] == "UIStroke":
            k = cor(u["Color"], u.get("Transparency"))
            e.append(f"-webkit-text-stroke:{u['Thickness']*2}px {k};paint-order:stroke fill" if "Text" in o else f"box-shadow:0 0 0 {u['Thickness']}px {k}")
        if u["c"] == "UIGradient" and u.get("Color"): e.append(f"background:linear-gradient({cor(u['Color'][0])},{cor(u['Color'][1])})")
        elif u["c"] == "UIGradient": e.append("-webkit-mask:linear-gradient(90deg,transparent,rgba(0,0,0,%s) 25%%,rgba(0,0,0,%s) 75%%,transparent)" % ((0.6, 0.6) if o["Name"] == "Fundo" else (1, 1)))
    e.append(f"transform:translate({-ax*100}%,{-ay*100}%) scale({esc}) rotate({o.get('Rotation',0)}deg)")
    if o.get("GroupTransparency"): e.append(f"opacity:{1-o['GroupTransparency']}")
    if o.get("BackgroundColor3"): e.insert(0, "background:" + cor(o["BackgroundColor3"], o.get("BackgroundTransparency")))
    if "Text" in o:
        serifa = o["Font"] == "Merriweather"
        e.append(f"display:flex;align-items:center;white-space:pre;justify-content:{'flex-start' if o.get('TextXAlignment')=='Left' else 'center'};color:{cor(o['TextColor3'])};font:{700 if serifa or 'Bold' in o['Font'] else 500} {o['TextSize']/(1.257 if serifa else 1.2):.1f}px {'Merriweather' if serifa else 'Public Sans'}")
        dentro = o["Text"] + dentro
    return f'<div style="position:absolute;{";".join(e)}">{dentro}</div>'
saida.mkdir(parents=True, exist_ok=True)
for l in r.stdout.splitlines():
    if l.startswith("TELA"):
        _, nome, dados = l.split("\t")
        (saida / f"{nome}.html").write_text(f'<!doctype html><meta charset=utf-8><link rel=stylesheet href=fontes.css><style>body{{margin:0;width:{w}px;height:{h}px;overflow:hidden;position:relative;background:url({nome}.png) center/cover}}</style>' + "".join(map(html, carregar(dados))), encoding="utf-8")
        print(nome)
