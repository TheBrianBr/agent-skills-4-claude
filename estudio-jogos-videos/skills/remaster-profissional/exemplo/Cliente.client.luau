-- Tudo o que só aparece na tela de cada jogador: abertura, painel, luz do vale, efeitos e movimento.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Regras = require(ReplicatedStorage:WaitForChild("Regras"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Vale = require(ReplicatedStorage:WaitForChild("Vale"))

local jogador = Players.LocalPlayer
local evento = ReplicatedStorage:WaitForChild("ValeEvento")
local vale = workspace:WaitForChild("Vale")
while vale:GetAttribute("Fase") ~= "escuro" and vale:GetAttribute("Fase") ~= "desperta" do
	vale:GetAttributeChangedSignal("Fase"):Wait()
end

local rgb = Color3.fromRGB
local NOITE, PAPEL, OURO, SUAVE = rgb(22, 18, 34), rgb(255, 244, 224), rgb(255, 190, 96), rgb(196, 184, 204)
local TITULO, FORTE, TEXTO = Enum.Font.Merriweather, Enum.Font.BuilderSansBold, Enum.Font.BuilderSansMedium
local calmo = GuiService.ReducedMotionEnabled

local function novo(classe, dados, pai)
	local o = Instance.new(classe)
	for k, v in dados do
		o[k] = v
	end
	o.Parent = pai
	return o
end
local function animar(o, segundos, alvo, estilo, sentido)
	local t = TweenService:Create(o, TweenInfo.new(segundos, estilo or Enum.EasingStyle.Quad, sentido or Enum.EasingDirection.Out), alvo)
	t:Play()
	return t
end

---------------------------------------------------------------- som
local sons = novo("Folder", { Name = "SonsDoVale" }, workspace)
local function tocar(nome, tom, volume)
	local id = Config[nome]
	local som = novo("Sound", {
		SoundId = if id ~= 0 then "rbxassetid://" .. id else "rbxasset://sounds/electronicpingshort.wav",
		PlaybackSpeed = tom or 1,
		Volume = volume or 0.4,
		PlayOnRemove = false,
	}, sons)
	som.Ended:Once(function()
		som:Destroy()
	end)
	som:Play()
	task.delay(8, function()
		som:Destroy()
	end)
end
local function tocarNotas(nome, notas, volume)
	if Config[nome] ~= 0 then
		tocar(nome, 1, volume)
		return
	end
	task.spawn(function()
		for _, n in notas do
			tocar(nome, 2 ^ (n / 12), volume)
			task.wait(0.14)
		end
	end)
end
if Config.musica ~= 0 then
	novo("Sound", { SoundId = "rbxassetid://" .. Config.musica, Looped = true, Volume = 0.25 }, sons):Play()
end

---------------------------------------------------------------- luz do vale: volta a cor conforme os lampiões acendem
local ar, cor = Lighting:WaitForChild("Atmosphere"), Lighting:WaitForChild("ColorCorrectionEffect")
local ESCURO = {
	luz = { Ambient = rgb(58, 70, 108), OutdoorAmbient = rgb(80, 94, 136), ColorShift_Top = rgb(120, 146, 200), Brightness = 0.9, ExposureCompensation = -0.1 },
	ar = { Color = rgb(112, 130, 172), Decay = rgb(66, 76, 120), Density = 0.4, Haze = 2.4, Glare = 0 },
	cor = { Saturation = -0.4, Contrast = 0.04, TintColor = rgb(206, 218, 255) },
}
local ACESO = {
	luz = { Ambient = rgb(92, 70, 104), OutdoorAmbient = rgb(128, 98, 136), ColorShift_Top = rgb(255, 170, 112), Brightness = 2.2, ExposureCompensation = 0.15 },
	ar = { Color = rgb(255, 186, 156), Decay = rgb(150, 92, 150), Density = 0.32, Haze = 1.7, Glare = 0.35 },
	cor = { Saturation = 0.14, Contrast = 0.1, TintColor = rgb(255, 240, 234) },
}
local function clima(segundos)
	local total = vale:GetAttribute("Total") or 1
	local t = if vale:GetAttribute("Fase") == "desperta" then 1 else (vale:GetAttribute("Acesos") or 0) / total * 0.8
	for nome, objeto in { luz = Lighting, ar = ar, cor = cor } do
		local alvo = {}
		for k, a in ESCURO[nome] do
			local b = ACESO[nome][k]
			alvo[k] = if type(a) == "number" then a + (b - a) * t else a:Lerp(b, t)
		end
		animar(objeto, segundos, alvo, Enum.EasingStyle.Sine)
	end
end

---------------------------------------------------------------- tela
local tela = novo("ScreenGui", { Name = "ValeTela", ResetOnSpawn = false, DisplayOrder = 5, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, jogador:WaitForChild("PlayerGui"))
local cinema = novo("ScreenGui", { Name = "ValeCinema", ResetOnSpawn = false, DisplayOrder = 8, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, jogador.PlayerGui)
local escalas = {}
local function escala(pai)
	table.insert(escalas, novo("UIScale", {}, pai))
end
local function medir()
	local v = workspace.CurrentCamera.ViewportSize
	local e = math.clamp(math.min(v.X / 620, v.Y / 540, 0.55 + v.Y / 1300), 0.55, 1.35) -- no celular não encolhe demais
	for _, u in escalas do
		u.Scale = e
	end
end
local function texto(pai, nome, frase, fonte, tamanho, tinta, posicao, area, alinhar)
	return novo("TextLabel", {
		Name = nome, Text = frase, Font = fonte, TextSize = tamanho, TextColor3 = tinta, BackgroundTransparency = 1,
		Position = posicao, Size = area, TextXAlignment = alinhar or Enum.TextXAlignment.Center,
	}, pai)
end
local function redondo(pai, raio)
	novo("UICorner", { CornerRadius = raio }, pai)
end
local function contorno(pai, tinta, transparencia)
	novo("UIStroke", { Color = tinta, Thickness = 1.5, Transparency = transparencia }, pai)
end

-- desenho de um lampião pequeno, feito de peças (não depende de imagem enviada)
local function icone(pai, posicao)
	local f = novo("Frame", { Name = "Icone", BackgroundTransparency = 1, Position = posicao, Size = UDim2.fromOffset(34, 44) }, pai)
	local luz = novo("Frame", { Name = "Luz", BackgroundColor3 = OURO, BorderSizePixel = 0, Position = UDim2.fromOffset(6, 11), Size = UDim2.fromOffset(22, 25) }, f)
	redondo(luz, UDim.new(0, 3))
	novo("UIGradient", { Color = ColorSequence.new(rgb(255, 232, 170), rgb(255, 140, 56)), Rotation = 90 }, luz)
	for _, d in { { 13, 0, 8, 4 }, { 2, 6, 30, 5 }, { 4, 36, 26, 5 }, { 16, 11, 2, 25 } } do
		local b = novo("Frame", { BackgroundColor3 = rgb(94, 60, 48), BorderSizePixel = 0, Position = UDim2.fromOffset(d[1], d[2]), Size = UDim2.fromOffset(d[3], d[4]) }, f)
		redondo(b, UDim.new(0, 2))
	end
	return f
end

local painel = novo("CanvasGroup", { Name = "Painel", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(372, 78), BackgroundColor3 = NOITE, BackgroundTransparency = 0.22, GroupTransparency = 1 }, tela)
redondo(painel, UDim.new(0, 18))
contorno(painel, OURO, 0.62)
escala(painel)
icone(painel, UDim2.fromOffset(20, 14))
local numero = texto(painel, "Numero", "0", FORTE, 34, PAPEL, UDim2.fromOffset(66, 6), UDim2.fromOffset(52, 38), Enum.TextXAlignment.Left)
local deTotal = texto(painel, "Total", "de 46", TEXTO, 18, SUAVE, UDim2.fromOffset(112, 15), UDim2.fromOffset(70, 24), Enum.TextXAlignment.Left)
local missao = texto(painel, "Missao", "", TEXTO, 16, SUAVE, UDim2.fromOffset(66, 53), UDim2.fromOffset(290, 20), Enum.TextXAlignment.Left)
local trilho = novo("Frame", { Name = "Trilho", BackgroundColor3 = rgb(74, 62, 92), BorderSizePixel = 0, Position = UDim2.fromOffset(66, 44), Size = UDim2.fromOffset(286, 7) }, painel)
redondo(trilho, UDim.new(1, 0))
local barra = novo("Frame", { Name = "Barra", BackgroundColor3 = OURO, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1) }, trilho)
redondo(barra, UDim.new(1, 0))
for _, m in Regras.MARCOS do
	novo("Frame", { Name = "Marco", BackgroundColor3 = NOITE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(m.parte, 0), Size = UDim2.new(0, 3, 1, 0) }, trilho)
end
local bolinhas = {}
for i = 1, 5 do -- vaga-lumes dourados
	local b = novo("Frame", { Name = "Vagalume" .. i, BackgroundColor3 = rgb(86, 74, 104), BorderSizePixel = 0, Position = UDim2.fromOffset(262 + i * 16, 20), Size = UDim2.fromOffset(11, 11) }, painel)
	redondo(b, UDim.new(1, 0))
	bolinhas[i] = b
end

local aviso = novo("CanvasGroup", { Name = "Aviso", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromOffset(620, 84), BackgroundTransparency = 1, GroupTransparency = 1 }, tela)
escala(aviso)
local avisoTitulo = texto(aviso, "Titulo", "", TITULO, 34, PAPEL, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 46))
local avisoLinha = texto(aviso, "Linha", "", TEXTO, 19, OURO, UDim2.fromOffset(0, 48), UDim2.new(1, 0, 0, 26))
novo("UIStroke", { Color = NOITE, Thickness = 2, Transparency = 0.3 }, avisoTitulo)
novo("UIStroke", { Color = NOITE, Thickness = 1.5, Transparency = 0.3 }, avisoLinha)
local vez = 0
local function avisar(titulo, linha)
	vez += 1
	local minha = vez
	avisoTitulo.Text, avisoLinha.Text = titulo, linha
	aviso.Position = UDim2.fromScale(0.5, if calmo then 0.3 else 0.33)
	animar(aviso, 0.35, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.3) })
	task.delay(3.2, function()
		if vez == minha then
			animar(aviso, 0.6, { GroupTransparency = 1 })
		end
	end)
