--!nonstrict
--[[
VALE DOS LAMPIÕES: mapa original montado em 6 passos, do bloco simples ao pôr do sol.

require(ReplicatedStorage.Vale).montar(6)   -- 0 = só blocos ... 6 = pronto
1 formas  2 materiais  3 natureza  4 água  5 céu  6 luzes
]]
local Kit = require(game:GetService("ReplicatedStorage"):WaitForChild("KitVisual"))

local Vale = {}
local rgb = Color3.fromRGB
local M = Enum.Material
local V3 = Vector3.new

local PEDRA, PEDRA_ESCURA, PEDRA_CLARA = rgb(134, 128, 132), rgb(98, 92, 102), rgb(166, 158, 154)
local MADEIRA, MADEIRA_ESCURA = rgb(122, 82, 58), rgb(74, 50, 42)
local PAPEL, FOGO = rgb(236, 208, 158), rgb(255, 158, 62)
local CINZA = rgb(176, 178, 184)
local TELHA, TELHA_CLARA, REBOCO = rgb(46, 92, 104), rgb(66, 122, 130), rgb(214, 190, 158)

Vale.INICIO = V3(0, 3.2, 60) -- onde o jogador nasce
Vale.QUEDAS = { { x = -8, largura = 26 }, { x = 30, largura = 28 } } -- cachoeiras no paredão do fundo
Vale.TOPO, Vale.FUNDO = 50, -88

-- Caminho de pedras do cais até a ilha da cerejeira: x, z
Vale.PEDRAS = { { 3, 36 }, { 9, 29 }, { 14, 21 }, { 21, 15 }, { 28, 9 } }
Vale.ILHA = V3(37, 1.4, 0)
Vale.COLUNAS = { -64, 64 } -- colunas de pedra que seguram a ponte, com escada em volta
Vale.TOPO_DA_COLUNA = 44.7
-- Casas penduradas no paredão: ângulo em volta do vale (0 = cachoeiras), altura e tamanho
Vale.CASAS = { { 50, 24, 1 }, { 65, 35, 0.9 }, { 111, 21, 1.05 }, { 129, 31, 0.95 }, { -57, 33, 0.95 }, { -70, 20, 1.05 }, { -110, 30, 1 }, { -128, 19, 0.9 } }
-- Vaga-lumes dourados, escondidos: um por canto do vale
Vale.VAGALUMES = { V3(0, 43.5, -6), V3(-43, 7, -64), V3(39.5, 5.5, -7), V3(0, 0.6, 50), V3(65.5, 34, 47.4) }

-- Acende ou apaga uma peça de luz. O jogo muda o vale inteiro só com isto.
local LUZ = {
	Luz = { rgb(255, 146, 58), rgb(150, 132, 112), M.Fabric },
	Janela = { rgb(255, 176, 84), rgb(58, 52, 66), M.Glass },
	Lampada = { rgb(255, 214, 140), rgb(128, 122, 124), M.SmoothPlastic },
	Olho = { rgb(255, 168, 66), rgb(84, 78, 88), M.Slate },
}
function Vale.luz(p, aceso)
	local d = LUZ[p.Name]
	if d then
		p.Color = if aceso then d[1] else d[2]
		p.Material = if aceso then M.Neon else d[3]
		local l = p:FindFirstChildOfClass("PointLight")
		if l then
			l.Enabled = aceso
		end
	end
end

