--!nonstrict
--[[
VISUAL DO OBBY (lado do jogador)
Céu, luz e clima próprios de cada mundo, estrelas flutuando e poeira ao cair.
Já vem dentro do MEU-OBBY.rbxlx. Sem ele, o jogo funciona igual, só com um céu único.
Lugar: StarterPlayer > StarterPlayerScripts > LocalScript
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local jogador = Players.LocalPlayer
local rgb = Color3.fromRGB

-- A ordem é a mesma do script principal: Escola, Doces, Vulcão, Espaço, Gelo.
-- "ar" são as partículas que flutuam em volta do jogador.
local CLIMAS = {
	{ -- manhã clara
		hora = 9.5, brilho = 2.8, sombra = rgb(110, 115, 140), fora = rgb(140, 150, 180),
		nevoa = rgb(195, 225, 255), horizonte = rgb(255, 225, 180), densidade = 0.26, bruma = 1.2, tom = rgb(255, 252, 244),
		ar = { cor = rgb(255, 240, 190), quantidade = 4, tamanho = 0.12, subida = 0.3 },
	},
	{ -- fim de tarde cor-de-rosa
		hora = 16.8, brilho = 2.6, sombra = rgb(140, 105, 140), fora = rgb(180, 140, 175),
		nevoa = rgb(255, 205, 232), horizonte = rgb(255, 165, 205), densidade = 0.33, bruma = 1.8, tom = rgb(255, 244, 250),
		ar = { cor = rgb(255, 170, 215), quantidade = 8, tamanho = 0.2, subida = -0.6 },
	},
	{ -- pôr do sol com cinzas
		hora = 17.9, brilho = 2, sombra = rgb(115, 70, 70), fora = rgb(150, 85, 75),
		nevoa = rgb(130, 65, 55), horizonte = rgb(255, 100, 45), densidade = 0.4, bruma = 2.6, tom = rgb(255, 236, 222),
		ar = { cor = rgb(255, 130, 50), quantidade = 16, tamanho = 0.18, subida = 2.5 },
	},
	{ -- noite estrelada
		hora = 23.9, brilho = 1.6, sombra = rgb(95, 85, 150), fora = rgb(115, 105, 185),
		nevoa = rgb(75, 60, 135), horizonte = rgb(105, 75, 190), densidade = 0.2, bruma = 0.4, tom = rgb(244, 242, 255),
		ar = { cor = rgb(150, 235, 255), quantidade = 8, tamanho = 0.14, subida = 0.2 },
	},
	{ -- manhã fria; a neve vem do script principal
		hora = 8.2, brilho = 2.7, sombra = rgb(110, 130, 165), fora = rgb(150, 175, 210),
		nevoa = rgb(210, 235, 255), horizonte = rgb(180, 215, 255), densidade = 0.36, bruma = 2, tom = rgb(240, 248, 255),
		ar = nil,
	},
}

local mapa = workspace:WaitForChild("Obby")
local atmosfera = Lighting:WaitForChild("Atmosphere")
local correcao = Lighting:WaitForChild("ColorCorrection")

---------------------------------------------------------------- partículas em volta da câmera
local ar = Instance.new("Part")
ar.Name = "Ar"
ar.Size = Vector3.new(70, 36, 70)
ar.Transparency = 1
ar.Anchored = true
ar.CanCollide = false
ar.CanTouch = false
ar.CanQuery = false
local flutuante = Instance.new("ParticleEmitter")
flutuante.Enabled = false
flutuante.Lifetime = NumberRange.new(4, 7)
flutuante.Speed = NumberRange.new(0.2, 0.8)
flutuante.SpreadAngle = Vector2.new(180, 180)
flutuante.LightEmission = 0.7
flutuante.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.2, 0.2),
	NumberSequenceKeypoint.new(0.8, 0.2),
	NumberSequenceKeypoint.new(1, 1),
})
flutuante.Parent = ar
ar.Parent = workspace