end

-- faixas de cinema e cartões grandes
local faixas = {}
for i, y in { 0, 1 } do
	faixas[i] = novo("Frame", { Name = "Faixa" .. i, BackgroundColor3 = rgb(8, 6, 14), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0) }, cinema)
end
local function cartao(nome, altura)
	local c = novo("CanvasGroup", { Name = nome, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(760, altura), BackgroundTransparency = 1, GroupTransparency = 1, Visible = false }, cinema)
	escala(c)
	local fundo = novo("Frame", { Name = "Fundo", BackgroundColor3 = NOITE, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, c)
	novo("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.4), NumberSequenceKeypoint.new(0.75, 0.4), NumberSequenceKeypoint.new(1, 1) }) }, fundo)
	return c
end
local function filete(pai, y)
	local f = novo("Frame", { Name = "Filete", BackgroundColor3 = OURO, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, y), Size = UDim2.fromOffset(300, 2) }, pai)
	novo("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, f)
end
local function abrir(c, visivel)
	c.Visible = true
	animar(c, 0.6, { GroupTransparency = if visivel then 0 else 1 })
	for _, f in faixas do
		animar(f, 0.8, { Size = UDim2.fromScale(1, if visivel then 0.11 else 0) }, Enum.EasingStyle.Cubic)
	end
	animar(painel, 0.4, { GroupTransparency = if visivel then 1 else 0 })
	if not visivel then
		task.delay(0.65, function()
			if c.GroupTransparency > 0.95 then
				c.Visible = false
			end
		end)
	end
end

local capa = cartao("Abertura", 330)
texto(capa, "Titulo", "Vale dos Lampiões", TITULO, 68, PAPEL, UDim2.fromOffset(0, 10), UDim2.new(1, 0, 0, 90))
filete(capa, 112)
texto(capa, "Linha", "O vento apagou o vale, e a coruja dormiu.", TEXTO, 24, PAPEL, UDim2.fromOffset(0, 130), UDim2.new(1, 0, 0, 30))
texto(capa, "Linha2", "Acenda os lampiões para ela acordar.", TEXTO, 24, OURO, UDim2.fromOffset(0, 162), UDim2.new(1, 0, 0, 30))
local entrar = novo("TextButton", { Name = "Entrar", Text = "Entrar no vale", Font = FORTE, TextSize = 24, TextColor3 = NOITE, BackgroundColor3 = OURO, AutoButtonColor = true, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 232), Size = UDim2.fromOffset(250, 60) }, capa)
redondo(entrar, UDim.new(0, 16))

local fim = cartao("Fim", 250)
texto(fim, "Titulo", "A coruja acordou", TITULO, 60, PAPEL, UDim2.fromOffset(0, 6), UDim2.new(1, 0, 0, 80))
filete(fim, 94)
local fimTempo = texto(fim, "Tempo", "", FORTE, 40, OURO, UDim2.fromOffset(0, 108), UDim2.new(1, 0, 0, 50))
local fimLinha = texto(fim, "Linha", "", TEXTO, 23, PAPEL, UDim2.fromOffset(0, 162), UDim2.new(1, 0, 0, 30))
local fimRecorde = texto(fim, "Recorde", "", TEXTO, 19, SUAVE, UDim2.fromOffset(0, 196), UDim2.new(1, 0, 0, 26))
for _, c in { capa, fim } do -- sombra leve: o texto se lê sobre qualquer fundo
	for _, t in c:GetChildren() do
		if t:IsA("TextLabel") then
			novo("UIStroke", { Color = NOITE, Thickness = 2, Transparency = 0.35 }, t)
		end
	end
end

local function atualizar(pular)
	local n, total = vale:GetAttribute("Acesos") or 0, vale:GetAttribute("Total") or 46
	numero.Text = tostring(n)
	deTotal.Text = "de " .. total
	deTotal.Position = UDim2.fromOffset(if n < 10 then 92 else 112, 15)
	animar(barra, 0.3, { Size = UDim2.fromScale(n / total, 1) })
	local fase = vale:GetAttribute("Fase")
	missao.Text = if fase == "desperta" then "O vale está em festa!"
		elseif total - n <= 6 and n > 0 then "Faltam poucos: siga as luzes douradas"
		else "Chegue perto de um lampião para acender"
	if pular and not calmo then
		numero.TextSize = 44
		animar(numero, 0.3, { TextSize = 34 }, Enum.EasingStyle.Back)
	end
end
local function atualizarVagalumes()
	local tem = jogador:GetAttribute("Vagalumes") or 0
	for i, b in bolinhas do
		b.BackgroundColor3 = if bit32.extract(tem, i - 1) == 1 then rgb(255, 224, 120) else rgb(86, 74, 104)
	end
end

---------------------------------------------------------------- câmera
local filmando = 0
local function filmar(planos) -- { { de, olha, para, olhaPara, segundos }, ... }
	filmando += 1
	local minha = filmando
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	for _, p in planos do
		camera.CFrame = CFrame.lookAt(p[1], p[2])
		if calmo then
			camera.CFrame = CFrame.lookAt(p[3], p[4])
		else
			animar(camera, p[5], { CFrame = CFrame.lookAt(p[3], p[4]) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		end
		task.wait(p[5])
		if filmando ~= minha then
			return
		end
	end
end
local function soltarCamera()
	filmando += 1
	local camera = workspace.CurrentCamera
	animar(camera, 0, { CFrame = camera.CFrame }) -- para o movimento que ainda estiver andando
	camera.CameraType = Enum.CameraType.Custom
end

---------------------------------------------------------------- efeitos
local efeitos = novo("Folder", { Name = "EfeitosDoVale" }, workspace)
local function parte(dados)
	local base = { Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Material = Enum.Material.Neon }
	for k, v in dados do
		base[k] = v
	end
	return novo("Part", base, efeitos)
end
local faisca = parte({ Name = "Faisca", Size = Vector3.new(1, 1, 1), Transparency = 1 })
local brasas = novo("ParticleEmitter", {
	Enabled = false, Rate = 0, Color = ColorSequence.new(rgb(255, 214, 130), rgb(255, 120, 50)),
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.42), NumberSequenceKeypoint.new(1, 0) }),
	Lifetime = NumberRange.new(0.6, 1.3), Speed = NumberRange.new(4, 10), Acceleration = Vector3.new(0, 5, 0), Drag = 3,
	SpreadAngle = Vector2.new(180, 180), LightEmission = 1,
}, faisca)

