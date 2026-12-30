local pecas, prontos = {}, {}
local function sinal() local l={} return {Connect=function(_,f) table.insert(l,f) end, Once=function(_,f) table.insert(l,f) end, Fire=function(_,...) for _,f in l do task.spawn(f,...) end end} end
local V={} V.__index=function(s,k) return rawget(s,k) end
Vector3={new=function(x,y,z) return {X=x,Y=y,Z=z} end} Vector2={new=function() return {} end} UDim={new=function() return {} end} UDim2={new=function(a,b,c,d) return {xs=a,xo=b,ys=c,yo=d} end}
ColorSequence={new=function(c) return c end} TweenInfo={new=function() return {} end}
local cor cor=function(r,g,b) return {r,g,b,Lerp=function(a,o,t) return cor(a[1]+(o[1]-a[1])*t,a[2]+(o[2]-a[2])*t,a[3]+(o[3]-a[3])*t) end} end
Color3={new=function(r,g,b) return cor((r or 0)*255,(g or 0)*255,(b or 0)*255) end,fromRGB=function(r,g,b) return cor(r,g,b) end,fromHSV=function() return {} end}
CFrame={lookAt=function(a,b) return {de=a,para=b} end}
Enum=setmetatable({},{__index=function() return setmetatable({},{__index=function(_,k) return k end}) end})
Random={new=function() return {NextNumber=function(_,a,b) return a+(b-a)*math.random() end} end}
PhysicalProperties={new=function(_,f) return {atrito=f} end} NumberRange={new=function() return {} end} NumberSequence=NumberRange TOQUES=0
local agora, fila = 0, {}
task={spawn=function(f,...) local co=type(f)=="thread" and f or coroutine.create(f) local ok,e=coroutine.resume(co,...) if not ok then error(debug.traceback(co,e)) end end,
 delay=function(s,f) task.spawn(function() task.wait(s) f() end) end,
 wait=function(s) table.insert(fila,{t=agora+(s or 0),co=coroutine.running()}) coroutine.yield() return s end}
function avancar(s) local fim=agora+s while true do local m,mi for i,x in fila do if x.t<=fim and (not m or x.t<m.t) then m,mi=x,i end end if not m then break end table.remove(fila,mi) agora=math.max(agora,m.t) task.spawn(m.co) end agora=fim end
Instance={new=function(cl)
 local o={ClassName=cl,filhos={},Touched=sinal()} local m={} local atr={} function o.SetAttribute(_,k,v) atr[k]=v end function o.GetAttribute(_,k) return atr[k] end
 m.__index=function(_,k) if k=="Parent" then return rawget(o,"_p") end for _,f in o.filhos do if f.Name==k then return f end end return nil end
 m.__newindex=function(s,k,v) if k=="Parent" then if rawget(o,"_p")~=v then rawset(o,"_p",v) if v then table.insert(v.filhos,s) end end else rawset(s,k,v) end end
 function o.GetChildren(s) return table.clone(s.filhos) end function o.Destroy(s) local p=rawget(o,"_p") if p then table.remove(p.filhos,table.find(p.filhos,s)) end rawset(o,"_p",nil) end
 function o.GetDescendants(s) local l={} local function v(x) for _,f in x.filhos do table.insert(l,f) v(f) end end v(s) return l end
 function o.FindFirstChild(s,n) for _,f in s.filhos do if f.Name==n then return f end end end
 o.WaitForChild=o.FindFirstChild
 if cl=="Sound" then function o.Play(s) TOQUES+=1 ULTIMO=s end end
 function o.FindFirstChildOfClass(s,c) for _,f in s.filhos do if f.ClassName==c then return f end end end
 return setmetatable(o,m) end}
workspace=Instance.new("Workspace")
local lista={} local P={PlayerAdded=sinal(),PlayerRemoving=sinal()}
function P.GetPlayers() return lista end
function P.GetPlayerFromCharacter(_,c) for _,j in lista do if j.Character==c then return j end end end
BANCO={} FALHAR=false
local DS={GetDataStore=function() return {GetAsync=function(_,k) if FALHAR then error("fora do ar") end return BANCO[k] end,
 UpdateAsync=function(_,k,f) if FALHAR then error("fora do ar") end local n=f(BANCO[k]) if n~=nil then BANCO[k]=n end end} end}
LUZ=Instance.new("Lighting") local bloomDoLugar=Instance.new("BloomEffect") bloomDoLugar.Parent=LUZ
local TW={Create=function(_,o,_,v) return {Play=function() for k,x in v do o[k]=x end end} end}
local fechar
game={GetService=function(_,n) return n=="Players" and P or n=="Lighting" and LUZ or n=="TweenService" and TW or DS end,BindToClose=function(_,f) fechar=f end}
warn=function() end
function entrar(id) local j=Instance.new("Player") j.UserId=id j.CharacterAdded=sinal() j.cargas=0
 local g=Instance.new("PlayerGui") g.Name="PlayerGui" g.Parent=j
 function j.LoadCharacterAsync(s) s.cargas+=1 g.filhos={} local c=Instance.new("Model") c.Name="C"
  local h=Instance.new("Humanoid") h.Name="Humanoid" h.Health=100 h.Died=sinal() h.Parent=c local r=Instance.new("Part") r.Name="HumanoidRootPart" r.Position=s.RespawnLocation.Position r.Parent=c
  s.Character=c s.CharacterAdded:Fire(c) end
 j.Parent=workspace table.insert(lista,j) P.PlayerAdded:Fire(j) if not j.Character then j:LoadCharacterAsync() end return j end
function sair(j) P.PlayerRemoving:Fire(j) j.Parent=nil table.remove(lista,table.find(lista,j)) end
function encerrar() task.spawn(fechar) end