---------------------------------------------------------------- troca de clima
local function mudarClima(numero, segundos)
	local c = CLIMAS[numero]
	if not c then
		return
	end
	local jeito = TweenInfo.new(segundos, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	TweenService:Create(Lighting, jeito, { ClockTime = c.hora, Brightness = c.brilho, Ambient = c.sombra, OutdoorAmbient = c.fora }):Play()
	TweenService:Create(atmosfera, jeito, { Color = c.nevoa, Decay = c.horizonte, Density = c.densidade, Haze = c.bruma }):Play()
	TweenService:Create(correcao, jeito, { TintColor = c.tom }):Play()
	flutuante.Enabled = c.ar ~= nil
	if c.ar then
		flutuante.Color = ColorSequence.new(c.ar.cor)
		flutuante.Rate = c.ar.quantidade
		flutuante.Size = NumberSequence.new(c.ar.tamanho)
		flutuante.Acceleration = Vector3.new(0, c.ar.subida, 0)
	end
end

local climaAtual = nil
local function conferirClima()
	local numero = jogador:GetAttribute("Tema")
	if numero and numero ~= climaAtual then
		local segundos = if climaAtual then 2.5 else 0.1
		climaAtual = numero
		mudarClima(numero, segundos)
	end
end
jogador:GetAttributeChangedSignal("Tema"):Connect(conferirClima)
conferirClima()

---------------------------------------------------------------- poeira ao cair no chão
local function prepararPersonagem(personagem)
	local humanoide = personagem:WaitForChild("Humanoid", 10)
	local raiz = personagem:WaitForChild("HumanoidRootPart", 10)
	if not humanoide or not raiz then
		return
	end
	local pes = Instance.new("Attachment")
	pes.Name = "Pes"
	pes.Position = Vector3.new(0, -2.8, 0)
	pes.Parent = raiz
	local poeira = Instance.new("ParticleEmitter")
	poeira.Enabled = false
	poeira.Color = ColorSequence.new(rgb(255, 255, 255))
	poeira.Lifetime = NumberRange.new(0.25, 0.45)
	poeira.Speed = NumberRange.new(4, 7)
	poeira.SpreadAngle = Vector2.new(85, 85)
	poeira.Drag = 6
	poeira.Size = NumberSequence.new(0.7, 0)
	poeira.Transparency = NumberSequence.new(0.35, 1)
	poeira.Parent = pes
	humanoide.StateChanged:Connect(function(_, estado)
		if estado == Enum.HumanoidStateType.Landed then
			poeira:Emit(8)
		end
	end)
end
jogador.CharacterAdded:Connect(prepararPersonagem)
if jogador.Character then
	task.spawn(prepararPersonagem, jogador.Character)
end

---------------------------------------------------------------- movimento suave
local simbolos = {}
local lavas = {}
local function registrar(peca)
	if peca.Name == "Estrela" then
		local simbolo = peca:WaitForChild("Simbolo", 10)
		if simbolo then
			table.insert(simbolos, simbolo)
		end
	elseif peca.Name == "Lava" then
		table.insert(lavas, peca)
	end
end
mapa.ChildAdded:Connect(registrar)
for _, peca in mapa:GetChildren() do
	task.spawn(registrar, peca)
end

local LAVA_ESCURA, LAVA_CLARA = rgb(235, 40, 30), rgb(255, 95, 40)
RunService.PreRender:Connect(function()
	local camera = workspace.CurrentCamera
	if camera then
		ar.CFrame = CFrame.new(camera.CFrame.Position + camera.CFrame.LookVector * 25)
	end
	if GuiService.ReducedMotionEnabled then
		return
	end
	local t = os.clock()
	for i, simbolo in simbolos do
		simbolo.StudsOffset = Vector3.new(0, math.sin(t * 2 + i) * 0.35, 0)
	end
	local cor = LAVA_ESCURA:Lerp(LAVA_CLARA, (math.sin(t * 2.5) + 1) / 2) -- pulsa devagar, sem piscar
	for _, lava in lavas do
		lava.Color = cor
	end
end)
