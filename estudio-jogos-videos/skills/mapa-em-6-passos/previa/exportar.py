"""Monta o vale fora do Roblox e exporta as peças. Uso: python3 exportar.py LUAU PASSO SAIDA"""
import pathlib, subprocess, sys, tempfile
luau, passo, saida = sys.argv[1:4]
R = pathlib.Path(__file__).resolve().parent.parent / "exemplo"
sim = r'''
local function v(x,y,z) return {X=x,Y=y,Z=z} end
Vector3={new=v} Vector2={new=function(x,y) return {x,y} end}
local cor cor=function(r,g,b) return {r,g,b,Lerp=function(a,o,t) return cor(a[1]+(o[1]-a[1])*t,a[2]+(o[2]-a[2])*t,a[3]+(o[3]-a[3])*t) end} end
Color3={fromRGB=cor} CFrame={new=function(x,y,z) return v(x,y,z) end}
Enum=setmetatable({},{__index=function() return setmetatable({},{__index=function(_,k) return k end}) end})
ColorSequence={new=function(c) return c end} NumberSequence={new=function(c) return c end} NumberRange={new=function(a,b) return {a,b} end}
Random={new=function(s) s=(s or 1)*7919+13 local r={} local function f() s=(s*48271)%2147483647 return s/2147483647 end for _=1,4 do f() end
 function r.NextNumber(_,a,b) return a+(b-a)*f() end function r.NextInteger(_,a,b) return math.floor(a+(b-a+1)*f()) end return r end}
Instance={new=function(cl) local o={ClassName=cl,filhos={}}
 function o.GetChildren(s) return table.clone(s.filhos) end
 function o.FindFirstChild(s,n) for _,f in s.filhos do if f.Name==n then return f end end end
 function o.FindFirstChildOfClass(s,n) for _,f in s.filhos do if f.ClassName==n then return f end end end
 function o.WaitForChild(s,n) return s:FindFirstChild(n) end
 function o.Destroy(s) s.Parent=nil end
 return setmetatable({},{__index=function(_,k) if k=="Parent" then return o._p end return o[k] end,
  __newindex=function(s,k,x) if k=="Parent" then if o._p then table.remove(o._p.filhos,table.find(o._p.filhos,s)) end o._p=x if x then table.insert(x.filhos,s) end else o[k]=x end end}) end}
workspace=Instance.new("Workspace") local T=Instance.new("Terrain") T.Name="Terrain" T.Parent=workspace workspace.Terrain=T
local TERRA={}
T.Clear=function() end T.SetMaterialColor=function() end
T.FillBlock=function(_,c,s,m) table.insert(TERRA,{"B",c.X,c.Y,c.Z,s.X,s.Y,s.Z,m}) end
T.FillBall=function(_,c,r,m) table.insert(TERRA,{"E",c.X,c.Y,c.Z,r,r,r,m}) end
T.FillCylinder=function(_,c,h,r,m) table.insert(TERRA,{"C",c.X,c.Y,c.Z,r,h,r,m}) end
local L=Instance.new("Lighting") local RS=Instance.new("ReplicatedStorage")
game={GetService=function(_,n) return n=="Lighting" and L or RS end}
local K=Instance.new("ModuleScript") K.Name="KitVisual" K.Parent=RS
'''
fim = r'''
Vale.montar(PASSO) local v=Vale.montar(PASSO) -- duas vezes: não pode duplicar
local n=0 for _,f in workspace.filhos do if f.Name=="Vale" then n+=1 end end assert(n==1,"vale duplicado")
for i,t in TERRA do if i>#TERRA/2 then print("TERRA\t"..table.concat(t,"\t")) end end
local luzes=0
local function andar(o,grupo)
 for _,p in o.filhos do
  if p.ClassName=="Part" or p.ClassName=="TrussPart" then
   local r=p.Orientation or {X=0,Y=0,Z=0} local forma=p.Shape or (p.ClassName=="TrussPart" and "Truss") or "Elipse"
   if p.Shape==nil and p.ClassName=="Part" and not p:FindFirstChildOfClass("SpecialMesh") then forma="Block" end
   assert(p.Anchored,"peca solta")
   print(table.concat({"PECA",p.Name,forma,p.Size.X,p.Size.Y,p.Size.Z,p.Position.X,p.Position.Y,p.Position.Z,p.Color[1],p.Color[2],p.Color[3],p.Material,r.X,r.Y,r.Z,p.Transparency or 0,grupo,p.CanCollide and 1 or 0},"\t"))
   if p:FindFirstChildOfClass("PointLight") then luzes+=1 end
  end andar(p,o==v and p.Name or grupo) end end
andar(v,"") print("LUZES\t"..luzes)
'''
kit = (R.parent.parent / "natureza-e-raios/KitVisual.luau").read_text(encoding="utf-8")
vale = (R / "Vale.luau").read_text(encoding="utf-8")
tudo = f"--!nonstrict\nlocal PASSO={passo}\n{sim}\nlocal KIT=(function()\n{kit}\nend)()\nlocal function require() return KIT end\nlocal Vale=(function()\n{vale}\nend)()\n{fim}"
with tempfile.TemporaryDirectory() as d:
    a = pathlib.Path(d) / "a.luau"; a.write_text(tudo, encoding="utf-8")
    r = subprocess.run([luau, str(a)], capture_output=True, text=True)
if r.returncode or "stacktrace" in r.stdout + r.stderr:
    sys.exit((r.stdout + r.stderr)[-1500:])
pathlib.Path(saida).write_text(r.stdout, encoding="utf-8")
L = r.stdout.splitlines()
print(f"passo {passo}: {sum(l.startswith('PECA') for l in L)} peças, {sum(l.startswith('TERRA') for l in L)} terrenos, {L[-1].split()[-1]} luzes")