local function acendeu(onde, n)
	faisca.Position = onde
	brasas:Emit(if calmo then 6 else 18)
	local anel = parte({ Name = "Anel", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.08, 4, 4), Position = Vector3.new(onde.X, 0.15, onde.Z), Orientation = Vector3.new(0, 0, 90), Color = rgb(255, 190, 110), Transparency = 0.45 })
	animar(anel, 0.8, { Size = Vector3.new(0.08, 17, 17), Transparency = 1 })
	task.delay(0.85, function()
		anel:Destroy()
	end)
	tocar("lampiao", Regras.nota(n), 0.4)
end

-- lanternas de papel subindo na festa
local sobem = {}
local function soltarLanternas()
	local r = Random.new()
	for i = 1, if calmo then 12 else 42 do
		task.delay(i * 0.11, function()
			local lado = r:NextNumber(1.6, 3)
			local p = parte({ Name = "LanternaDePapel", Size = Vector3.new(lado, lado * 1.35, lado), Color = rgb(255, r:NextInteger(140, 184), r:NextInteger(66, 110)), Position = Vector3.new(r:NextNumber(-55, 60), 3, r:NextNumber(-68, 34)) })
			table.insert(sobem, { p = p, base = p.Position, comeco = os.clock(), v = r:NextNumber(4.5, 7.5), f = r:NextNumber(0, 6) })
		end)
	end