function Vale.montar(passo)
	passo = passo or 6
	local antigo = workspace:FindFirstChild("Vale")
	if antigo then
		antigo:Destroy()
	end
	local vale = Instance.new("Folder")
	vale.Name = "Vale"
	local sorte = Random.new(77)
	local terreno = workspace.Terrain
	terreno:Clear()

	local function pasta(nome)
		local f = Instance.new("Folder")
		f.Name = nome
		f.Parent = vale
		return f
	end
	local function peca(pai, forma, tamanho, onde, cor, material, giro, solida)
		local p = Instance.new("Part")
		p.Name = "Peca"
		if forma ~= "Elipse" then
			p.Shape = Enum.PartType[forma]
		else -- bola achatada
			local malha = Instance.new("SpecialMesh")
			malha.MeshType = Enum.MeshType.Sphere
			malha.Parent = p
		end
		p.Size = tamanho
		p.Position = onde
		if giro then
			p.Orientation = giro
		end
		p.Color = if passo == 1 then CINZA else cor
		p.Material = if passo < 2 then M.SmoothPlastic else (material or M.SmoothPlastic)
		p.Anchored = true
		p.CanCollide = solida == true
		p.CanTouch = false
		p.CanQuery = solida == true
		p.Parent = pai
		return p
	end
	-- barra de a até b
	local function barra(pai, a, b, altura, largura, cor, material, solida)
		local dx, dy, dz = b.X - a.X, b.Y - a.Y, b.Z - a.Z
		local c = math.sqrt(dx * dx + dy * dy + dz * dz)
		return peca(pai, "Block", V3(c, altura, largura), V3((a.X + b.X) / 2, (a.Y + b.Y) / 2, (a.Z + b.Z) / 2), cor, material, V3(0, math.deg(math.atan2(-dz, dx)), math.deg(math.asin(dy / c))), solida)
	end

	local lampioes = {}
	for i = 1, 46 do -- espalhados pelo lago, longe do caminho
		for _ = 1, 40 do
			local x, z = sorte:NextNumber(-58, 62), sorte:NextNumber(-70, 40)
			local livre = (x / 62) ^ 2 + (z / 76) ^ 2 < 1 and (x + 31) ^ 2 + (z + 50) ^ 2 > 22 ^ 2 and (x - 37) ^ 2 + z ^ 2 > 17 ^ 2 and not (math.abs(x) < 9 and z > 26)
			for _, p in Vale.PEDRAS do
				livre = livre and (x - p[1]) ^ 2 + (z - p[2]) ^ 2 > 49
			end
			for _, l in lampioes do
				livre = livre and (x - l.x) ^ 2 + (z - l.z) ^ 2 > 49
			end
			if livre then
				table.insert(lampioes, { x = x, z = z, e = sorte:NextNumber(0.75, 1.35), giro = sorte:NextNumber(-40, 40) })
				break
			end
		end
	end

	---------------------------------------------------------------- 0: só blocos
	if passo == 0 then
		local b = pasta("Blocos")
		local function bloco(t, o, c, giro)
			return peca(b, "Block", t, o, c, nil, giro, true)
		end
		bloco(V3(260, 2, 240), V3(0, -1, 0), rgb(48, 148, 232))
		bloco(V3(220, Vale.TOPO, 12), V3(0, Vale.TOPO / 2, Vale.FUNDO - 8), rgb(150, 108, 72))
		bloco(V3(220, 3, 14), V3(0, Vale.TOPO + 1.5, Vale.FUNDO - 8), rgb(92, 176, 72))
		for _, lado in { -1, 1 } do
			bloco(V3(16, 46, 150), V3(lado * 92, 23, -10), rgb(150, 108, 72))
			bloco(V3(12, 46, 12), V3(lado * 62, 23, -6), rgb(150, 108, 72))
		end
		bloco(V3(12, 60, 14), V3(11, 30, Vale.FUNDO), rgb(150, 108, 72))
		for _, q in Vale.QUEDAS do
			for i = 1, 6 do
				bloco(V3(q.largura / 6, Vale.TOPO, 3), V3(q.x + (i - 3.5) * q.largura / 6, Vale.TOPO / 2, Vale.FUNDO + i % 2), i % 2 == 0 and rgb(150, 208, 250) or rgb(196, 230, 255))
			end
		end
		bloco(V3(20, 26, 16), V3(-34, 17, -50), rgb(164, 166, 174), V3(0, 24, 0))
		bloco(V3(18, 14, 15), V3(-34, 37, -50), rgb(182, 184, 192), V3(0, 24, 0))
		bloco(V3(26, 4, 22), V3(-34, 2, -50), rgb(130, 132, 140), V3(0, 24, 0))
		bloco(V3(3, 3, 1), V3(-26.5, 38, -44.6), rgb(40, 40, 50), V3(0, 24, 0))
		bloco(V3(3, 3, 1), V3(-34.5, 38, -41), rgb(40, 40, 50), V3(0, 24, 0))
		for _, l in lampioes do
			bloco(V3(3.6 * l.e, 4.6 * l.e, 3.6 * l.e), V3(l.x, 2.3 * l.e, l.z), rgb(246, 176, 58), V3(0, l.giro, 0))
		end
		for x = -56, 56, 8 do
			bloco(V3(6, 0.8, 7), V3(x, 40 + (x / 56) ^ 2 * 5, -6), rgb(110, 74, 50))
		end
		bloco(V3(10, 2, 26), V3(0, 2, 54), rgb(150, 100, 64))
		bloco(V3(24, 3, 22), V3(37, 0, 0), rgb(92, 176, 72))
		bloco(V3(3, 10, 3), V3(38, 6, 0), rgb(110, 74, 50))
		bloco(V3(12, 9, 12), V3(38, 14, 0), rgb(246, 150, 190))
		for _, p in Vale.PEDRAS do
			bloco(V3(5, 2, 5), V3(p[1], 0.6, p[2]), rgb(164, 166, 174))
		end
		vale.Parent = workspace
		return vale
	end

	---------------------------------------------------------------- 1 e 2: formas e materiais
	local rocha = if passo == 1 then M.Concrete else M.Rock
	local grama = if passo == 1 then M.Concrete elseif passo == 2 then M.Ground else M.Grass
	local terra = if passo == 1 then M.Concrete else M.Ground
	local function coluna(x, z, topo, raio, comGrama)
		terreno:FillCylinder(CFrame.new(x, topo / 2 - 8, z), topo + 16, raio, rocha)
		for _ = 1, 3 do -- saliências, para a parede não ficar lisa
			local a, y = sorte:NextNumber(0, math.pi * 2), sorte:NextNumber(0.1, 0.86) * topo
			terreno:FillBall(V3(x + math.cos(a) * raio * 0.75, y, z + math.sin(a) * raio * 0.75), raio * sorte:NextNumber(0.4, 0.62), rocha)
		end
		if comGrama then
			terreno:FillCylinder(CFrame.new(x, topo + 1, z), 5, raio + 1.5, grama)
		end
	end
	-- fundo do lago e margem
	terreno:FillBlock(CFrame.new(0, -16, 0), V3(250, 8, 240), if passo == 1 then M.Concrete else M.Mud)
	if passo >= 4 then
		terreno:FillBlock(CFrame.new(0, -6, 0), V3(230, 12, 220), M.Water)
	else
		peca(vale, "Block", V3(230, 0.4, 220), V3(0, -0.2, 0), rgb(66, 128, 168)).Name = "AguaLisa"
	end
	for i = 0, 63 do -- anel de paredão em volta do vale
		local a = math.pi * 2 * i / 64
		local x, z = math.sin(a) * 98, -math.cos(a) * 100
		local fundo = z < -70
		local topo = if fundo then Vale.TOPO else sorte:NextNumber(38, 58) - math.max(0, z) * 0.14
		if not (fundo and x > -26 and x < 50) then
			coluna(x, z, topo, 11, true)
		end
		local m = sorte:NextNumber(0.74, 0.82) -- margem baixa
		if not (z < -40 and x > -30 and x < 52) then
			terreno:FillBall(V3(x * m, -5, z * m), 9.5, terra)
			terreno:FillBall(V3(x * (m + 0.05), -3.5, z * (m + 0.05)), 9, grama)
		end
	end
	for x = -26, 50, 7 do -- parede atrás das cachoeiras
		coluna(x, Vale.FUNDO - 14, Vale.TOPO - 3, 9, false)
		terreno:FillBlock(CFrame.new(x, Vale.TOPO - 2, Vale.FUNDO - 18), V3(8, 6, 18), rocha)
	end
	for _, q in Vale.QUEDAS do -- margens de pedra dos lados de cada queda
		for _, lado in { -1, 1 } do
			local x = q.x + lado * (q.largura / 2 + 4)
			if math.abs(x - 11) > 7 then
				coluna(x, Vale.FUNDO - 2, Vale.TOPO + 3, 6.5, true)
			end
		end
	end
	coluna(11, Vale.FUNDO + 1, 61, 6.4, true) -- pilar no meio
	for _, x in Vale.COLUNAS do -- apoios da ponte, lisos para a escada encaixar
		terreno:FillCylinder(CFrame.new(x, 13.5, -6), 59, 9, rocha)
		terreno:FillCylinder(CFrame.new(x, Vale.TOPO_DA_COLUNA - 1.5, -6), 3, 10, grama)
	end
	terreno:FillCylinder(CFrame.new(Vale.ILHA.X, -5, Vale.ILHA.Z), 12, 12, terra)
	terreno:FillCylinder(CFrame.new(Vale.ILHA.X, 0, Vale.ILHA.Z), 4, 13, grama)
	terreno:FillBall(V3(-31, -10, -50), 21, rocha)
	terreno:FillCylinder(CFrame.new(0, -2, 78), 9, 20, grama) -- chão atrás do cais

	-- cachoeiras: tiras em curva, com fios que o jogo faz descer
	local quedas = pasta("Cachoeiras")
	for _, q in Vale.QUEDAS do
		local n = math.floor(q.largura / 1.6)
		for i = 0, n do
			local t = i / n * 2 - 1
			local x, z = q.x + t * q.largura / 2, Vale.FUNDO + 3 - t * t * 3 + sorte:NextNumber(-0.5, 0.5)
			local tom = sorte:NextNumber(0, 1)
			local topo = Vale.TOPO + 0.6
			local p = peca(quedas, "Block", V3(2.1, topo + 2, 1.4), V3(x, topo / 2 - 1, z), rgb(138, 190, 222):Lerp(rgb(226, 242, 252), tom), M.Glass)
			p.Transparency = if passo >= 2 then 0.12 else 0
			p.Name = "Tira"
			peca(quedas, "Block", V3(2.1, 1.2, 9), V3(x, topo, z - 4.4), rgb(176, 214, 236), M.Glass)
			if passo >= 2 and i % 2 == 0 then
				for _ = 1, 2 do
					local fio = peca(quedas, "Block", V3(sorte:NextNumber(0.3, 0.8), sorte:NextNumber(7, 15), 0.3), V3(x + sorte:NextNumber(-0.6, 0.6), sorte:NextNumber(8, topo - 8), z + 0.9), rgb(248, 253, 255), M.SmoothPlastic)
					fio.Name = "Fio"
					fio.Transparency = 0.25
					fio.CastShadow = false
				end
			end
		end
		for i = 0, 11 do -- espuma
			local t = i / 11 * 2 - 1
			local d = sorte:NextNumber(4, 7.5)
			local e = peca(quedas, "Elipse", V3(d, d * 0.62, d * 0.8), V3(q.x + t * q.largura / 2, 0.5, Vale.FUNDO + 6.5 - t * t * 3), rgb(240, 249, 255), M.SmoothPlastic)
			e.Name = "Espuma"
			e.Transparency = if passo >= 2 then 0.15 else 0
		end
	end

	-- guardião: coruja de pedra. Tudo em coordenadas dela, girado para olhar o cais.
	local coruja = pasta("Coruja")
	local G = 24
	local cg, sg = math.cos(math.rad(G)), math.sin(math.rad(G))
	local function lugar(x, y, z)
		return V3(-31 + x * cg + z * sg, 6 + y, -50 - x * sg + z * cg)
	end
	local function c(forma, tx, ty, tz, x, y, z, cor, material, rx, ry, rz, solida)
		return peca(coruja, forma, V3(tx, ty, tz), lugar(x, y, z), cor, material or M.Slate, V3(rx or 0, (ry or 0) + G, rz or 0), solida)
	end
	c("Cylinder", 6, 31, 31, 0, 0, 0, PEDRA_ESCURA, M.Cobblestone, 0, 0, 90, true)
	c("Cylinder", 2, 27, 27, 0, 4, 0, PEDRA_CLARA, M.Slate, 0, 0, 90, true)
	for i = 0, 15 do -- blocos em volta da base, alguns tortos
		local a = math.pi * 2 * i / 16
		c("Block", 4.4, 3 + i % 3 * 0.4, 1.4, math.sin(a) * 15, 0.6, math.cos(a) * 15, i % 2 == 0 and PEDRA or PEDRA_ESCURA, M.Slate, i % 5 == 0 and 5 or 0, math.deg(a), i % 4 == 0 and 4 or 0)
	end
	c("Elipse", 22, 27, 19, 0, 17, 0, PEDRA, nil, 0, 0, 0, true)
	c("Elipse", 17, 22, 10, 0, 15.5, 5.6, PEDRA_CLARA)
	for fila = 0, 5 do -- penas do peito
		local y = 23 - fila * 2.8
		local meia = ({ 5, 6.6, 7.4, 7.2, 6.2, 4.4 })[fila + 1]
		for i = -2, 2 do
			local x = (i + (fila % 2) * 0.5) * meia / 2.4
			local fundo = math.sqrt(math.max(0, 1 - (x / 8.8) ^ 2 - ((y - 15.5) / 11.4) ^ 2))
			c("Elipse", 3.5, 4, 1.5, x, y, 5.4 + 5.2 * fundo, (i + fila) % 2 == 0 and PEDRA or PEDRA_CLARA, nil, -(y - 15.5) * 3, x * 5, 0)
		end
	end
	for _, l in { -1, 1 } do
		c("Elipse", 7, 23, 16, l * 10.4, 16.5, -0.6, PEDRA_ESCURA, nil, 6, 0, l * 7)
		for i = 0, 4 do -- penas da asa em camadas
			c("Elipse", 1.8, 9 - i * 0.4, 4.4, l * (13.2 - i * 0.22), 19.5 - i * 3.3, 4 - i * 2.3, i % 2 == 0 and PEDRA or PEDRA_CLARA, nil, 18, 0, l * 9)
		end
		c("Elipse", 6, 3.4, 8, l * 4.8, 5.8, 7.4, PEDRA_ESCURA)
		for i = -1, 1 do
			c("Elipse", 1.7, 2, 4.4, l * 4.8 + i * 1.9, 5.6, 11, PEDRA_CLARA, nil, 12, i * 12, 0)
		end
		-- olhos em anéis
		c("Cylinder", 1.8, 9.4, 9.4, l * 4.4, 34.4, 7.2, PEDRA_CLARA, nil, 0, 90 - l * 12, 0)
		c("Cylinder", 1.8, 7.2, 7.2, l * 4.5, 34.4, 7.8, PEDRA_ESCURA, nil, 0, 90 - l * 12, 0)
		local olho = c("Cylinder", 1.8, 5, 5, l * 4.6, 34.4, 8.4, rgb(84, 78, 88), M.Slate, 0, 90 - l * 12, 0)
		olho.Name = "Olho"
		if passo >= 6 then
			Vale.luz(olho, true)
		end
		c("Cylinder", 1.8, 2, 2, l * 4.6, 34.4, 8.8, rgb(36, 30, 40), nil, 0, 90 - l * 12, 0)
		c("Block", 9.6, 2, 3, l * 4.6, 39.2, 7.4, PEDRA_ESCURA, nil, -10, -l * 10, l * 24) -- sobrancelha
		for i = 0, 2 do -- orelhas
			c("Elipse", 4.6 - i, 6.4 + i * 1.4, 3.4 - i * 0.7, l * (7 + i * 1.2), 41 + i * 2, 0.6 - i * 0.3, i == 1 and PEDRA_CLARA or PEDRA, nil, 0, 0, -l * (20 + i * 4))
		end
	end
	Vale.palpebras = {}
	if passo >= 6 then
		for _, l in { -1, 1 } do
			local tampa = c("Elipse", 6.2, 6.2, 3.6, l * 4.6, 34.4, 8.7, PEDRA, nil, 0, l * 12, 0)
			local cilio = c("Block", 4.8, 0.4, 0.6, l * 4.7, 33.4, 10.3, PEDRA_ESCURA, nil, 0, l * 12, l * 6)
			for _, p in { tampa, cilio } do
				p.Name = "Palpebra"
				p.Transparency = 1
				table.insert(Vale.palpebras, { peca = p, tamanho = p.Size, onde = p.Position })
			end
		end
	end
	c("Elipse", 21, 17, 17, 0, 34, 0, PEDRA, nil, 0, 0, 0, true)
	c("Block", 2.9, 2.9, 3.6, 0, 31.6, 8.8, rgb(178, 138, 84), M.Slate, 26, 0, 45) -- bico
	c("Elipse", 1.9, 4, 2, 0, 29.9, 9.6, rgb(150, 112, 70), nil, 18)
	for i, r in { { -4.2, 22, 9.6, 34 }, { -2.6, 19.4, 10.6, -28 }, { -4, 17, 10.6, 30 }, { 6, 38.4, 6.6, -30 } } do -- rachaduras
		if passo >= 2 then
			c("Block", 0.35, 3.6, 0.5, r[1], r[2], r[3], rgb(52, 46, 56), nil, 0, 0, r[4]).Name = "Rachadura" .. i
		end
	end

	-- lampiões
	local grupo = pasta("Lampioes")
	local function lampiao(x, y, z, e, giro, naAgua)
		local m = Instance.new("Model")
		m.Name = naAgua and "Flutua" or "Lampiao"
		m.Parent = grupo
		local cs, sn = math.cos(math.rad(giro)), math.sin(math.rad(giro))
		local function q(forma, tx, ty, tz, px, py, pz, cor, material, rz, ry)
			return peca(m, forma, V3(tx * e, ty * e, tz * e), V3(x + (px * cs + pz * sn) * e, y + py * e, z + (-px * sn + pz * cs) * e), cor, material, V3(0, giro + (ry or 0), rz or 0))
		end
		if naAgua then -- jangada de toras
			for i = -1, 1 do
				q("Cylinder", 5.2, 0.95, 0.95, 0, 0.2, i * 1.75, MADEIRA, M.Wood).CanCollide = true
			end
		end
		local luz = q("Block", 2.7, 3.7, 2.7, 0, 2.75, 0, PAPEL, M.Fabric)
		luz.Name = "Luz"
		luz.CastShadow = false
		for _, a in { -1, 1 } do
			for _, b in { -1, 1 } do
				q("Block", 0.3, 4.2, 0.3, a * 1.4, 2.75, b * 1.4, MADEIRA_ESCURA, M.Wood)
			end
			for _, h in { 0.85, 4.7 } do
				q("Block", 3.3, 0.32, 0.36, 0, h, a * 1.4, MADEIRA_ESCURA, M.Wood)
				q("Block", 0.36, 0.32, 3.3, a * 1.4, h, 0, MADEIRA_ESCURA, M.Wood)
			end
		end
		q("Block", 3.7, 0.3, 3.7, 0, 5, 0, MADEIRA, M.Wood)
		q("Block", 2.3, 0.4, 2.3, 0, 5.3, 0, MADEIRA_ESCURA, M.Wood)
		if passo >= 6 then
			local pl = Instance.new("PointLight")
			pl.Color = FOGO
			pl.Range = 15 * e
			pl.Brightness = 1.6
			pl.Shadows = false
			pl.Parent = luz
			Vale.luz(luz, true)
		end
	end
	for _, l in lampioes do
		lampiao(l.x, 0, l.z, l.e, l.giro, true)
	end

	-- cais
	local cais = pasta("Cais")
	for i = 0, 12 do
		peca(cais, "Block", V3(9 + sorte:NextNumber(-0.5, 0.5), 0.6, 1.8), V3(sorte:NextNumber(-0.2, 0.2), 2.4, 43 + i * 2), i % 3 == 0 and rgb(138, 96, 68) or MADEIRA, M.WoodPlanks, V3(0, sorte:NextNumber(-1.5, 1.5), 0), true)
	end
	for _, x in { -4, 4 } do
		peca(cais, "Block", V3(0.7, 0.7, 27), V3(x, 1.8, 55), MADEIRA_ESCURA, M.Wood)
		for _, z in { 43, 51, 59, 67 } do
			peca(cais, "Cylinder", V3(9, 1.1, 1.1), V3(x * 1.12, 0.4, z), MADEIRA_ESCURA, M.Wood, V3(0, 0, 90), true)
		end
	end
	lampiao(-4.4, 4.8, 43, 0.36, 8, false)
	lampiao(4.4, 4.8, 43, 0.36, -12, false)
	lampiao(-4.4, 4.8, 67, 0.36, 0, false)
	lampiao(4.4, 4.8, 67, 0.36, 20, false)

	-- pórtico no fim do cais: enquadra a coruja para quem chega
	local portico = pasta("Portico")
	for _, l in { -1, 1 } do
		peca(portico, "Cylinder", V3(17, 1.3, 1.3), V3(l * 6.2, 5.5, 44), rgb(150, 58, 46), M.Wood, V3(0, 0, 90), true)
		peca(portico, "Cylinder", V3(1.4, 2.1, 2.1), V3(l * 6.2, 2.4, 44), PEDRA_ESCURA, M.Slate, V3(0, 0, 90))
		peca(portico, "Block", V3(8.6, 0.6, 3.4), V3(l * 4.1, 15.3, 44), TELHA, M.Slate, V3(0, 0, l * 7))
		peca(portico, "Block", V3(1.4, 0.7, 3.8), V3(l * 8.6, 16, 44), TELHA_CLARA, M.Slate, V3(0, 0, l * 18))
		peca(portico, "Cylinder", V3(0.5, 1.5, 1.5), V3(l * 0.85, 12.6, 44.75), PEDRA_CLARA, M.Slate, V3(0, 90, 0)) -- olhinhos da coruja
		peca(portico, "Cylinder", V3(0.6, 0.6, 0.6), V3(l * 0.85, 12.6, 44.8), rgb(36, 30, 40), nil, V3(0, 90, 0))
	end
	peca(portico, "Block", V3(14.6, 0.9, 1.1), V3(0, 14.2, 44), rgb(150, 58, 46), M.Wood)
	peca(portico, "Block", V3(13.2, 0.7, 0.8), V3(0, 11, 44), rgb(126, 46, 40), M.Wood)
	peca(portico, "Block", V3(3.6, 2.6, 0.9), V3(0, 12.6, 44), MADEIRA_ESCURA, M.Wood)
	peca(portico, "Block", V3(0.5, 0.5, 0.5), V3(0, 11.9, 44.7), rgb(178, 138, 84), M.Slate, V3(0, 0, 45))
	for i, d in { { -7.5, 72, 2.6 }, { -10, 71, 2.1 }, { 8, 72.5, 2.4 } } do -- barris
		local tampa = 2.5 + d[3] * 1.1
		peca(portico, "Cylinder", V3(d[3] * 1.2, d[3], d[3]), V3(d[1], 2.5 + d[3] * 0.6, d[2]), MADEIRA, M.WoodPlanks, V3(0, i * 40, 90), true)
		peca(portico, "Cylinder", V3(0.3, d[3] * 1.05, d[3] * 1.05), V3(d[1], tampa, d[2]), rgb(70, 66, 74), M.Metal, V3(0, 0, 90))
		peca(portico, "Cylinder", V3(0.3, d[3] * 1.05, d[3] * 1.05), V3(d[1], 2.9, d[2]), rgb(70, 66, 74), M.Metal, V3(0, 0, 90))
	end

	-- vila: casas penduradas no paredão, com telhado azul contra a luz laranja
	local vila = pasta("Vila")
	for numero, d in Vale.CASAS do
		local casa = Instance.new("Model")
		casa.Name = "Casa" .. numero
		casa.Parent = vila
		local a, alto, e = math.rad(d[1]), d[2], d[3]
		local ox, oz = math.sin(a) * 84, -math.cos(a) * 84
		local ca, sa = math.cos(-a), math.sin(-a)
		local function onde(x, y, z)
			return V3(ox + (x * ca + z * sa) * e, alto + y * e, oz + (-x * sa + z * ca) * e)
		end
		local function k(forma, tx, ty, tz, x, y, z, cor, material, rx, ry, rz, solida)
			return peca(casa, forma, V3(tx * e, ty * e, tz * e), onde(x, y, z), cor, material, V3(rx or 0, d[1] * -1 + (ry or 0), rz or 0), solida)
		end
		k("Block", 13, 0.7, 11, 0, 0, 0, MADEIRA, M.WoodPlanks, 0, 0, 0, true)
		k("Block", 13.4, 0.5, 0.6, 0, -0.1, 5.4, MADEIRA_ESCURA, M.Wood)
		for _, l in { -1, 1 } do
			barra(casa, onde(l * 5, -0.4, 4.4), onde(l * 5, -9, -5.5), 0.8 * e, 0.8 * e, MADEIRA_ESCURA, M.Wood)
			for _, z in { -4.6, 1.8 } do
				k("Block", 0.7, 6.4, 0.7, l * 4.2, 3.4, z, MADEIRA_ESCURA, M.Wood)
			end
			k("Block", 0.4, 0.5, 6.4, l * 4.25, 3.4, -1.4, MADEIRA_ESCURA, M.Wood)
			for i = 0, 2 do -- empena
				k("Block", 8.2, 1.25, 5.8 - i * 2, 0, 6.9 + i * 1.2, -1.4, REBOCO, M.Plaster)
			end
			-- telhado: água da frente e de trás, com fileiras de telha
			k("Block", 11.4, 0.55, 6.6, 0, 8.35, -1.4 + l * 2.6, TELHA, M.Slate, l * 37)
			for i = 0, 3 do
				local r = 0.6 + i * 1.6
				k("Block", 11.6, 0.4, 0.55, 0, 10.65 - r * 0.6, -1.4 + l * r * 0.8, i % 2 == 0 and TELHA_CLARA or TELHA, M.Slate, l * 37)
			end
			for i = 0, 1 do -- guarda-corpo
				k("Block", 0.35, 2.6, 0.35, l * 6.1, 1.6, 4.9 - i * 5, MADEIRA_ESCURA, M.Wood)
			end
			k("Block", 0.3, 0.3, 9.6, l * 6.1, 2.8, 0.2, MADEIRA, M.Wood)
		end
		k("Block", 8.4, 6, 6.4, 0, 3.3, -1.4, REBOCO, M.Plaster, 0, 0, 0, true)
		k("Block", 11.9, 0.8, 1, 0, 10.75, -1.4, TELHA_CLARA, M.Slate)
		k("Block", 8.6, 0.55, 0.5, 0, 6.1, 1.85, MADEIRA_ESCURA, M.Wood)
		k("Block", 9, 0.3, 0.3, -1.6, 2.8, 4.9, MADEIRA, M.Wood)
		for _, x in { -2.8, 0.4, 2.9 } do
			k("Block", 0.35, 2.6, 0.35, x, 1.6, 4.9, MADEIRA_ESCURA, M.Wood)
		end
		k("Block", 2.5, 4.3, 0.3, -2, 2.45, 1.9, rgb(96, 50, 42), M.WoodPlanks)
		k("Ball", 0.35, 0.35, 0.35, -1.2, 2.4, 2.15, rgb(214, 172, 92), M.Metal)
		k("Block", 1.5, 3.2, 1.5, 2.6, 11, -3.4, PEDRA, M.Cobblestone) -- chaminé
		for i, j in { { 1.9, 3.7, 1.85, 0 }, { 4.25, 3.9, -1.4, 90 }, { -4.25, 3.9, -1.4, 90 } } do
			local lado = j[4] == 90
			local jan = k("Block", 2.6, 2.4, 0.25, j[1], j[2], j[3], rgb(58, 52, 66), M.Glass, 0, j[4])
			jan.Name = "Janela"
			jan.CastShadow = false
			local fora = lado and (j[1] > 0 and 0.16 or -0.16) or 0
			local frente = lado and 0 or 0.16
			for _, v in { -1, 1 } do
				k("Block", 3.2, 0.32, 0.4, j[1] + fora, j[2] + v * 1.25, j[3] + frente, MADEIRA_ESCURA, M.Wood, 0, j[4])
			end
			k("Block", 0.22, 2.4, 0.35, j[1] + fora, j[2], j[3] + frente, MADEIRA_ESCURA, M.Wood, 0, j[4])
			if passo >= 6 then
				if i == 1 then
					local pl = Instance.new("PointLight")
					pl.Color = FOGO
					pl.Range = 16
					pl.Brightness = 1.4
					pl.Shadows = false
					pl.Parent = jan
				end
				Vale.luz(jan, true)
			end
		end
		if passo >= 3 then
			k("Elipse", 2.4, 1.5, 1.6, 1.9, 1.1, 2.7, rgb(96, 146, 70), M.Grass) -- floreira
			k("Block", 3, 0.7, 1.1, 1.9, 0.8, 2.6, MADEIRA, M.Wood)
			for i = -1, 1 do
				k("Ball", 0.6, 0.6, 0.6, 1.9 + i * 0.8, 1.8, 3, i == 0 and rgb(255, 214, 120) or rgb(240, 120, 140))
			end
		end
		local escada = Instance.new("TrussPart") -- sobe da margem até a varanda
		escada.Name = "Escada"
		local altura = math.ceil((alto - 2) / 2) * 2
		escada.Size = V3(2, altura, 2)
		local pe = onde(4.6, 0, 6.6)
		escada.Position = V3(pe.X, alto + 0.35 - altura / 2, pe.Z)
		escada.Orientation = V3(0, -d[1], 0)
		escada.Color = if passo == 1 then CINZA else MADEIRA
		escada.Material = if passo == 1 then M.SmoothPlastic else M.Wood
		escada.Anchored = true
		escada.Parent = casa
	end

	-- serras ao longe, para o vale não acabar no paredão
	local serra = pasta("Serra")
	for i = 0, 12 do
		local a = math.rad(-84 + i * 14)
		local r = 300 + i % 3 * 55
		peca(serra, "Elipse", V3(sorte:NextNumber(170, 250), sorte:NextNumber(150, 215) + i % 3 * 38, 90), V3(math.sin(a) * r, -30, -math.cos(a) * r), ({ rgb(120, 96, 136), rgb(156, 124, 158), rgb(188, 150, 172) })[i % 3 + 1], M.SmoothPlastic, V3(0, -math.deg(a), sorte:NextNumber(-7, 7))).CastShadow = false
	end

	-- pedras até a ilha
	local caminho = pasta("Caminho")
	for i, p in Vale.PEDRAS do
		local d = 6 + i % 2 * 0.6
		peca(caminho, "Cylinder", V3(3, d, d), V3(p[1], 0.4, p[2]), i % 2 == 0 and PEDRA or PEDRA_CLARA, M.Slate, V3(0, i * 37, 90), true)
		peca(caminho, "Cylinder", V3(4, d * 0.82, d * 0.82), V3(p[1] + 0.3, -1.6, p[2] + 0.2), PEDRA_ESCURA, M.Slate, V3(0, i * 37, 90), true)
	end

	-- ponte de corda, com escada nos dois lados
	local ponte = pasta("Ponte")
	local function curva(x)
		return 40 + (x / 58) ^ 2 * 5.4
	end
	for i = 0, 52 do
		local x = -57 + i * 114 / 52
		peca(ponte, "Block", V3(1.75, 0.5, 7 + sorte:NextNumber(-0.7, 0.7)), V3(x, curva(x), -6 + sorte:NextNumber(-0.25, 0.25)), i % 4 == 0 and rgb(140, 98, 70) or MADEIRA, M.WoodPlanks, V3(sorte:NextNumber(-2, 2), sorte:NextNumber(-3, 3), math.deg(math.atan(2 * 5.4 * x / 58 ^ 2))), true)
	end
	for _, z in { -9.4, -2.6 } do
		for i = 0, 11 do
			local a, b = -57 + i * 9.5, -47.5 + i * 9.5
			barra(ponte, V3(a, curva(a) + 3.6, z), V3(b, curva(b) + 3.6, z), 0.28, 0.28, rgb(176, 142, 96), M.Fabric)
			barra(ponte, V3(a, curva(a) - 0.1, z), V3(b, curva(b) - 0.1, z), 0.36, 0.36, rgb(150, 116, 78), M.Fabric)
			barra(ponte, V3(a, curva(a) - 0.1, z), V3(a, curva(a) + 3.7, z), 0.24, 0.24, rgb(176, 142, 96), M.Fabric)
			for k = 0, 3 do -- cordão de lâmpadas
				local t = (k + 0.5) / 4
				local x = a + (b - a) * t
				local y = curva(x) + 3.4 - math.sin(t * math.pi) * 1.1
				local bola = peca(ponte, "Ball", V3(0.62, 0.62, 0.62), V3(x, y, z), rgb(240, 232, 214))
				bola.Name = "Lampada"
				if passo >= 6 then
					Vale.luz(bola, true)
				end
				bola.CastShadow = false
			end
		end
	end
	for _, l in { -1, 1 } do
		for _, z in { -9.4, -2.6 } do
			peca(ponte, "Cylinder", V3(9, 1.3, 1.3), V3(l * 58, 45.4, z), MADEIRA_ESCURA, M.Wood, V3(0, 0, 90), true)
		end
		for i = 0, 27 do -- degraus de pedra em volta da coluna
			local g = i / 27 * math.pi * 2.5
			local y = 5 + i / 27 * (Vale.TOPO_DA_COLUNA - 5.2)
			local d = peca(ponte, "Block", V3(6.6, 1.1, 6.6), V3(l * (64 + math.cos(g) * 11), y - 0.55, -6 + math.sin(g) * 11), i % 3 == 0 and PEDRA_CLARA or PEDRA, M.Slate, V3(0, -l * math.deg(g), 0), true)
			d.Name = "Degrau"
			if i % 5 == 2 then -- lamparina na ponta do degrau
				local x, z = l * (64 + math.cos(g) * 13.6), -6 + math.sin(g) * 13.6
				peca(ponte, "Block", V3(0.4, 1.6, 0.4), V3(x, y + 0.8, z), MADEIRA_ESCURA, M.Wood)
				local b = peca(ponte, "Ball", V3(0.9, 0.9, 0.9), V3(x, y + 1.9, z), PAPEL, M.Fabric)
				b.Name = "Lampada"
				b.CastShadow = false
				if passo >= 6 then
					Vale.luz(b, true)
				end
			end
		end
	end

	---------------------------------------------------------------- 3: natureza
	if passo >= 3 then
		local n = pasta("Natureza")
		local function planta(nome, x, y, z, o)
			o = o or {}
			o.pai = n
			o.semente = o.semente or sorte:NextInteger(1, 9999)
			return Kit.criar(nome, V3(x, y, z), o)
		end
		local function cedro(x, y, z, e) -- copa em saias redondas, mais clara em cima
			local m = Instance.new("Model")
			m.Name = "Cedro"
			m.Parent = n
			peca(m, "Cylinder", V3(7 * e, 1.3 * e, 1.3 * e), V3(x, y + 2.5 * e, z), MADEIRA_ESCURA, M.Wood, V3(0, 0, 90))
			for i = 0, 5 do
				local d = (9.4 - i * 1.5) * e
				local tom = rgb(30, 74, 66):Lerp(rgb(98, 150, 96), i / 5)
				peca(m, "Elipse", V3(d, 3.9 * e, d), V3(x + sorte:NextNumber(-0.25, 0.25) * e, y + (4.6 + i * 2.15) * e, z + sorte:NextNumber(-0.25, 0.25) * e), tom, M.Grass).Name = "Folha"
			end
			peca(m, "Elipse", V3(1.1 * e, 3.6 * e, 1.1 * e), V3(x, y + 17.4 * e, z), rgb(112, 164, 104), M.Grass)
		end
		planta("cerejeira", 38, 1.8, -1, { escala = 1.55, semente = 3 })
		planta("margaridas", 31, 1.8, 4)
		planta("margaridas", 43, 1.8, 6, { flor = rgb(255, 170, 206) })
		planta("samambaia", 45, 1.8, -5)
		planta("pedra", 30, 1.8, -7, { escala = 0.8 })
		for i = 0, 25 do -- topo do paredão
			local a = math.pi * 2 * (i + 0.5) / 26
			local x, z = math.sin(a) * 100, -math.cos(a) * 102
			local atras = x > -30 and x < 54 and z < 0
			local y = if z < -70 then Vale.TOPO + 2 else 46 - math.max(0, z) * 0.14
			if not atras then
				if i % 3 == 1 then
					planta("carvalho", x, y, z, { escala = sorte:NextNumber(0.9, 1.4) })
				else
					cedro(x, y, z, sorte:NextNumber(0.95, 1.7))
					cedro(x * 1.06 + sorte:NextNumber(-7, 7), y - 0.5, z * 1.06 + sorte:NextNumber(-7, 7), sorte:NextNumber(0.7, 1.1))
				end
			end
		end
		planta("arbusto", 9.4, 62.5, Vale.FUNDO + 1.6, { escala = 1.2 })
		planta("arbusto", 13.2, 62.5, Vale.FUNDO, { escala = 0.9 })
		for i = 0, 27 do -- margem
			local a = math.pi * 2 * (i + 0.3) / 28
			local x, z = math.sin(a) * 79, -math.cos(a) * 80
			if not (z < -34 and x > -58 and x < 54) and not (math.abs(x) < 12 and z > 0) then
				local tipo = ({ "arbusto", "samambaia", "salgueiro", "pedra", "capim", "betula", "margaridas" })[i % 7 + 1]
				planta(tipo, x, 4.6, z, { escala = sorte:NextNumber(0.9, 1.35) })
			end
		end
		for i = 1, 34 do -- folhas de lótus em grupos
			local a, r = sorte:NextNumber(0, math.pi * 2), sorte:NextNumber(0.72, 0.95)
			local x, z = math.sin(a) * 66 * r, -math.cos(a) * 66 * r
			if not (math.abs(x) < 9 and z > 30) then
				local d = sorte:NextNumber(2, 4)
				peca(n, "Cylinder", V3(0.14, d, d), V3(x, 0.12, z), i % 3 == 0 and rgb(112, 170, 88) or rgb(74, 138, 84), M.Grass, V3(0, 0, 90))
				if i % 3 == 0 then
					for k = 0, 5 do
						local b = math.pi * 2 * k / 6
						peca(n, "Elipse", V3(0.5, 1.1, 0.3), V3(x + math.sin(b) * 0.45, 0.65, z + math.cos(b) * 0.45), rgb(255, 188, 214), nil, V3(30, math.deg(b), 0))
					end
				end
			end
		end
		for i = 0, 38 do -- cipós caindo do topo do paredão
			local a = math.pi * 2 * (i + sorte:NextNumber(0, 0.8)) / 39
			local x, z = math.sin(a) * 87.5, -math.cos(a) * 89
			if not (z < -60 and x > -32 and x < 56) and z < 60 then
				local topo = 43 - math.max(0, z) * 0.14
				for k = 0, 1 do
					local h = sorte:NextNumber(6, 17)
					local v = peca(n, "Block", V3(0.55, h, 0.4), V3(x + math.cos(a) * k * 1.5, topo - h / 2, z + math.sin(a) * k * 1.5), k == 1 and rgb(94, 144, 74) or rgb(62, 108, 66), M.Grass, V3(sorte:NextNumber(-3, 3), -math.deg(a), sorte:NextNumber(-4, 4)))
					v.Name = "Cipo"
					v.CastShadow = false
				end
			end
		end
		-- musgo e cipó na coruja
		for _, m in { { -5, 41.8, -1, 7, 4 }, { 4.6, 41.9, 1, 6, 5 }, { -10.8, 27.4, 0.5, 5, 7 }, { 10.6, 27.4, 1, 5, 6 }, { -8, 5.4, 9.5, 5, 4 }, { 9, 5.4, 8, 6, 4 } } do
			c("Elipse", m[4], 1.5, m[5], m[1], m[2], m[3], rgb(96, 146, 70), M.Grass, 0, 0, -m[1] * 2.4)
		end
		for i, x in { -9.8, -8.6, 9.2, 10.2 } do
			local h = 6 + i * 1.6
			c("Block", 0.5, h, 0.5, x * 1.18, 27 - h / 2, 5, rgb(74, 124, 66), M.Grass, 8, 0, 0).Name = "Cipo"
		end
	end

	---------------------------------------------------------------- 4: água
	if passo >= 4 then
		terreno.WaterColor = if passo >= 5 then rgb(52, 58, 92) else rgb(40, 92, 116)
		terreno.WaterReflectance = 1
		terreno.WaterTransparency = 0.35
		terreno.WaterWaveSize = 0.12
		terreno.WaterWaveSpeed = 8
	end
	if passo >= 2 then
		terreno:SetMaterialColor(M.Rock, rgb(128, 112, 114))
		terreno:SetMaterialColor(M.Ground, rgb(112, 86, 68))
		terreno:SetMaterialColor(M.Grass, rgb(98, 142, 66))
	end

	---------------------------------------------------------------- 6: partículas
	if passo >= 6 then
		local ar = pasta("Ar")
		local function emissor(onde, tamanho, dados)
			local p = peca(ar, "Block", tamanho, onde, rgb(255, 255, 255))
			p.Transparency = 1
			p.CastShadow = false
			p.Name = "Emissor"
			local e = Instance.new("ParticleEmitter")
			for k, v in dados do
				e[k] = v
			end
			e.Parent = p
		end
		for _, q in Vale.QUEDAS do -- névoa ao pé da queda
			emissor(V3(q.x, 3, Vale.FUNDO + 9), V3(q.largura, 1, 5), {
				Texture = "rbxasset://textures/particles/smoke_main.dds",
				Color = ColorSequence.new(rgb(255, 226, 226)),
				Size = NumberSequence.new(9),
				Transparency = NumberSequence.new(0.86),
				Lifetime = NumberRange.new(4, 6),
				Rate = 9,
				Speed = NumberRange.new(1, 3),
				SpreadAngle = Vector2.new(40, 40),
				LightInfluence = 1,
			})
		end
		emissor(V3(0, 9, 4), V3(110, 14, 80), { -- vaga-lumes
			Color = ColorSequence.new(rgb(255, 206, 110)),
			Size = NumberSequence.new(0.35),
			Lifetime = NumberRange.new(5, 8),
			Rate = 14,
			Speed = NumberRange.new(0.4, 1.2),
			SpreadAngle = Vector2.new(180, 180),
			LightEmission = 1,
		})
		emissor(V3(37, 15, 0), V3(14, 2, 14), { -- pétalas
			Color = ColorSequence.new(rgb(255, 176, 208)),
			Size = NumberSequence.new(0.32),
			Lifetime = NumberRange.new(6, 8),
			Rate = 5,
			Speed = NumberRange.new(0.5, 1),
			Acceleration = V3(0.4, -1.4, 0.3),
			EmissionDirection = Enum.NormalId.Bottom,
			SpreadAngle = Vector2.new(50, 50),
		})
	end
	vale.Parent = workspace
	Vale.ceu(passo)
	return vale
