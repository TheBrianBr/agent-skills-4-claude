local mapa=workspace:FindFirstChild("Obby") local cp=function(n) return mapa:FindFirstChild("Checkpoint"..n) end
local function ok(c,m) if not c then error("FALHOU: "..m) end print("ok  "..m) end
-- pulos possíveis
local base={} for _,p in mapa.filhos do if p.Name=="Plataforma" or p.Name=="Chao" or p.ClassName=="SpawnLocation" then table.insert(base,p) end end
table.sort(base,function(a,b) return a.Position.Z<b.Position.Z end)
local mv,ms,mx=0,0,math.huge for i=2,#base do local a,b=base[i-1],base[i]
 mv=math.max(mv,(b.Position.Z-b.Size.Z/2)-(a.Position.Z+a.Size.Z/2)) ms=math.max(ms,b.Position.Y-a.Position.Y)
 mx=math.min(mx,(a.Size.X+b.Size.X)/2-math.abs(a.Position.X-b.Position.X)) end
print("maior vao",mv,"maior subida",ms,"sobreposicao lateral minima",mx,"pecas",#mapa.filhos)
ok(mv<=7 and ms<=4 and mx>=2,"todos os pulos sao possiveis") ok(cp(21)~=nil and cp(22)==nil,"20 fases e chegada")
local function toca(j,n) cp(n).Touched:Fire(j.Character:FindFirstChild("HumanoidRootPart")) end
local a=entrar(1) avancar(1)
ok(a.leaderstats.Fase.Value==1 and a.PlayerGui.ObbyTela.Texto.Text=="Escola | Fase 1 de 20 | Estrelas 0 de 4","jogador novo comeca na fase 1")
toca(a,5) ok(a.leaderstats.Fase.Value==1,"nao deixa pular fases") toca(a,2) toca(a,3) toca(a,2)
ok(a.leaderstats.Fase.Value==3 and a.RespawnLocation==cp(3),"checkpoint avanca e nao volta")
sair(a) avancar(1) ok(BANCO.j_1.etapa==3,"salva ao sair")
a=entrar(1) avancar(1) ok(a.leaderstats.Fase.Value==3 and a.RespawnLocation==cp(3) and a.cargas>=1,"continua de onde parou")
ok(a.PlayerGui:FindFirstChild("ObbyTela")~=nil,"tela volta depois de renascer")
a.Character.HumanoidRootPart.Position=Vector3.new(0,-500,0) avancar(1) ok(a.Character.Humanoid.Health==0,"cair elimina")
toca(a,4) ok(a.leaderstats.Fase.Value==3,"personagem eliminado nao avanca") a:LoadCharacterAsync()
for _,p in mapa.filhos do if p.Name=="Lava" then p.Touched:Fire(a.Character.HumanoidRootPart) break end end ok(a.Character.Humanoid.Health==0,"lava elimina") a:LoadCharacterAsync()
for n=4,21 do toca(a,n) end avancar(3) ok(a.leaderstats["Vitórias"].Value==1 and a.leaderstats.Fase.Value==1 and BANCO.j_1.vitorias==1,"vitoria conta e recomeca")
sair(a) FALHAR=true a=entrar(1) avancar(10) ok(a.leaderstats.Fase.Value==1,"joga mesmo com salvamento fora do ar") toca(a,2) FALHAR=false sair(a) avancar(1)
ok(BANCO.j_1.vitorias==1,"falha ao carregar nao apaga progresso")
BANCO.j_9={etapa=999,vitorias=-4} local b=entrar(9) avancar(1) ok(b.leaderstats.Fase.Value==20 and b.leaderstats["Vitórias"].Value==0,"dados estranhos sao corrigidos")
local d=entrar(7) avancar(1) toca(d,2) encerrar() avancar(1) ok(BANCO.j_7.etapa==2,"salva ao fechar o servidor")

local function estrela(n) local i=0 for _,p in mapa.filhos do if p.Name=="Estrela" then i+=1 if i==n then return p end end end end
for _,p in mapa.filhos do if p.Name=="Ilha" then local achou=false for _,q in base do
 if q.Position.Y==p.Position.Y and math.abs(q.Position.Z-p.Position.Z)<=1 and math.abs(q.Position.X-p.Position.X)-(q.Size.X+p.Size.X)/2<=7 then achou=true end end ok(achou,"ilha da estrela alcancavel") end end
local e=entrar(20) avancar(1) estrela(2).Touched:Fire(e.Character.HumanoidRootPart) estrela(2).Touched:Fire(e.Character.HumanoidRootPart)
ok(e.leaderstats.Estrelas.Value==1,"estrela conta uma vez") sair(e) avancar(1) e=entrar(20) avancar(1) ok(e.leaderstats.Estrelas.Value==1,"estrela fica salva")
sair(e) FALHAR=true e=entrar(20) avancar(10) estrela(4).Touched:Fire(e.Character.HumanoidRootPart) FALHAR=false sair(e) avancar(1) ok(#BANCO.j_20.estrelas==2,"estrelas antigas e novas se somam")
for _,p in mapa.filhos do if p.Name=="Enfeite" then ok2=math.abs(p.Position.X)-p.Size.X/2>16 if not ok2 then error("enfeite no caminho") end end end print("ok  enfeites fora do caminho")
for _,p in mapa.filhos do print(string.format("PECA %s %s %g %g %g %g %g %g %d %d %d %s",p.Name,tostring(p.Shape or "Block"),p.Size.X,p.Size.Y,p.Size.Z,p.Position.X,p.Position.Y,p.Position.Z,p.Color[1],p.Color[2],p.Color[3],tostring(p.Material))) end