end

-- vaga-lumes dourados que este jogador ainda não achou
local dourados = {}
local function mostrarDourados()
	local tem = jogador:GetAttribute("Vagalumes")
	if tem == nil then
		return
	end
	for i, onde in Vale.VAGALUMES do
		local achou = bit32.extract(tem, i - 1) == 1
		if not achou and not dourados[i] then
			local p = parte({ Name = "Dourado", Shape = Enum.PartType.Ball, Size = Vector3.new(0.9, 0.9, 0.9), Color = rgb(255, 226, 120), Position = onde })
			novo("PointLight", { Color = rgb(255, 214, 110), Range = 12, Brightness = 2 }, p)
			dourados[i] = { p = p, onde = onde }
		elseif achou and dourados[i] then
			dourados[i].p:Destroy()
			dourados[i] = nil
		end
	end
	atualizarVagalumes()
end

-- quando faltam poucos, um ponto dourado mostra onde estão
local guias = {}
local function atualizarGuias()
	local n, total = vale:GetAttribute("Acesos") or 0, vale:GetAttribute("Total") or 46
	local mostrar = vale:GetAttribute("Fase") == "escuro" and n > 0 and total - n <= 6
	for m, g in guias do
		if not mostrar or m:GetAttribute("Aceso") then
			g:Destroy()
			guias[m] = nil
		end
	end
	if not mostrar then
		return
	end
	for _, m in vale.Lampioes:GetChildren() do
		if m.Name == "Flutua" and not m:GetAttribute("Aceso") and not guias[m] then
			local g = novo("BillboardGui", { Name = "Guia", Adornee = m:FindFirstChild("Luz"), Size = UDim2.fromOffset(18, 18), StudsOffset = Vector3.new(0, 5, 0), AlwaysOnTop = true }, tela)
			local b = novo("Frame", { BackgroundColor3 = OURO, BorderSizePixel = 0, Rotation = 45, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.6, 0.6) }, g)
			contorno(b, NOITE, 0.2)
			guias[m] = g
		end
	end