end

---------------------------------------------------------------- estado do jogo
-- Olhos da coruja. Com segundos, as pálpebras sobem devagar.
function Vale.olhos(abertos, segundos)
	local TweenService = game:GetService("TweenService")
	for _, d in Vale.palpebras do
		if abertos and segundos then
			local alvo = V3(d.onde.X, d.onde.Y + 2.7, d.onde.Z)
			local tween = TweenService:Create(d.peca, TweenInfo.new(segundos, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Size = V3(d.tamanho.X, 0.3, d.tamanho.Z), Position = alvo })
			tween:Play()
			task.delay(segundos, function()
				d.peca.Transparency = 1
			end)
		else
			d.peca.Size = d.tamanho
			d.peca.Position = d.onde
			d.peca.Transparency = if abertos then 1 else 0
		end
	end
end

-- Grupos que acendem juntos: "lago", "casas1", "ponte", "casas2", "olhos"
function Vale.grupo(vale, nome)
	local lista = {}
	local function juntar(pai, chama)
		for _, p in pai:GetDescendants() do
			if p.Name == chama then
				table.insert(lista, p)
			end
		end
	end
	if nome == "lago" then
		for _, m in vale.Lampioes:GetChildren() do
			if m.Name == "Flutua" then
				table.insert(lista, m:FindFirstChild("Luz"))
			end
		end
	elseif nome == "ponte" then
		juntar(vale.Ponte, "Lampada")
	elseif nome == "olhos" then
		juntar(vale.Coruja, "Olho")
	else
		for i, casa in vale.Vila:GetChildren() do
			if (i % 2 == 1) == (nome == "casas1") then
				juntar(casa, "Janela")
			end
		end
	end
	return lista
