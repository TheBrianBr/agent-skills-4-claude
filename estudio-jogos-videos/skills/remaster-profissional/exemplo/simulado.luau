-- Roblox de mentira, só com o que o jogo usa. O tempo só anda com avancar(segundos).
local sinais = {}
local function sinal()
	local l = {}
	local s = {}
	function s:Connect(f) table.insert(l, { f = f }) return { Disconnect = function() end } end
	function s:Once(f) table.insert(l, { f = f, uma = true }) end
	function s:Wait() table.insert(l, { co = coroutine.running(), uma = true }) return coroutine.yield() end
	function s:Fire(...)
		local agoraL = table.clone(l)
		for i = #l, 1, -1 do if l[i].uma then table.remove(l, i) end end
		for _, c in agoraL do task.spawn(c.co or c.f, ...) end
	end
	return s
end
local MV = {}
local function v3(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, MV) end
MV.__index = function(a, k) if k == "Magnitude" then return math.sqrt(a.X ^ 2 + a.Y ^ 2 + a.Z ^ 2) end error("Vector3." .. tostring(k)) end
MV.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
MV.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
MV.__mul = function(a, b) if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end return v3(a * b.X, a * b.Y, a * b.Z) end
Vector3 = { new = v3 }
Vector2 = { new = function(x, y) return { X = x, Y = y } end }
UDim = { new = function(a, b) return { a, b } end }
UDim2 = { new = function(a, b, c, d) return { a, b, c, d } end, fromOffset = function(a, b) return { 0, a, 0, b } end, fromScale = function(a, b) return { a, 0, b, 0 } end }
local MC = {}
local function cf(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, MC) end
MC.__add = function(a, b) return cf(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
CFrame = { new = cf, lookAt = function(a) return cf(a.X, a.Y, a.Z) end }
local cor
cor = function(r, g, b) return { r, g, b, Lerp = function(a, o, t) return cor(a[1] + (o[1] - a[1]) * t, a[2] + (o[2] - a[2]) * t, a[3] + (o[3] - a[3]) * t) end } end
Color3 = { fromRGB = cor, new = cor }
ColorSequence = { new = function(a, b) return { a, b } end }
NumberSequence, NumberRange, TweenInfo = ColorSequence, ColorSequence, { new = function(s) return { s = s } end }
NumberSequenceKeypoint = ColorSequence
Enum = setmetatable({}, { __index = function() return setmetatable({}, { __index = function(_, k) return k end }) end })
Random = { new = function(s)
	s = (s or 1) * 7919 + 13
	local r = {}
	local function f() s = (s * 48271) % 2147483647 return s / 2147483647 end
	function r.NextNumber(_, a, b) return a + (b - a) * f() end
	function r.NextInteger(_, a, b) return math.floor(a + (b - a + 1) * f()) end
	return r
end }
local agora, fila = 0, {}
os = { clock = function() return agora end }
task = {
	spawn = function(f, ...)
		local co = if type(f) == "thread" then f else coroutine.create(f)
		local ok, e = coroutine.resume(co, ...)
		if not ok then print(debug.traceback(co, e)) error("falhou") end
	end,
	wait = function(s) table.insert(fila, { t = agora + math.max(s or 0, 0.015), co = coroutine.running() }) coroutine.yield() return s end,
}
task.delay = function(s, f, ...) local a = { ... } task.spawn(function() task.wait(s) f(table.unpack(a)) end) end
local quadro
function avancar(s)
	local fim = agora + s
	while true do
		local m, mi
		for i, x in fila do if x.t <= fim and (not m or x.t < m.t) then m, mi = x, i end end
		if not m then break end
		table.remove(fila, mi)
		agora = math.max(agora, m.t)
		task.spawn(m.co)
	end
	agora = fim
	if quadro then quadro:Fire(0.05) end
end
VIVOS, SONS, REMOTO = 0, 0, nil
Instance = { new = function(cl)
	local filhos, props, atr, mud = {}, { ClassName = cl, Name = cl }, {}, {}
	local o = { filhos = filhos }
	if cl == "Part" or cl == "TrussPart" or cl == "SpawnLocation" then props.Position = v3() props.Transparency = 0 end
	if cl == "CanvasGroup" then props.GroupTransparency = 0 end
	if cl == "UIScale" then props.Scale = 1 end
	for _, n in { "Touched", "Activated", "Ended", "OnClientEvent", "CharacterAdded" } do props[n] = sinal() end
	local function mudou(k) mud[k] = mud[k] or sinal() return mud[k] end
	function o.GetPropertyChangedSignal(_, k) return mudou("p" .. k) end
	function o.GetAttributeChangedSignal(_, k) return mudou("a" .. k) end
	function o.SetAttribute(_, k, v) if atr[k] ~= v then atr[k] = v if mud["a" .. k] then mud["a" .. k]:Fire() end end end
	function o.GetAttribute(_, k) return atr[k] end
	function o.GetChildren() return table.clone(filhos) end
	function o.GetDescendants() local l = {} local function a(x) for _, f in x.filhos do table.insert(l, f) a(f) end end a(o) return l end
	function o.FindFirstChild(_, n) for _, f in filhos do if f.Name == n then return f end end return nil end
	function o.WaitForChild(_, n) local f = o:FindFirstChild(n) if not f and cl ~= "Model" then error("nunca aparece: " .. n) end return f end
	function o.FindFirstChildOfClass(_, n) for _, f in filhos do if f.ClassName == n then return f end end return nil end
	function o.IsA(_, n) return cl == n or (n == "BasePart" and (cl == "Part" or cl == "TrussPart" or cl == "SpawnLocation")) end
	function o.Destroy(s) s.Parent = nil end
	function o.Play() SONS += 1 end
	function o.Emit() end
	function o.FireAllClients(_, ...) o.OnClientEvent:Fire(...) end
	function o.FireClient(_, j, ...) o.OnClientEvent:Fire(...) end
	return setmetatable(o, {
		__index = function(_, k)
			if props[k] ~= nil then return props[k] end
			if k == "CFrame" and props.Position then return cf(props.Position.X, props.Position.Y, props.Position.Z) end
			return o:FindFirstChild(k)
		end,
		__newindex = function(s, k, v)
			if k == "Parent" then
				if props.Parent then table.remove(props.Parent.filhos, table.find(props.Parent.filhos, s)) end
				if v then table.insert(v.filhos, s) end
			elseif k == "Text" and type(v) ~= "string" then error("texto inválido") end
			props[k] = v
			if mud["p" .. k] then mud["p" .. k]:Fire() end
		end,
	})
end }
workspace = Instance.new("Workspace")
workspace.CurrentCamera = Instance.new("Camera")
workspace.CurrentCamera.ViewportSize = { X = 844, Y = 390 }
workspace.CurrentCamera.CFrame = cf(0, 0, 0)
rawset(workspace, "BulkMoveTo", function(_, a, b) assert(#a == #b, "lista de movimento torta") end)
local T = Instance.new("Terrain")
T.Name = "Terrain"
T.Parent = workspace
for _, n in { "Clear", "SetMaterialColor", "FillBlock", "FillBall", "FillCylinder" } do rawset(T, n, function() end) end
local S = {}
for _, n in { "Lighting", "ReplicatedStorage" } do S[n] = Instance.new(n) end
BANCO, FALHAR = {}, false
S.DataStoreService = { GetDataStore = function() return {
	GetAsync = function(_, k) if FALHAR then error("fora do ar") end return BANCO[k] end,
	UpdateAsync = function(_, k, f) if FALHAR then error("fora do ar") end BANCO[k] = f(BANCO[k]) return BANCO[k] end,
} end }
S.TweenService = { Create = function(_, o, _, alvo) return { Play = function() for k, v in alvo do assert(o[k] ~= nil or o.ClassName == "Lighting" or o.ClassName == "Atmosphere" or o.ClassName == "ColorCorrectionEffect" or k == "CFrame", o.ClassName .. "." .. k) o[k] = v end end } end }
S.GuiService = { ReducedMotionEnabled = false }
S.UserInputService = { PreferredInput = "Touch" }
quadro = sinal()
S.RunService = { Heartbeat = quadro }
local lista = {}
S.Players = { PlayerAdded = sinal(), PlayerRemoving = sinal(), GetPlayers = function() return table.clone(lista) end }
warn = function() AVISOS = (AVISOS or 0) + 1 end
local fechar
game = { GetService = function(_, n) return assert(S[n], n) end, BindToClose = function(_, f) fechar = f end }
function encerrar() task.spawn(fechar) end
function boneco(j)
	local c = Instance.new("Model")
	for _, n in { "HumanoidRootPart", "RightHand" } do local p = Instance.new("Part") p.Name = n p.Size = v3(1, 1, 1) p.Position = v3(0, 200, 0) p.Parent = c end
	local h = Instance.new("Humanoid") h.Health = 100 h.Parent = c
	c.Parent = workspace
	j.Character = c
	j.CharacterAdded:Fire(c)
end
function entrarJogador(id)
	local j = Instance.new("Player")
	j.UserId = id
	Instance.new("PlayerGui").Parent = j
	table.insert(lista, j)
	S.Players.LocalPlayer = S.Players.LocalPlayer or j
	S.Players.PlayerAdded:Fire(j)
	boneco(j)
	return j
end
function sair(j) S.Players.PlayerRemoving:Fire(j) table.remove(lista, table.find(lista, j)) end
MODULOS = {}
for _, n in { "KitVisual", "Vale", "Regras", "Config" } do local m = Instance.new("ModuleScript") m.Name = n m.Parent = S.ReplicatedStorage end
function require(m) return MODULOS[m.Name] end