end

---------------------------------------------------------------- acontecimentos
local dentro = false
evento.OnClientEvent:Connect(function(tipo, a, b)
	if tipo == "aceso" then
		acendeu(a, b)
	elseif tipo == "marco" then
		tocarNotas("vagalume", { 0, 4, 7, 12 }, 0.35)
		if dentro then
			avisar(a, "Continue: a coruja está quase ouvindo")
		end
	elseif tipo == "vagalume" then
		tocarNotas("vagalume", { 7, 12, 16, 19 }, 0.45)
		faisca.Position = a
		brasas:Emit(if calmo then 8 else 30)
		local n = Regras.quantos(jogador:GetAttribute("Vagalumes") or 0)
		avisar("Vaga-lume dourado", if n >= 5 then "Você achou todos os 5!" else n .. " de 5 encontrados")
	end
end)

local V = Vector3.new
local function festa()
	clima(3)
	atualizar()
	atualizarGuias()
	if not dentro then
		return
	end
	local tempo = vale:GetAttribute("Tempo") or 0
	local meus = jogador:GetAttribute("NaRodada") or 0
	fimTempo.Text = Regras.tempo(tempo)
	fimLinha.Text = if meus == 1 then "Você acendeu 1 lampião" elseif meus > 1 then "Você acendeu " .. meus .. " lampiões" else "O vale acordou enquanto você passeava"
	local melhor = jogador:GetAttribute("Melhor") or 0
	fimRecorde.Text = if jogador:GetAttribute("Recorde") then "Seu novo recorde!" elseif melhor > 0 then "Seu melhor tempo: " .. Regras.tempo(melhor) else ""
	animar(painel, 0.4, { GroupTransparency = 1 })
	for _, f in faixas do
		animar(f, 0.8, { Size = UDim2.fromScale(1, 0.11) }, Enum.EasingStyle.Cubic)
	end
	task.delay(2, function()
		tocarNotas("coruja", { -12, -10, -12 }, 0.6)
	end)
	task.delay(3.4, soltarLanternas)
	filmar({
		{ V(-10, 30, -11), V(-29, 34, -46), V(-19, 33, -19), V(-29, 35, -46), 4.6 },
		{ V(18, 20, 60), V(-2, 24, -40), V(8, 34, 78), V(0, 26, -40), 1 },
	})
	abrir(fim, true)
	fim.Position = UDim2.fromScale(0.5, 0.68) -- embaixo, para não tapar os olhos da coruja
	filmar({ { V(8, 34, 78), V(0, 26, -40), V(-10, 40, 88), V(0, 30, -40), 6 } })
	abrir(fim, false)
	soltarCamera()
