--!nonstrict
--[[
KIT VISUAL: natureza em estilo anime e raios, tudo feito por código (sem importar nada).

local Kit = require(caminho.KitVisual)
Kit.criar("cerejeira", Vector3.new(0, 10, 0), { pai = workspace, escala = 1.2, semente = 3 })
Kit.raio.queda(Vector3.new(0, 10, 0))

A posição é sempre a do chão. Nada tem colisão. Opções de criar: pai, escala, semente, paleta, neve.
]]
local TweenService = game:GetService("TweenService")

local Kit = {}
local rgb = Color3.fromRGB
local LADO = math.pi * 2

-- Cada paleta tem três tons de folha: sombra, meio e luz. É o que dá a cara de desenho.
Kit.PALETAS = {
	verde = { rgb(47, 122, 84), rgb(88, 172, 84), rgb(170, 217, 98) },
	limao = { rgb(98, 150, 62), rgb(158, 198, 76), rgb(222, 232, 128) },
	rosa = { rgb(205, 92, 142), rgb(246, 146, 186), rgb(255, 205, 224) },
	outono = { rgb(176, 72, 46), rgb(233, 122, 52), rgb(255, 190, 88) },
	frio = { rgb(34, 92, 92), rgb(58, 132, 116), rgb(112, 178, 150) },
	magico = { rgb(82, 62, 190), rgb(122, 112, 250), rgb(130, 236, 255) },
}
local MADEIRA, MADEIRA_CLARA = rgb(104, 70, 58), rgb(150, 104, 78)
local NEVE = rgb(244, 250, 255)

