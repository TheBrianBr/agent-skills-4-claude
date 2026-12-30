--!nonstrict
--[[
OBBY DOS 4 MUNDOS
Escola, Doces, Vulcão e Espaço, 4 estrelas escondidas e uma fase final no gelo: 21 fases

COMO USAR
1. No Roblox Studio, crie um lugar "Baseplate" e apague a peça Baseplate e o SpawnLocation.
2. No Explorer, clique em ServerScriptService > + > Script (não use LocalScript).
3. Apague o que estiver escrito e cole todo o conteúdo de 1-COLE-NO-ROBLOX.txt.
4. Para o salvamento funcionar no Studio: publique o lugar e ative
   Game Settings > Security > Enable Studio Access to API Services.
]]

local CONFIG = {
	fases = 20, -- fases dos 4 mundos; a fase de gelo vem depois delas
	vao = 6, -- distância entre plataformas (máximo seguro: 7)
	subida = 3, -- altura de cada degrau (máximo seguro: 4)
	semente = 2026, -- troque para mudar o mapa
	salvarACada = 120, -- segundos
	nomeDoSalvamento = "Obby4MundosV1",
}

-- Sons enviados para a sua conta: troque o 0 pelo número do áudio no Roblox.
-- Enquanto for 0, o jogo toca uma melodia com um som que já vem no Roblox, e fica sem música.
local SONS = {
	fase = 0, -- fase-concluida.ogg
	mundo = 0, -- mundo-novo.ogg
	estrela = 0, -- estrela.ogg
	vitoria = 0, -- vitoria.ogg
	queda = 0, -- derrota.ogg
	musica = { 0, 0, 0, 0, 0 }, -- mundo-1-escola, mundo-2-doces, mundo-3-vulcao, mundo-4-espaco, mundo-5-gelo
}
local MELODIAS = { -- altura de cada nota da melodia reserva
	fase = { 1 },
	mundo = { 1, 1.25, 1.5 },
	estrela = { 1.2, 1.5, 1.8, 2.4 },
	vitoria = { 1, 1.25, 1.5, 2, 1.5, 2 },
	queda = { 0.9, 0.75, 0.6 },
}

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Kit = require(game:GetService("ReplicatedStorage"):WaitForChild("KitVisual")) -- KIT: o montar.sh troca esta linha na versão de colar

local rng = Random.new(CONFIG.semente)
local rngVisual = Random.new(CONFIG.semente + 1) -- separado, para a decoração não mudar os pulos
local mapa = Instance.new("Folder")
mapa.Name = "Obby"
mapa.Parent = workspace

local MUNDOS = {
	{ nome = "Escola", cores = { Color3.fromRGB(255, 214, 90), Color3.fromRGB(90, 160, 255) }, material = Enum.Material.WoodPlanks },
	{ nome = "Doces", cores = { Color3.fromRGB(255, 150, 205), Color3.fromRGB(150, 240, 215) }, material = Enum.Material.SmoothPlastic },
	{ nome = "Vulcão", cores = { Color3.fromRGB(95, 80, 85), Color3.fromRGB(135, 105, 95) }, material = Enum.Material.Slate },
	{ nome = "Espaço", cores = { Color3.fromRGB(130, 110, 255), Color3.fromRGB(80, 215, 255) }, material = Enum.Material.Metal },
}
local FASES_POR_MUNDO = CONFIG.fases // #MUNDOS

-- A fase final fica depois dos mundos, para não mudar o mapa nem o progresso salvo das outras.
local GELO = { nome = "Gelo", cores = { Color3.fromRGB(150, 220, 255), Color3.fromRGB(190, 240, 255) }, material = Enum.Material.Ice }
local TOTAL = CONFIG.fases + 1