end

vale:GetAttributeChangedSignal("Acesos"):Connect(function()
	atualizar(true)
	clima(0.9)
	atualizarGuias()
end)
vale:GetAttributeChangedSignal("Fase"):Connect(function()
	local fase = vale:GetAttribute("Fase")
	if fase == "desperta" then
		festa()
	elseif fase == "vento" then
		if dentro then
			avisar("O vento voltou", "Os lampiões se apagaram. Uma nova noite começa.")
		end
	else
		atualizar()
		clima(2.5)
		atualizarGuias()
	end
end)
jogador:GetAttributeChangedSignal("Vagalumes"):Connect(mostrarDourados)
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(medir)

---------------------------------------------------------------- movimento: lampiões boiando, cachoeiras, lanternas e dourados
local partes, bases, fases, fios, fiosBase, alturas = {}, {}, {}, {}, {}, {}
for i, m in vale:WaitForChild("Lampioes"):GetChildren() do
	if m.Name == "Flutua" then
		for _, p in m:GetChildren() do
			if p:IsA("BasePart") then
				table.insert(partes, p)
				table.insert(bases, p.CFrame)
				table.insert(fases, i * 1.7)
			end
		end
	end
end
for _, p in vale:WaitForChild("Cachoeiras"):GetChildren() do
	if p.Name == "Fio" then
		table.insert(fios, p)
		table.insert(fiosBase, p.CFrame)
		table.insert(alturas, 50 - p.Size.Y)
	end