end

---------------------------------------------------------------- 5: céu
function Vale.ceu(passo)
	local L = game:GetService("Lighting")
	local function efeito(pai, classe, dados)
		local e = pai:FindFirstChildOfClass(classe)
		if not e then
			e = Instance.new(classe)
			e.Parent = pai
		end
		e.Name = classe -- o jogo procura por este nome
		for k, v in dados do
			e[k] = v
		end
	end
	if passo < 5 then
		L.ClockTime = 13
		return
	end
	L.ClockTime = 17.75 -- sol quase no horizonte
	L.GeographicLatitude = 28
	L.Brightness = 2.2
	L.ExposureCompensation = 0.15
	L.Ambient = rgb(92, 70, 104)
	L.OutdoorAmbient = rgb(128, 98, 136)
	L.ColorShift_Top = rgb(255, 170, 112)
	efeito(L, "Atmosphere", { Density = 0.32, Offset = 0.15, Color = rgb(255, 186, 156), Decay = rgb(150, 92, 150), Glare = 0.35, Haze = 1.7 })
	efeito(L, "ColorCorrectionEffect", { Saturation = 0.14, Contrast = 0.1, TintColor = rgb(255, 240, 234) })
	efeito(L, "BloomEffect", { Intensity = 0.55, Size = 26, Threshold = 1.3 })
	efeito(L, "SunRaysEffect", { Intensity = 0.08, Spread = 0.7 })
	efeito(workspace.Terrain, "Clouds", { Cover = 0.58, Density = 0.5, Color = rgb(255, 206, 196) })
end

return Vale