local function mundoDaFase(fase)
	return math.clamp((fase - 1) // FASES_POR_MUNDO + 1, 1, #MUNDOS)
end

local function tema(fase)
	return fase == TOTAL and GELO or MUNDOS[mundoDaFase(fase)]
end

local checkpoints = {}
local estrelas = {}
local natureza = Instance.new("Folder")
natureza.Name = "Natureza"
natureza.Parent = mapa
local festas = {} -- confete de cada checkpoint
local sessoes = {} -- [Player] = { etapa, vitorias, estrelas = { [mundo] = true } }

---------------------------------------------------------------- peças
local function peca(nome, tamanho, posicao, cor)
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = tamanho
	p.Position = posicao
	p.Color = cor
	p.Anchored = true
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.Parent = mapa
	return p
end

---------------------------------------------------------------- luz e céu
do
	-- usa o efeito que o lugar já tem, para não somar dois iguais
	local function efeito(classe, valores)
		local e = Lighting:FindFirstChildOfClass(classe) or Instance.new(classe)
		for nome, valor in valores do
			e[nome] = valor
		end
		e.Name = string.gsub(classe, "Effect$", "") -- nome fixo, usado pelo Visual.client
		e.Parent = Lighting
	end
	Lighting.ClockTime = 15.5
	Lighting.Brightness = 2.6
	Lighting.Ambient = Color3.fromRGB(95, 95, 125)
	Lighting.OutdoorAmbient = Color3.fromRGB(135, 140, 170)
	Lighting.GlobalShadows = true
	efeito("Atmosphere", { Density = 0.3, Offset = 0.2, Haze = 1.4, Glare = 0.2, Color = Color3.fromRGB(205, 225, 255), Decay = Color3.fromRGB(255, 200, 170) })
	efeito("BloomEffect", { Intensity = 0.35, Size = 24, Threshold = 1.4 })
	efeito("ColorCorrectionEffect", { Saturation = 0.12, Contrast = 0.06, TintColor = Color3.fromRGB(255, 250, 243) })
	efeito("SunRaysEffect", { Intensity = 0.05, Spread = 0.6 })
	local desfoque = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	if desfoque then
		desfoque.Enabled = false -- borra os próximos pulos
	end
end

local function corDaFase(fase)
	local cores = tema(fase).cores
	return cores[fase % #cores + 1]
end

local function enfeite(tamanho, posicao, cor, forma, material)
	local p = peca("Enfeite", tamanho, posicao, cor)
	p.Shape = forma or Enum.PartType.Block
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	return p
end

-- Acabamento das peças do caminho: só aparência, sem colisão.
local function detalhe(tamanho, posicao, cor, material, forma)
	local p = enfeite(tamanho, posicao, cor, forma, material)
	p.Name = "Detalhe"
	p.CastShadow = false
	return p
end

local ESCURO = Color3.fromRGB(35, 28, 50)
local BRILHO = { -- cor de destaque de cada mundo; a última é a do gelo
	Color3.fromRGB(255, 200, 60),
	Color3.fromRGB(255, 110, 185),
	Color3.fromRGB(255, 125, 40),
	Color3.fromRGB(110, 235, 255),
	Color3.fromRGB(170, 235, 255),
}
local NUVENS = {
	Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(255, 215, 238),
	Color3.fromRGB(120, 95, 100),
	Color3.fromRGB(150, 130, 225),
	Color3.fromRGB(235, 248, 255),
}

local function numeroDoTema(fase)
	return fase == TOTAL and #MUNDOS + 1 or mundoDaFase(fase)
end

-- Embaixo de cada plataforma: o corpo e um detalhe próprio do mundo.
local function acabamento(p, fase)
	local n = numeroDoTema(fase)
	local t, c = p.Size, p.Position
	local function sob(largura, altura, comprimento, dx, dy, dz, cor, material)
		return detalhe(Vector3.new(largura, altura, comprimento), Vector3.new(c.X + dx, c.Y - 0.5 - dy - altura / 2, c.Z + dz), cor, material)
	end
	if n == 1 then -- madeira com vigas
		sob(t.X - 1, 0.8, t.Z - 1, 0, 0, 0, Color3.fromRGB(150, 98, 58), Enum.Material.Wood)
		sob(0.8, 0.8, t.Z - 1, -t.X / 4, 0.8, 0, Color3.fromRGB(110, 70, 42), Enum.Material.Wood)
		sob(0.8, 0.8, t.Z - 1, t.X / 4, 0.8, 0, Color3.fromRGB(110, 70, 42), Enum.Material.Wood)
	elseif n == 2 then -- bolo com cobertura escorrendo
		sob(t.X - 0.6, 1.8, t.Z - 0.6, 0, 0, 0, Color3.fromRGB(240, 200, 145), Enum.Material.SmoothPlastic)
		for i = -1, 1 do
			sob(t.X / 5, rngVisual:NextNumber(0.6, 1.5), 0.4, i * t.X / 3.2, 0, 0.2 - t.Z / 2, p.Color, Enum.Material.SmoothPlastic)
		end
	elseif n == 3 then -- rocha com lava por dentro
		sob(t.X - 1, 0.35, t.Z - 1, 0, 0, 0, BRILHO[3], Enum.Material.Neon)
		sob(t.X - 0.6, 1.5, t.Z - 0.6, 0, 0.35, 0, Color3.fromRGB(60, 46, 50), Enum.Material.Slate)
		sob(t.X / 2, 1.5, t.Z / 2, 0, 1.85, 0, Color3.fromRGB(48, 36, 40), Enum.Material.Slate)
	elseif n == 4 then -- plataforma voadora
		sob(t.X - 0.6, 0.7, t.Z - 0.6, 0, 0, 0, ESCURO, Enum.Material.Metal)
		sob(t.X / 2, 0.35, t.Z / 2, 0, 0.7, 0, BRILHO[4], Enum.Material.Neon)
	else -- pingentes de gelo
		sob(t.X - 0.8, 1, t.Z - 0.8, 0, 0, 0, Color3.fromRGB(120, 185, 225), Enum.Material.Ice)
		for i = -1, 1 do
			local altura = rngVisual:NextNumber(1.4, 3.2)
			sob(0.9, altura, 0.9, i * t.X / 3.2, 0.6, 0.6 - t.Z / 2, Color3.fromRGB(215, 242, 255), Enum.Material.Ice)
			sob(0.45, altura * 0.6, 0.45, i * t.X / 3.2, 0.6 + altura, 0.6 - t.Z / 2, Color3.fromRGB(215, 242, 255), Enum.Material.Ice)
		end
	end
end

-- Mar de nuvens bem abaixo do caminho, para não parecer vazio.
local function nuvens(fase, y, inicio, fim)
	local cor = NUVENS[numeroDoTema(fase)]
	for _, lado in { -1, 1 } do
		for z = inicio, fim, 45 do
			local x, dz = lado * rngVisual:NextNumber(30, 75), rngVisual:NextNumber(-12, 12)
			local tamanho = rngVisual:NextNumber(16, 26)
			for i = -1, 1 do
				local d = tamanho * (i == 0 and 1 or 0.7)
				detalhe(Vector3.new(d, d, d), Vector3.new(x + i * tamanho * 0.6, y - 34, z + dz + i * 4), cor, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
			end
		end
	end
end

local function particulas(suporte, cor, valores)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Particulas"
	e.Color = ColorSequence.new(cor)
	e.LightEmission = 0.6
	for nome, valor in valores do
		e[nome] = valor
	end
	e.Parent = suporte
	return e
end

local function luz(suporte, cor, alcance, forca)
	local l = Instance.new("PointLight")
	l.Color = cor
	l.Range = alcance
	l.Brightness = forca
	l.Parent = suporte
end

-- Enfeites ao lado do caminho; não atrapalham os pulos.
local ENFEITES = {
	function(x, y, z, cor) -- lápis gigante
		enfeite(Vector3.new(3, 16, 3), Vector3.new(x, y, z), cor)
		enfeite(Vector3.new(3, 2, 3), Vector3.new(x, y + 9, z), Color3.fromRGB(240, 205, 160))
		enfeite(Vector3.new(1, 1.5, 1), Vector3.new(x, y + 10.7, z), Color3.fromRGB(45, 45, 55))
		enfeite(Vector3.new(3, 2, 3), Vector3.new(x, y - 9, z), Color3.fromRGB(255, 130, 150))
	end,
	function(x, y, z, cor) -- pirulito
		enfeite(Vector3.new(1, 14, 1), Vector3.new(x, y - 3, z), Color3.fromRGB(255, 255, 255))
		enfeite(Vector3.new(9, 9, 9), Vector3.new(x, y + 7, z), cor, Enum.PartType.Ball)
	end,
	function(x, y, z) -- vulcão em degraus
		for i = 1, 5 do
			local lado = 16 - i * 2.4
			enfeite(Vector3.new(lado, 4, lado), Vector3.new(x, y - 14 + i * 4, z), Color3.fromRGB(70, 55, 58), nil, Enum.Material.Slate)
		end
		local cratera = enfeite(Vector3.new(3, 1, 3), Vector3.new(x, y + 8.5, z), Color3.fromRGB(255, 120, 30), nil, Enum.Material.Neon)
		cratera.Name = "Cratera" -- o Visual.client solta raios aqui
	end,
	function(x, y, z, cor) -- planeta com anel
		enfeite(Vector3.new(10, 10, 10), Vector3.new(x, y + 4, z), cor, Enum.PartType.Ball)
		enfeite(Vector3.new(17, 0.5, 3), Vector3.new(x, y + 4, z), Color3.fromRGB(255, 235, 180), nil, Enum.Material.Neon)
	end,
}

local BRANCO = Color3.fromRGB(245, 250, 255)

local function enfeiteDeGelo(x, y, z, cor)
	if x < 0 then -- pinheiro com neve
		Kit.ilha(Vector3.new(x, y - 7, z), 8, {
			{ "pinheiro", 0, 0, { neve = true, escala = 1.5 } },
			{ "pinheiro", 4.5, 4, { neve = true, escala = 0.7 } },
			{ "pedra", -4, 4, { escala = 0.7, cor = Color3.fromRGB(170, 195, 225) } },
		}, { pai = natureza, semente = math.floor(z), grama = BRANCO, material = Enum.Material.Snow, terra = Color3.fromRGB(120, 150, 190) })
	else -- cristais
		for i, altura in { 20, 13, 9 } do
			local c = enfeite(Vector3.new(4, altura, 4), Vector3.new(x + (i - 2) * 4, y - 10 + altura / 2, z + (i % 2) * 3), cor, nil, Enum.Material.Glass)
			c.Transparency = 0.2
			c.Orientation = Vector3.new(0, 45, (2 - i) * 12)
		end
	end
end

local function nevar(y, inicio, fim)
	local nuvem = enfeite(Vector3.new(60, 1, fim - inicio), Vector3.new(0, y + 45, (inicio + fim) / 2), BRANCO)
	nuvem.Name = "Neve"
	nuvem.Transparency = 1
	nuvem.CastShadow = false
	local neve = Instance.new("ParticleEmitter")
	neve.EmissionDirection = Enum.NormalId.Bottom
	neve.Rate = 70
	neve.Lifetime = NumberRange.new(7, 9)
	neve.Speed = NumberRange.new(7, 9)
	neve.Size = NumberSequence.new(0.5)
	neve.SpreadAngle = Vector2.new(12, 12)
	neve.Parent = nuvem
end

local function matarAoTocar(parte)
	parte.Color = Color3.fromRGB(255, 50, 40)
	parte.Material = Enum.Material.Neon
	parte.Touched:Connect(function(outra)
		local humanoide = outra.Parent and outra.Parent:FindFirstChildOfClass("Humanoid")
		if humanoide and humanoide.Health > 0 then
			humanoide.Health = 0
		end
	end)
end

local function sumirAoPisar(parte)
	local ocupada = false
	parte.Touched:Connect(function(outra)
		if ocupada or not (outra.Parent and outra.Parent:FindFirstChildOfClass("Humanoid")) then
			return
		end
		ocupada = true
		TweenService:Create(parte, TweenInfo.new(0.7), { Transparency = 0.75 }):Play() -- avisa que vai sumir
		task.wait(0.75)
		parte.Transparency = 1
		parte.CanCollide = false
		task.wait(2)
		parte.CanCollide = true
		TweenService:Create(parte, TweenInfo.new(0.2), { Transparency = 0 }):Play()
		ocupada = false
	end)
end

---------------------------------------------------------------- tipos de fase
-- Cada tipo recebe (fase, z, y), onde z é o fim da plataforma anterior,
-- e devolve o novo (z, y). O caminho segue no sentido +Z.
local TIPOS = {}

local function plataformas(fase, z, y, quantidade, largura, comprimento, subida, aoCriar)
	for _ = 1, quantidade + mundoDaFase(fase) - 1 do -- cada mundo é um pouco mais longo
		z += CONFIG.vao
		y += subida
		local p = peca(
			"Plataforma",
			Vector3.new(largura, 1, comprimento),
			Vector3.new(rng:NextNumber(-1, 1), y, z + comprimento / 2),
			corDaFase(fase)
		)
		p.Material = MUNDOS[mundoDaFase(fase)].material
		if aoCriar then
			aoCriar(p) -- estas somem: ficam finas, sem o corpo embaixo
		else
			acabamento(p, fase)
		end
		z += comprimento
	end
	return z, y
end

function TIPOS.pulos(fase, z, y)
	return plataformas(fase, z, y, 4, 8, 7, 0)
end

function TIPOS.escada(fase, z, y)
	return plataformas(fase, z, y, 5, 8, 6, CONFIG.subida)
end

function TIPOS.estreito(fase, z, y)
	return plataformas(fase, z, y, 4, 4, 5, 0)
end

function TIPOS.sumir(fase, z, y)
	return plataformas(fase, z, y, 4, 8, 7, 0, sumirAoPisar)
end

function TIPOS.lava(fase, z, y)
	z += CONFIG.vao
	local barreiras = 2 + mundoDaFase(fase)
	local comprimento = 11 * (barreiras + 1)
	local chao = peca("Chao", Vector3.new(10, 1, comprimento), Vector3.new(0, y, z + comprimento / 2), corDaFase(fase))
	chao.Material = MUNDOS[mundoDaFase(fase)].material
	acabamento(chao, fase)
	for i = 1, barreiras do
		local lava = peca("Lava", Vector3.new(10, 1, 2), Vector3.new(0, y + 1, z + i * 11), Color3.new(1, 0, 0))
		matarAoTocar(lava)
		particulas(lava, Color3.fromRGB(255, 150, 60), { Rate = 7, Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(2, 4), Size = NumberSequence.new(0.35, 0) })
	end
	return z + comprimento, y
end

-- Fase final. Azul escorrega; branco é firme; lilás some; vermelho elimina.
local LISO = PhysicalProperties.new(0.9, 0.02, 0, 100, 1) -- 0.02 é o atrito: aumente para escorregar menos
local FIRME = PhysicalProperties.new(0.9, 0.6, 0, 100, 1)

function TIPOS.gelo(fase, z, y)
	local function piso(nome, largura, comprimento, x, vao, escorrega)
		z += vao
		local p = peca(nome, Vector3.new(largura, 1, comprimento), Vector3.new(x, y, z + comprimento / 2), escorrega and corDaFase(fase) or BRANCO)
		p.Material = escorrega and Enum.Material.Ice or Enum.Material.Snow
		p.CustomPhysicalProperties = escorrega and LISO or FIRME
		if nome ~= "GeloFino" then
			acabamento(p, fase)
		end
		z += comprimento
		return p
	end

	-- 1. aprender a escorregar: pulos curtos em blocos grandes
	for i = 1, 3 do
		y += 1
		piso("Plataforma", 11, 13, i % 2 == 0 and 2 or -2, 5, true)
	end
	piso("Plataforma", 10, 8, 0, 5, false) -- descanso

	-- 2. ziguezague entre paredes de gelo vermelho
	local espaco, paredes = 14, 4
	local inicio = z + 5
	piso("Chao", 16, espaco * (paredes + 1), 0, 5, true)
	for i = 1, paredes do
		local lado = i % 2 == 0 and 1 or -1
		matarAoTocar(peca("GeloVermelho", Vector3.new(9, 9, 1.5), Vector3.new(lado * 3.5, y + 5, inicio + i * espaco), Color3.new(1, 0, 0)))
	end
	piso("Plataforma", 10, 8, 0, 5, false) -- descanso

	-- 3. gelo fino: some depois de pisar
	for i = 1, 4 do
		y += 1
		local p = piso("GeloFino", 8, 8, i % 2 == 0 and 1.5 or -1.5, CONFIG.vao, false)
		p.Color = Color3.fromRGB(200, 175, 255)
		p.Material = Enum.Material.Glass
		sumirAoPisar(p)
	end
	return z, y
end

local ORDEM = { "pulos", "escada", "lava", "estreito", "sumir" }

---------------------------------------------------------------- mapa
local function placa(suporte, texto)
	local quadro = Instance.new("BillboardGui")
	quadro.Name = "Placa"
	quadro.Size = UDim2.new(0, 220, 0, 50)
	quadro.StudsOffset = Vector3.new(0, 14, 0)
	quadro.MaxDistance = 150
	local rotulo = Instance.new("TextLabel")
	rotulo.Name = "Texto"
	rotulo.Size = UDim2.new(1, 0, 1, 0)
	rotulo.BackgroundTransparency = 1
	rotulo.TextColor3 = Color3.new(1, 1, 1)
	rotulo.TextStrokeTransparency = 0
	rotulo.Font = Enum.Font.GothamBold
	rotulo.TextScaled = true
	rotulo.Text = texto
	rotulo.Parent = quadro
	quadro.Parent = suporte
end

-- Uma ilha ao lado do caminho, com uma estrela, na primeira fase de cada mundo.
local function criarEstrela(mundo, z, y)
	local lado = mundo % 2 == 0 and -1 or 1
	local ilha = peca("Ilha", Vector3.new(6, 1, 6), Vector3.new(lado * 12, y, z), Color3.fromRGB(255, 255, 255))
	ilha.Material = Enum.Material.SmoothPlastic
	local e = peca("Estrela", Vector3.new(2.5, 2.5, 2.5), Vector3.new(lado * 12, y + 2.5, z), Color3.fromRGB(255, 225, 60))
	e.Shape = Enum.PartType.Ball
	e.Material = Enum.Material.Neon
	e.CanCollide = false
	e.Transparency = 0.55 -- vira um brilho em volta do símbolo
	local quadro = Instance.new("BillboardGui")
	quadro.Name = "Simbolo"
	quadro.Size = UDim2.new(4.5, 0, 4.5, 0)
	quadro.LightInfluence = 0
	quadro.MaxDistance = 200
	local simbolo = Instance.new("TextLabel")
	simbolo.Name = "Texto"
	simbolo.Size = UDim2.new(1, 0, 1, 0)
	simbolo.BackgroundTransparency = 1
	simbolo.Text = "★"
	simbolo.TextScaled = true
	simbolo.TextColor3 = Color3.fromRGB(255, 230, 80)
	simbolo.TextStrokeColor3 = Color3.fromRGB(150, 90, 0)
	simbolo.TextStrokeTransparency = 0
	simbolo.Parent = quadro
	quadro.Parent = e
	luz(e, e.Color, 14, 1.5)
	particulas(e, e.Color, { Rate = 6, Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(1, 2), Size = NumberSequence.new(0.4, 0), SpreadAngle = Vector2.new(180, 180) })
	estrelas[mundo] = e
end

-- Jardins flutuantes: um por fase, em lados alternados, com as plantas de cada mundo.
local JARDINS = {
	{
		{ { "carvalho", -1, 1 }, { "arbusto", 4, -3 }, { "margaridas", -3.5, -4 }, { "capim", 1.5, -5 }, { "capim", 5, 2 } },
		{ { "betula", -2.5, 1 }, { "betula", 2, 3, { escala = 0.8 } }, { "tronco", 0.5, -3.5 }, { "samambaia", -4.5, -3 }, { "margaridas", 5, -1 } },
	},
	{
		{ { "cerejeira", 0, 1 }, { "arbusto", 4, -3.5, { paleta = Kit.PALETAS.rosa } }, { "cogumelos", -3.5, -4 }, { "margaridas", 0, -5, { flor = Color3.fromRGB(255, 170, 210) } } },
		{ { "cerejeira", -1, 1, { escala = 0.9 } }, { "caminho", 4, 0 }, { "cogumelos", -3, -4.5, { cor = Color3.fromRGB(90, 200, 190) } }, { "capim", 1, -5 } },
	},
	{
		{ { "carvalho", 0, 1, { paleta = Kit.PALETAS.outono } }, { "pedra", 4, -3, { cor = Color3.fromRGB(80, 66, 72) } }, { "capim", -3, -4, { paleta = Kit.PALETAS.outono } } },
		{ { "betula", -1, 1, { paleta = Kit.PALETAS.outono } }, { "tronco", 1, -4 }, { "pedra", 5, 1, { escala = 0.7, cor = Color3.fromRGB(80, 66, 72) } } },
	},
	{
		{ { "salgueiro", 0, 1, { paleta = Kit.PALETAS.magico } }, { "cogumelos", 4, -4, { cor = Color3.fromRGB(110, 235, 255) } }, { "samambaia", -4, -3, { paleta = Kit.PALETAS.magico } } },
		{ { "cerejeira", 0, 1, { paleta = Kit.PALETAS.magico } }, { "arbusto", 4, -4, { paleta = Kit.PALETAS.magico } }, { "cogumelos", -4, -4, { cor = Color3.fromRGB(255, 140, 235) } } },
	},
}
local CHAO_DO_JARDIM = {
	{},
	{ grama = Color3.fromRGB(255, 188, 215), terra = Color3.fromRGB(214, 160, 120) },
	{ grama = Color3.fromRGB(120, 92, 66), terra = Color3.fromRGB(70, 50, 54) },
	{ grama = Color3.fromRGB(98, 82, 200), terra = Color3.fromRGB(62, 50, 120) },
}

local function criarJardim(fase, y, inicio, fim)
	local mundo = mundoDaFase(fase)
	local opcoes = table.clone(CHAO_DO_JARDIM[mundo])
	opcoes.pai = natureza
	opcoes.semente = fase
	local lado = fase % 2 == 0 and 1 or -1
	Kit.ilha(Vector3.new(lado * 24, y - 5, inicio + (fim - inicio) * 0.88), 7.5, JARDINS[mundo][fase % 2 + 1], opcoes)
end

local function criarCheckpoint(numero, z, y)
	local c = Instance.new("SpawnLocation")
	c.Name = "Checkpoint" .. numero
	c.Size = Vector3.new(14, 1, 12)
	c.Position = Vector3.new(0, y, z + 6)
	c.Color = Color3.fromRGB(238, 240, 250)
	c.Material = Enum.Material.SmoothPlastic
	c.Anchored = true
	c.Neutral = true
	c.Duration = 0
	c.Parent = mapa
	checkpoints[numero] = c

	-- portal com a cor do mundo; dá para atravessar tudo
	local cor = numero == TOTAL + 1 and Color3.fromRGB(255, 205, 60) or BRILHO[numeroDoTema(numero)]
	local claro = Color3.fromRGB(250, 250, 255)
	detalhe(Vector3.new(13, 1.2, 11), Vector3.new(0, y - 1.1, z + 6), ESCURO)
	detalhe(Vector3.new(9, 0.1, 8), Vector3.new(0, y + 0.53, z + 6), ESCURO)
	detalhe(Vector3.new(8.2, 0.1, 7.2), Vector3.new(0, y + 0.57, z + 6), cor:Lerp(ESCURO, 0.25))
	for _, lado in { -1, 1 } do
		detalhe(Vector3.new(0.5, 0.3, 12), Vector3.new(lado * 6.75, y + 0.6, z + 6), cor, Enum.Material.Neon)
		detalhe(Vector3.new(1.2, 10, 1.2), Vector3.new(lado * 6.4, y + 5.5, z + 6), claro)
		detalhe(Vector3.new(1.5, 0.6, 1.5), Vector3.new(lado * 6.4, y + 3, z + 6), cor, Enum.Material.Neon)
		detalhe(Vector3.new(1.5, 0.6, 1.5), Vector3.new(lado * 6.4, y + 8, z + 6), cor, Enum.Material.Neon)
	end
	detalhe(Vector3.new(15, 1.4, 1.6), Vector3.new(0, y + 11.2, z + 6), claro)
	local faixa = detalhe(Vector3.new(12, 0.4, 1.8), Vector3.new(0, y + 10.4, z + 6), cor, Enum.Material.Neon)
	luz(faixa, cor, 18, 1)
	festas[numero] = particulas(faixa, cor, {
		Enabled = false,
		Rate = 90,
		Lifetime = NumberRange.new(1, 1.6),
		Speed = NumberRange.new(5, 10),
		Size = NumberSequence.new(0.5, 0.2),
		Acceleration = Vector3.new(0, -12, 0),
		SpreadAngle = Vector2.new(70, 70),
		Rotation = NumberRange.new(0, 360),
	})
	return z + 12
end

do
	local z, y = 0, 20
	z = criarCheckpoint(1, z, y)
	for fase = 1, TOTAL do
		local mundo = mundoDaFase(fase)
		local final = fase == TOTAL
		local inicio = z
		if final then
			placa(checkpoints[fase], "Fase final: Gelo. Cuidado, escorrega!")
		elseif (fase - 1) % FASES_POR_MUNDO == 0 then
			placa(checkpoints[fase], "Mundo " .. mundo .. ": " .. MUNDOS[mundo].nome)
			criarEstrela(mundo, z + CONFIG.vao + 3.5, y) -- ao lado da primeira plataforma
		end
		local yInicio = y
		z, y = TIPOS[final and "gelo" or ORDEM[(fase - 1) % #ORDEM + 1]](fase, z, y)
		nuvens(fase, yInicio, inicio, z)
		if final then
			for i = 1, 6 do -- a fase é longa: mais enfeites, dos dois lados
				enfeiteDeGelo((i % 2 == 0 and 1 or -1) * rng:NextNumber(28, 38), y, inicio + (z - inicio) * i / 7, GELO.cores[i // 2 % 2 + 1])
			end
			nevar(y, inicio, z)
			z = criarCheckpoint(fase + 1, z + CONFIG.vao, y)
			break
		end
		criarJardim(fase, y, inicio, z)
		for _, lado in { -1, 1 } do
			ENFEITES[mundo](lado * rng:NextNumber(28, 40), y, (inicio + z) / 2 + rng:NextNumber(-8, 8), corDaFase(fase))
		end
		z = criarCheckpoint(fase + 1, z + CONFIG.vao, y)
	end
	placa(checkpoints[TOTAL + 1], "CHEGADA!")
end

---------------------------------------------------------------- salvamento
local okLoja, loja = pcall(function()
	return DataStoreService:GetDataStore(CONFIG.nomeDoSalvamento)
end)
if not okLoja then
	warn("[Obby] Salvamento desligado:", loja)
	loja = nil
end

local function tentar(acao)
	local ok, resultado
	for tentativa = 1, 3 do
		ok, resultado = pcall(acao)
		if ok then
			return true, resultado
		end
		task.wait(tentativa)
	end
	warn("[Obby] Falha no salvamento:", resultado)
	return false, nil
end

local function limpar(dados)
	local etapa = type(dados) == "table" and tonumber(dados.etapa) or 1
	local vitorias = type(dados) == "table" and tonumber(dados.vitorias) or 0
	local guardadas = {}
	if type(dados) == "table" and type(dados.estrelas) == "table" then
		for _, mundo in dados.estrelas do
			if type(mundo) == "number" and MUNDOS[mundo] then
				guardadas[mundo] = true
			end
		end
	end
	return {
		estrelas = guardadas,
		etapa = math.clamp(math.floor(etapa), 1, TOTAL),
		vitorias = math.max(0, math.floor(vitorias)),
	}
end

local function maisAvancado(a, b)
	if a.vitorias ~= b.vitorias then
		return a.vitorias > b.vitorias
	end
	return a.etapa > b.etapa
end

local function carregar(jogador)
	if not loja then
		return limpar(nil)
	end
	local _, dados = tentar(function()
		return loja:GetAsync("j_" .. jogador.UserId)
	end)
	return limpar(dados)
end

local function listaDeEstrelas(conjunto)
	local lista = {}
	for mundo in conjunto do
		table.insert(lista, mundo)
	end
	table.sort(lista)
	return lista
end

-- Junta com o que já estava salvo; assim, uma falha ao carregar nunca apaga o progresso.
local function salvar(jogador)
	local sessao = sessoes[jogador]
	if not loja or not sessao then
		return
	end
	local novo = { etapa = sessao.etapa, vitorias = sessao.vitorias }
	local minhas = table.clone(sessao.estrelas)
	tentar(function()
		return loja:UpdateAsync("j_" .. jogador.UserId, function(antigo)
			local salvo = limpar(antigo)
			local melhor = maisAvancado(salvo, novo) and salvo or novo
			for mundo in minhas do
				salvo.estrelas[mundo] = true
			end
			return { etapa = melhor.etapa, vitorias = melhor.vitorias, estrelas = listaDeEstrelas(salvo.estrelas) }
		end)
	end)
end

---------------------------------------------------------------- tela e placar
local function texto(nome, pai, posicao, tamanho, alinhamento, maximo)
	local t = Instance.new("TextLabel")
	t.Name = nome
	t.Position = posicao
	t.Size = tamanho
	t.BackgroundTransparency = 1
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.TextXAlignment = alinhamento
	local limite = Instance.new("UITextSizeConstraint")
	limite.MaxTextSize = maximo
	limite.Parent = t
	t.Parent = pai
	return t
end

local function arredondar(pai, raio)
	local canto = Instance.new("UICorner")
	canto.CornerRadius = raio
	canto.Parent = pai
end

local function pegarTela(jogador)
	local telas = jogador:FindFirstChildOfClass("PlayerGui")
	if not telas then
		return nil
	end
	local pronta = telas:FindFirstChild("ObbyTela")
	if pronta then
		return pronta
	end
	local tela = Instance.new("ScreenGui")
	tela.Name = "ObbyTela"
	tela.ResetOnSpawn = false

	local cartao = Instance.new("Frame")
	cartao.Name = "Cartao"
	cartao.AnchorPoint = Vector2.new(0.5, 0)
	cartao.Position = UDim2.new(0.5, 0, 0, 8)
	cartao.Size = UDim2.new(0.6, 0, 0, 58)
	cartao.BackgroundColor3 = ESCURO
	cartao.BackgroundTransparency = 0.15
	arredondar(cartao, UDim.new(0, 12))
	local limite = Instance.new("UISizeConstraint")
	limite.MinSize = Vector2.new(270, 58)
	limite.MaxSize = Vector2.new(420, 58)
	limite.Parent = cartao
	texto("Mundo", cartao, UDim2.new(0, 14, 0, 8), UDim2.new(0.35, -14, 0, 24), Enum.TextXAlignment.Left, 20)
	local pontos = texto("Estrelas", cartao, UDim2.new(0.35, 0, 0, 8), UDim2.new(0.3, 0, 0, 24), Enum.TextXAlignment.Center, 20)
	pontos.TextColor3 = Color3.fromRGB(255, 225, 60)
	texto("Fase", cartao, UDim2.new(0.65, 0, 0, 8), UDim2.new(0.35, -14, 0, 24), Enum.TextXAlignment.Right, 18)
	local trilho = Instance.new("Frame")
	trilho.Name = "Trilho"
	trilho.Position = UDim2.new(0, 14, 0, 39)
	trilho.Size = UDim2.new(1, -28, 0, 8)
	trilho.BackgroundColor3 = Color3.fromRGB(85, 78, 110)
	trilho.BorderSizePixel = 0
	arredondar(trilho, UDim.new(1, 0))
	local barra = Instance.new("Frame")
	barra.Name = "Barra"
	barra.Size = UDim2.new(0, 0, 1, 0)
	barra.BorderSizePixel = 0
	arredondar(barra, UDim.new(1, 0))
	barra.Parent = trilho
	trilho.Parent = cartao
	cartao.Parent = tela

	local aviso = texto("Aviso", tela, UDim2.new(0.5, 0, 0, 80), UDim2.new(0.8, 0, 0, 44), Enum.TextXAlignment.Center, 40)
	aviso.AnchorPoint = Vector2.new(0.5, 0)
	aviso.TextTransparency = 1
	local contorno = Instance.new("UIStroke")
	contorno.Name = "Contorno"
	contorno.Color = ESCURO
	contorno.Thickness = 3
	contorno.Transparency = 1
	contorno.Parent = aviso

	local som = Instance.new("Sound")
	som.Name = "Som"
	som.SoundId = "rbxasset://sounds/electronicpingshort.wav" -- som que já vem no Roblox
	som.Volume = 0.4
	som.Parent = tela
	local musica = Instance.new("Sound")
	musica.Name = "Musica"
	musica.Looped = true
	musica.Volume = 0.22
	musica.Parent = tela
	tela.Parent = telas
	return tela
end

-- Toca só para este jogador.
local function tocar(jogador, nome)
	local tela = pegarTela(jogador)
	if not tela then
		return
	end
	if SONS[nome] ~= 0 then
		local som = tela:FindFirstChild("Som_" .. nome)
		if not som then
			som = Instance.new("Sound")
			som.Name = "Som_" .. nome
			som.SoundId = "rbxassetid://" .. SONS[nome]
			som.Volume = 0.5
			som.Parent = tela
		end
		som:Play()
		return
	end
	task.spawn(function()
		for i, altura in MELODIAS[nome] do
			if i > 1 then
				task.wait(0.09)
			end
			if not tela.Parent then
				return
			end
			tela.Som.PlaybackSpeed = altura
			tela.Som:Play()
		end
	end)
end

local function trocarMusica(tela, numero)
	local id = SONS.musica[numero] or 0
	local endereco = if id ~= 0 then "rbxassetid://" .. id else ""
	if tela.Musica.SoundId ~= endereco then
		tela.Musica.SoundId = endereco
		if id ~= 0 then
			tela.Musica:Play()
		end
	end
end

local function atualizarTela(jogador)
	local sessao = sessoes[jogador]
	if not sessao then
		return
	end
	local placar = jogador:FindFirstChild("leaderstats")
	if placar then
		placar.Fase.Value = sessao.etapa
		placar["Vitórias"].Value = sessao.vitorias
		placar.Estrelas.Value = #listaDeEstrelas(sessao.estrelas)
	end
	jogador:SetAttribute("Tema", numeroDoTema(sessao.etapa)) -- o Visual.client troca o céu
	local tela = pegarTela(jogador)
	if not tela then
		return
	end
	trocarMusica(tela, numeroDoTema(sessao.etapa))
	local feitas = #listaDeEstrelas(sessao.estrelas)
	local cor = BRILHO[numeroDoTema(sessao.etapa)]
	tela.Cartao.Mundo.Text = tema(sessao.etapa).nome
	tela.Cartao.Mundo.TextColor3 = cor
	tela.Cartao.Fase.Text = string.format("Fase %d de %d", sessao.etapa, TOTAL)
	tela.Cartao.Estrelas.Text = string.rep("★", feitas) .. string.rep("☆", #MUNDOS - feitas)
	tela.Cartao.Trilho.Barra.BackgroundColor3 = cor
	TweenService:Create(tela.Cartao.Trilho.Barra, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.new((sessao.etapa - 1) / TOTAL, 0, 1, 0),
	}):Play()
end

-- Mensagem curta no alto da tela, com um som da tabela SONS.
local avisos = setmetatable({}, { __mode = "k" })
local function avisar(jogador, mensagem, cor, som)
	local tela = pegarTela(jogador)
	if not tela then
		return
	end
	local vez = (avisos[jogador] or 0) + 1
	avisos[jogador] = vez
	local aviso = tela.Aviso
	aviso.Text = mensagem
	aviso.TextColor3 = cor
	aviso.TextTransparency = 0
	aviso.Contorno.Transparency = 0
	aviso.Position = UDim2.new(0.5, 0, 0, 92)
	TweenService:Create(aviso, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0, 80) }):Play()
	tocar(jogador, som)
	task.delay(1.6, function()
		if avisos[jogador] == vez and aviso.Parent then
			TweenService:Create(aviso, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
			TweenService:Create(aviso.Contorno, TweenInfo.new(0.3), { Transparency = 1 }):Play()
		end
	end)
end

local function festejar(numero)
	local confete = festas[numero]
	confete.Enabled = true
	task.delay(0.4, function()
		confete.Enabled = false
	end)
end

---------------------------------------------------------------- progresso
local function chegou(jogador, numero)
	local sessao = sessoes[jogador]
	if not sessao or numero ~= sessao.etapa + 1 then
		return -- ignora fases puladas ou já feitas
	end
	if numero == TOTAL + 1 then
		sessao.vitorias += 1
		sessao.etapa = 1
		jogador.RespawnLocation = checkpoints[1]
		atualizarTela(jogador)
		festejar(numero)
		Kit.raio.explosao(Vector3.new(0, checkpoints[numero].Position.Y + 0.7, checkpoints[numero].Position.Z), { cor = Color3.fromRGB(255, 205, 60), raio = 7, quantos = 8, duracao = 0.9 })
		avisar(jogador, "Você venceu!", Color3.fromRGB(255, 225, 60), "vitoria")
		task.spawn(salvar, jogador)
		task.wait(2)
		if jogador.Parent then
			jogador:LoadCharacterAsync()
		end
		return
	end
	sessao.etapa = numero
	jogador.RespawnLocation = checkpoints[numero]
	atualizarTela(jogador)
	festejar(numero)
	local novo = numeroDoTema(numero) ~= numeroDoTema(numero - 1)
	avisar(jogador, novo and tema(numero).nome .. "!" or "Fase " .. numero, BRILHO[numeroDoTema(numero)], novo and "mundo" or "fase")
end

for numero, checkpoint in checkpoints do
	checkpoint.Touched:Connect(function(outra)
		local personagem = outra.Parent
		local jogador = personagem and Players:GetPlayerFromCharacter(personagem)
		local humanoide = jogador and personagem:FindFirstChildOfClass("Humanoid")
		if humanoide and humanoide.Health > 0 then
			chegou(jogador, numero)
		end
	end)
end

for mundo, estrela in estrelas do
	estrela.Touched:Connect(function(outra)
		local jogador = outra.Parent and Players:GetPlayerFromCharacter(outra.Parent)
		local sessao = jogador and sessoes[jogador]
		if sessao and not sessao.estrelas[mundo] then
			sessao.estrelas[mundo] = true
			atualizarTela(jogador)
			Kit.raio.explosao(Vector3.new(estrela.Position.X, estrela.Position.Y - 1.8, estrela.Position.Z), { cor = Color3.fromRGB(255, 225, 60), raio = 3, quantos = 5, grossura = 0.16 })
			avisar(jogador, "Estrela encontrada!", Color3.fromRGB(255, 225, 60), "estrela")
		end
	end)
end

---------------------------------------------------------------- jogadores
local jaPreparados = setmetatable({}, { __mode = "k" })
local function aoNascer(jogador, personagem)
	local humanoide = personagem:WaitForChild("Humanoid", 10)
	if humanoide then
		if not jaPreparados[humanoide] then
			jaPreparados[humanoide] = true
			humanoide.Died:Once(function()
				tocar(jogador, "queda")
			end)
		end
		humanoide.WalkSpeed = 16
		humanoide.UseJumpPower = false
		humanoide.JumpHeight = 7.2
	end
	atualizarTela(jogador)
end

local function aoEntrar(jogador)
	jogador.RespawnLocation = checkpoints[1]
	jogador.CharacterAdded:Connect(function(personagem)
		aoNascer(jogador, personagem)
	end)

	local placar = Instance.new("Folder")
	placar.Name = "leaderstats"
	for _, nome in { "Fase", "Estrelas", "Vitórias" } do
		local valor = Instance.new("IntValue")
		valor.Name = nome
		valor.Parent = placar
	end
	placar.Parent = jogador

	local dados = carregar(jogador)
	if not jogador.Parent then
		return -- saiu durante o carregamento
	end
	sessoes[jogador] = dados
	jogador.RespawnLocation = checkpoints[dados.etapa]
	if dados.etapa > 1 then
		jogador:LoadCharacterAsync()
	elseif jogador.Character then
		aoNascer(jogador, jogador.Character)
	end
	atualizarTela(jogador)
end

Players.PlayerAdded:Connect(aoEntrar)
for _, jogador in Players:GetPlayers() do
	task.spawn(aoEntrar, jogador)
end

Players.PlayerRemoving:Connect(function(jogador)
	salvar(jogador)
	sessoes[jogador] = nil
end)

game:BindToClose(function()
	local pendentes = 0
	for jogador in sessoes do
		pendentes += 1
		task.spawn(function()
			salvar(jogador)
			pendentes -= 1
		end)
	end
	local limite = os.clock() + 25
	while pendentes > 0 and os.clock() < limite do
		task.wait(0.1)
	end
end)

-- quem cai do mapa volta ao checkpoint
task.spawn(function()
	while task.wait(0.25) do
		for jogador in sessoes do
			local personagem = jogador.Character
			local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
			local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
			if raiz and humanoide and humanoide.Health > 0 and raiz.Position.Y < checkpoints[sessoes[jogador].etapa].Position.Y - 40 then
				humanoide.Health = 0
			end
		end
	end
end)

task.spawn(function()
	while task.wait(CONFIG.salvarACada) do
		for _, jogador in Players:GetPlayers() do
			task.spawn(salvar, jogador)
		end
	end
end)