end
local novos, novosFios, acumulado = table.create(#partes), table.create(#fios), 0
RunService.Heartbeat:Connect(function(dt)
	acumulado += dt
	if acumulado < 1 / 30 then
		return
	end
	acumulado = 0
	local t = os.clock()
	for i = #sobem, 1, -1 do
		local l = sobem[i]
		local idade = t - l.comeco
		if idade > 17 then
			l.p:Destroy()
			table.remove(sobem, i)
		else
			l.p.Position = l.base + V(math.sin(t * 0.5 + l.f) * 2.5, idade * l.v, math.cos(t * 0.4 + l.f) * 2)
			l.p.Transparency = math.clamp((idade - 13) / 4, 0, 1)
		end
	end
	if calmo then
		return
	end
	for i, d in dourados do
		d.p.Position = d.onde + V(math.sin(t * 1.3 + i) * 0.7, math.sin(t * 2.1 + i) * 0.5, math.cos(t * 1.1 + i) * 0.7)
	end
	for i, base in bases do
		novos[i] = base + V(0, math.sin(t * 1.1 + fases[i]) * 0.22, 0)
	end
	for i, base in fiosBase do
		local y = (base.Y - t * 26 - i * 7) % alturas[i] + fios[i].Size.Y / 2
		novosFios[i] = CFrame.new(base.X, y, base.Z)
	end
	workspace:BulkMoveTo(partes, novos, Enum.BulkMoveMode.FireCFrameChanged)
	workspace:BulkMoveTo(fios, novosFios, Enum.BulkMoveMode.FireCFrameChanged)
end)

---------------------------------------------------------------- abertura
medir()
clima(0)
atualizar()
mostrarDourados()
atualizarGuias()
abrir(capa, true)
capa.Position = UDim2.fromScale(0.5, 0.52)
task.spawn(filmar, {
	{ V(-34, 40, 70), V(0, 16, -30), V(-6, 13, 78), V(-6, 16, -40), 9 },
	{ V(-6, 13, 78), V(-6, 16, -40), V(16, 17, 74), V(-8, 17, -40), 40 },
})
local entrada = game:GetService("UserInputService").PreferredInput
if entrada == Enum.PreferredInput.Gamepad or entrada == Enum.PreferredInput.MicroGamepad then
	GuiService.SelectedObject = entrar
end
entrar.Activated:Once(function()
	dentro = true
	GuiService.SelectedObject = nil
	abrir(capa, false)
	soltarCamera()
	tocarNotas("vagalume", { 0, 7, 12 }, 0.35)
	task.wait(0.8)
	if vale:GetAttribute("Fase") == "escuro" then
		avisar("Acorde a coruja", "Chegue perto dos lampiões. Há 5 vaga-lumes dourados escondidos.")
	end
end)