---------------------------------------------------------------- base
local function montar(nome, base, opcoes)
	local modelo = Instance.new("Model")
	modelo.Name = nome
	local e = opcoes.escala or 1
	local f = { sorte = Random.new(opcoes.semente or 1), modelo = modelo }

	-- x, y e z contados a partir do chão da peça
	function f.peca(forma, tamanho, x, y, z, cor, material, giro)
		local p = Instance.new("Part")
		p.Name = "Peca"
		p.Shape = forma
		p.Size = Vector3.new(tamanho[1] * e, tamanho[2] * e, tamanho[3] * e)
		p.Position = Vector3.new(base.X + x * e, base.Y + y * e, base.Z + z * e)
		if giro then
			p.Orientation = Vector3.new(giro[1], giro[2], giro[3])
		end
		p.Color = cor
		p.Material = material or Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Parent = modelo
		return p
	end
	function f.bloco(...)
		return f.peca(Enum.PartType.Block, ...)
	end
	function f.bola(d, ...)
		return f.peca(Enum.PartType.Ball, { d, d, d }, ...)
	end
	function f.folha(d, x, y, z, cor) -- balança com o vento
		local p = f.bola(d, x, y, z, cor, Enum.Material.Grass)
		p.Name = "Folha"
		return p
	end
	-- cilindro do ponto a ao ponto b
	function f.galho(a, b, grossura, cor, material)
		local dx, dy, dz = b[1] - a[1], b[2] - a[2], b[3] - a[3]
		local comprimento = math.sqrt(dx * dx + dy * dy + dz * dz)
		local p = f.peca(
			Enum.PartType.Cylinder,
			{ comprimento, grossura, grossura },
			(a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2,
			cor or MADEIRA, material or Enum.Material.Wood,
			{ 0, math.deg(math.atan2(-dz, dx)), math.deg(math.asin(dy / comprimento)) }
		)
		p.CastShadow = true
		return p
	end
	function f.disco(diametro, altura, x, y, z, cor, material)
		return f.peca(Enum.PartType.Cylinder, { altura, diametro, diametro }, x, y, z, cor, material, { 0, 0, 90 })
	end
	-- copa em nuvem: sombra embaixo, meio em volta, luz em cima
	function f.copa(x, y, z, raio, tons, voltas)
		f.folha(raio * 1.7, x, y - raio * 0.18, z, tons[1]).CastShadow = true
		local inicio = f.sorte:NextNumber(0, LADO)
		for i = 1, voltas do
			local a = inicio + LADO * i / voltas
			local d = raio * f.sorte:NextNumber(0.95, 1.2)
			f.folha(d, x + math.cos(a) * raio * 0.72, y + raio * f.sorte:NextNumber(-0.05, 0.25), z + math.sin(a) * raio * 0.72, tons[2])
		end
		for i = 1, 3 do
			local a = inicio + 0.6 + LADO * i / 3
			f.folha(raio * f.sorte:NextNumber(0.75, 0.95), x + math.cos(a) * raio * 0.36, y + raio * 0.62, z + math.sin(a) * raio * 0.36, tons[3])
		end
	end
	return f
end

---------------------------------------------------------------- peças
local PECAS = {}

function PECAS.carvalho(f, o)
	local tons = o.paleta or Kit.PALETAS.verde
	f.galho({ 0, 0, 0 }, { 0.5, 5, 0 }, 1.7)
	f.galho({ 0.5, 4.6, 0 }, { -2.4, 8, 0.6 }, 0.9)
	f.galho({ 0.5, 4.6, 0 }, { 3, 8, -0.4 }, 0.9)
	f.copa(-2.8, 8.8, 0.6, 3, tons, 5)
	f.copa(3.1, 9, -0.5, 3, tons, 5)
	f.copa(0.2, 11, 0, 3.6, tons, 6)
end

function PECAS.cerejeira(f, o)
	local tons = o.paleta or Kit.PALETAS.rosa
	f.galho({ 0, 0, 0 }, { -1, 3.6, 0 }, 1.4)
	f.galho({ -1, 3.4, 0 }, { 0.6, 7, 0.3 }, 1.1)
	f.galho({ -0.6, 4.6, 0 }, { -4, 7, -0.8 }, 0.7)
	f.galho({ 0.4, 6.4, 0.2 }, { 4, 8.4, 0.8 }, 0.7)
	f.copa(-4.2, 7.6, -0.8, 2.3, tons, 4)
	f.copa(4.2, 9, 0.9, 2.5, tons, 4)
	f.copa(0.2, 9.4, 0, 3.1, tons, 6)
end

function PECAS.betula(f, o)
	local tons = o.paleta or Kit.PALETAS.limao
	f.galho({ 0, 0, 0 }, { 0.3, 10, 0 }, 0.9, rgb(240, 236, 226), Enum.Material.SmoothPlastic)
	for i, y in { 1.6, 3.1, 4.3, 5.9 } do
		f.disco(0.96, 0.16 + i % 2 * 0.12, 0.03 * y, y, 0, rgb(72, 64, 66))
	end
	f.copa(-0.4, 7.8, 0.3, 2.1, tons, 4)
	f.copa(0.8, 10, -0.2, 2, tons, 4)
	f.copa(0.2, 12, 0, 1.5, tons, 3)
end

function PECAS.pinheiro(f, o)
	local tons = o.paleta or Kit.PALETAS.frio
	f.galho({ 0, 0, 0 }, { 0, 5, 0 }, 1.2)
	for i = 0, 4 do
		local lado = 7.6 - i * 1.45
		local y = 3.4 + i * 2.1
		for g = 0, 1 do -- dois quadrados girados formam uma estrela de oito pontas
			local p = f.bloco({ lado, 1.5, lado }, 0, y + g * 0.12, 0, g == 0 and tons[1] or tons[2], Enum.Material.Grass, { 0, i * 14 + g * 45, 0 })
			p.Name = "Folha"
			p.CastShadow = g == 0
		end
		local topo = f.bloco({ lado * 0.72, 0.5, lado * 0.72 }, 0, y + 0.98, 0, o.neve and NEVE or tons[3], o.neve and Enum.Material.Snow or Enum.Material.Grass, { 0, i * 14 + 22, 0 })
		topo.Name = "Folha"
	end
	f.bloco({ 0.9, 1.6, 0.9 }, 0, 13.6, 0, o.neve and NEVE or tons[3], nil, { 0, 45, 0 }).Name = "Folha"
end

function PECAS.salgueiro(f, o)
	local tons = o.paleta or Kit.PALETAS.limao
	f.galho({ 0, 0, 0 }, { -0.7, 4, 0 }, 1.5)
	f.galho({ -0.7, 3.8, 0 }, { 0.3, 8, 0 }, 1.1)
	f.copa(0.2, 9.4, 0, 3.6, tons, 6)
	for i = 1, 11 do -- cortina de ramos
		local a = LADO * i / 11
		local altura = f.sorte:NextNumber(3.4, 6)
		local p = f.bloco({ 0.75, altura, 0.3 }, 0.2 + math.cos(a) * 4, 9.2 - altura / 2, math.sin(a) * 4, tons[i % 3 + 1], Enum.Material.Grass, { 0, 90 - math.deg(a), 0 })
		p.Name = "Folha"
	end
end

function PECAS.arbusto(f, o)
	local tons = o.paleta or Kit.PALETAS.verde
	f.copa(0, 1.1, 0, 1.6, tons, 4)
	for i = 1, 5 do
		local a = LADO * i / 5
		f.bola(0.4, math.cos(a) * 1.35, 1.6 + i % 2 * 0.6, math.sin(a) * 1.35, o.flor or rgb(255, 250, 235))
	end
end

function PECAS.samambaia(f, o)
	local tons = o.paleta or Kit.PALETAS.verde
	for i = 1, 8 do
		local a, giro = LADO * i / 8, 360 * i / 8
		local c, s = math.cos(a), math.sin(a)
		-- cada folha sobe e depois cai
		f.bloco({ 1.5, 0.12, 0.62 }, c * 0.62, 0.62, s * 0.62, tons[2], Enum.Material.Grass, { 0, -giro, 42 }).Name = "Folha"
		f.bloco({ 1.4, 0.12, 0.42 }, c * 1.75, 0.95, s * 1.75, tons[i % 2 + 2], Enum.Material.Grass, { 0, -giro, -20 }).Name = "Folha"
	end
end

function PECAS.margaridas(f, o)
	for i = 1, 5 do
		local a = LADO * i / 5
		local r, h = f.sorte:NextNumber(0.4, 1.5), f.sorte:NextNumber(0.9, 1.7)
		local x, z = math.cos(a) * r, math.sin(a) * r
		f.bloco({ 0.1, h, 0.1 }, x, h / 2, z, rgb(92, 160, 78))
		f.disco(0.85, 0.12, x, h, z, o.flor or rgb(255, 255, 255))
		f.bola(0.32, x, h + 0.08, z, rgb(255, 204, 58))
	end
end

function PECAS.capim(f, o)
	local tons = o.paleta or Kit.PALETAS.verde
	for i = 1, 7 do
		local a = LADO * i / 7
		local h = f.sorte:NextNumber(0.9, 1.9)
		local p = f.bloco({ 0.2, h, 0.09 }, math.cos(a) * 0.45, h / 2 - 0.05, math.sin(a) * 0.45, tons[i % 3 + 1], Enum.Material.Grass, { math.sin(a) * 16, 0, -math.cos(a) * 16 })
		p.Name = "Folha"
	end
end

function PECAS.tronco(f)
	f.galho({ -2.8, 0.85, 0 }, { 2.8, 0.85, 0 }, 1.8)
	for _, x in { -2.83, 2.83 } do
		f.peca(Enum.PartType.Cylinder, { 0.08, 1.5, 1.5 }, x, 0.85, 0, MADEIRA_CLARA, Enum.Material.Wood)
		f.peca(Enum.PartType.Cylinder, { 0.1, 0.95, 0.95 }, x * 1.004, 0.85, 0, rgb(58, 38, 36))
	end
	f.galho({ 0.8, 1.3, 0 }, { 1.7, 2.5, 0.5 }, 0.5)
	f.bola(1.2, -1.2, 1.4, 0.1, rgb(104, 160, 74), Enum.Material.Grass)
	f.bola(0.9, -0.3, 1.5, -0.2, rgb(138, 186, 84), Enum.Material.Grass)
end

function PECAS.caminho(f)
	for i = -2, 2 do -- pedras em curva suave
		f.disco(f.sorte:NextNumber(1.7, 2.3), 0.22, math.sin(i * 0.9) * 0.9, 0.08, i * 2.1, i % 2 == 0 and rgb(226, 205, 168) or rgb(208, 184, 148), Enum.Material.Sandstone)
	end
end

function PECAS.pedra(f, o)
	local cor = o.cor or rgb(138, 142, 160)
	f.bloco({ 3, 2.2, 2.5 }, 0, 0.9, 0, cor, Enum.Material.Slate, { 6, 20, 8 }).CastShadow = true
	f.bloco({ 1.8, 1.4, 1.7 }, 1.6, 0.5, 0.9, cor:Lerp(rgb(40, 40, 60), 0.18), Enum.Material.Slate, { -8, 50, 0 })
	f.bloco({ 1.9, 0.35, 1.6 }, -0.1, 2, 0, rgb(126, 176, 86), Enum.Material.Grass, { 6, 20, 8 })
end

function PECAS.cogumelos(f, o)
	for i, dados in { { 0, 0, 1.9 }, { 1.3, 0.5, 1.2 }, { -0.9, 0.9, 0.9 } } do
		local x, z, h = dados[1], dados[2], dados[3]
		f.disco(h * 0.32, h, x, h / 2, z, rgb(250, 240, 222))
		f.disco(h * 1.15, h * 0.3, x, h, z, o.cor or rgb(232, 72, 78))
		f.disco(h * 0.75, h * 0.22, x, h * 1.22, z, o.cor or rgb(232, 72, 78))
		f.disco(h * 0.28, 0.06, x + h * 0.12, h * 1.34, z, rgb(255, 255, 255))
	end
end

function Kit.nomes()
	local lista = {}
	for nome in PECAS do
		table.insert(lista, nome)
	end
	table.sort(lista)
	return lista
end

function Kit.criar(nome, chao, opcoes)
	opcoes = opcoes or {}
	assert(PECAS[nome], "Kit: não existe a peça " .. tostring(nome))
	local f = montar(nome, chao, opcoes)
	PECAS[nome](f, opcoes)
	f.modelo.Parent = opcoes.pai or workspace
	return f.modelo
end

-- Ilha flutuante com grama, terra e as peças pedidas: { { "carvalho", x, z, opcoes }, ... }
function Kit.ilha(chao, raio, conteudo, opcoes)
	opcoes = opcoes or {}
	local pasta = Instance.new("Folder")
	pasta.Name = "Ilha"
	local f = montar("Chao", chao, {})
	local terra = opcoes.terra or rgb(134, 92, 68)
	f.disco(raio * 2, 0.9, 0, -0.45, 0, opcoes.grama or rgb(122, 190, 88), opcoes.material or Enum.Material.Grass).CastShadow = true
	f.disco(raio * 1.86, 1.6, 0, -1.7, 0, terra, Enum.Material.Ground)
	f.disco(raio * 1.35, 2.2, raio * 0.08, -3.6, 0, terra:Lerp(rgb(30, 20, 40), 0.18), Enum.Material.Ground)
	f.disco(raio * 0.7, 2.4, raio * 0.02, -5.9, raio * 0.05, terra:Lerp(rgb(30, 20, 40), 0.36), Enum.Material.Ground)
	f.modelo.Parent = pasta
	for i, item in conteudo do
		local o = table.clone(item[4] or {})
		o.pai = pasta
		o.semente = o.semente or (opcoes.semente or 1) * 31 + i
		Kit.criar(item[1], Vector3.new(chao.X + item[2], chao.Y, chao.Z + item[3]), o)
	end
	pasta.Parent = opcoes.pai or workspace
	return pasta
end

---------------------------------------------------------------- raios
-- Opções: cor, pai, grossura, duracao. Cada raio acende uma vez e apaga aos poucos, sem piscar.
Kit.raio = {}
local sorte = Random.new()

local function risco(pasta, a, b, grossura, cor, brilho)
	local meio = Vector3.new((a.X + b.X) / 2, (a.Y + b.Y) / 2, (a.Z + b.Z) / 2)
	local comprimento = math.sqrt((b.X - a.X) ^ 2 + (b.Y - a.Y) ^ 2 + (b.Z - a.Z) ^ 2)
	for camada = 1, 2 do -- miolo claro e halo colorido
		local g = camada == 1 and grossura or grossura * 2.3
		local p = Instance.new("Part")
		p.Name = "Raio"
		p.Size = Vector3.new(g, g, comprimento + g * 0.5)
		p.CFrame = CFrame.lookAt(meio, b)
		p.Color = camada == 1 and cor:Lerp(rgb(255, 255, 255), 0.75) or cor
		p.Material = Enum.Material.Neon
		p.Transparency = camada == 1 and 0 or brilho
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Parent = pasta
	end
end

local function ziguezague(pasta, a, b, partes, desvio, grossura, cor, comRamos, ponta)
	local anterior = a
	for i = 1, partes do
		local t = i / partes
		local d = i == partes and 0 or desvio
		local ponto = Vector3.new(
			a.X + (b.X - a.X) * t + sorte:NextNumber(-d, d),
			a.Y + (b.Y - a.Y) * t + sorte:NextNumber(-d, d) * 0.4,
			a.Z + (b.Z - a.Z) * t + sorte:NextNumber(-d, d)
		)
		risco(pasta, anterior, ponto, grossura * (1.2 - t * (1.2 - ponta)), cor, 0.6)
		if comRamos and i % 2 == 0 and i < partes then
			local r = desvio * 1.6
			local fim = Vector3.new(ponto.X + sorte:NextNumber(-r, r), ponto.Y + (b.Y - a.Y) / partes * 0.8, ponto.Z + sorte:NextNumber(-r, r))
			risco(pasta, ponto, fim, grossura * 0.4, cor, 0.7)
		end
		anterior = ponto
	end
end

local function comecar(opcoes)
	local pasta = Instance.new("Folder")
	pasta.Name = "EfeitoRaio"
	pasta.Parent = opcoes.pai or workspace
	return pasta
end

local function luzDoRaio(pasta, onde, cor)
	local p = Instance.new("Part")
	p.Name = "Luz"
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.Position = onde
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	local l = Instance.new("PointLight")
	l.Color = cor
	l.Range = 24
	l.Brightness = 2.5
	l.Parent = p
	p.Parent = pasta
	TweenService:Create(l, TweenInfo.new(0.5), { Brightness = 0 }):Play()
end

local function apagar(pasta, duracao)
	for _, p in pasta:GetChildren() do
		if p.Name == "Raio" or p.Name == "Anel" then
			TweenService:Create(p, TweenInfo.new(duracao, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
		end
	end
	task.delay(duracao + 0.1, function()
		pasta:Destroy()
	end)
end

local function anel(pasta, onde, de, ate, segundos, cor)
	local p = Instance.new("Part")
	p.Name = "Anel"
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(0.12, de, de)
	p.Position = Vector3.new(onde.X, onde.Y + 0.1, onde.Z)
	p.Orientation = Vector3.new(0, 0, 90)
	p.Color = cor
	p.Material = Enum.Material.Neon
	p.Transparency = 0.55
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Parent = pasta
	TweenService:Create(p, TweenInfo.new(segundos, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(0.12, ate, ate) }):Play()
end

local AZUL = rgb(110, 190, 255)

-- Cai do céu. Com aviso = segundos, um círculo cresce no chão antes (use quando o raio for perigoso).
function Kit.raio.queda(onde, opcoes)
	opcoes = opcoes or {}
	local cor = opcoes.cor or AZUL
	local pasta = comecar(opcoes)
	task.spawn(function()
		if opcoes.aviso then
			anel(pasta, onde, 1, opcoes.raio or 8, opcoes.aviso, cor)
			task.wait(opcoes.aviso)
		end
		local altura = opcoes.altura or 45
		local topo = Vector3.new(onde.X + sorte:NextNumber(-6, 6), onde.Y + altura, onde.Z + sorte:NextNumber(-6, 6))
		ziguezague(pasta, topo, onde, 11, altura / 15, opcoes.grossura or 0.42, cor, true, 0.7)
		luzDoRaio(pasta, Vector3.new(onde.X, onde.Y + 3, onde.Z), cor)
		if opcoes.aoCair then
			opcoes.aoCair()
		end
		apagar(pasta, opcoes.duracao or 0.45)
	end)
	return pasta
end

-- Raios saindo do chão em círculo: vitória, habilidade especial, moeda rara.
function Kit.raio.explosao(onde, opcoes)
	opcoes = opcoes or {}
	local cor = opcoes.cor or AZUL
	local raio, quantos = opcoes.raio or 6, opcoes.quantos or 6
	local pasta = comecar(opcoes)
	anel(pasta, onde, 1, raio * 2.2, 0.35, cor)
	local inicio = sorte:NextNumber(0, LADO)
	for i = 1, quantos do
		local a = inicio + LADO * i / quantos
		local ponta = Vector3.new(onde.X + math.cos(a) * raio, onde.Y + raio * sorte:NextNumber(0.9, 1.5), onde.Z + math.sin(a) * raio)
		local pe = Vector3.new(onde.X + math.cos(a) * raio * 0.35, onde.Y, onde.Z + math.sin(a) * raio * 0.35)
		ziguezague(pasta, pe, ponta, 6, raio * 0.2, opcoes.grossura or 0.28, cor, true, 0.25)
	end
	luzDoRaio(pasta, Vector3.new(onde.X, onde.Y + 2, onde.Z), cor)
	apagar(pasta, opcoes.duracao or 0.6)
	return pasta
end

-- Salta de um ponto a outro: { ponto1, ponto2, ponto3, ... }
function Kit.raio.corrente(pontos, opcoes)
	opcoes = opcoes or {}
	local cor = opcoes.cor or AZUL
	local pasta = comecar(opcoes)
	for i = 2, #pontos do
		ziguezague(pasta, pontos[i - 1], pontos[i], 7, 0.9, opcoes.grossura or 0.2, cor, false, 0.8)
	end
	apagar(pasta, opcoes.duracao or 0.4)
	return pasta
end

-- Pequenos arcos em volta de um ponto, uma vez: carregar poder, item elétrico.
function Kit.raio.aura(onde, opcoes)
	opcoes = opcoes or {}
	local raio = opcoes.raio or 2.6
	local pasta = comecar(opcoes)
	for i = 1, opcoes.quantos or 4 do
		local a = LADO * i / (opcoes.quantos or 4) + sorte:NextNumber(-0.4, 0.4)
		local b = a + 0.9
		ziguezague(
			pasta,
			Vector3.new(onde.X + math.cos(a) * raio, onde.Y + sorte:NextNumber(0.3, 1.5), onde.Z + math.sin(a) * raio),
			Vector3.new(onde.X + math.cos(b) * raio, onde.Y + sorte:NextNumber(2.5, 5), onde.Z + math.sin(b) * raio),
			5, 0.5, opcoes.grossura or 0.13, opcoes.cor or AZUL, false, 0.4
		)
	end
	apagar(pasta, opcoes.duracao or 0.35)
	return pasta
end

return Kit
