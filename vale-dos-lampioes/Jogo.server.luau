-- Vale dos Lampiões: o servidor decide tudo. O jogador só anda; nada do que ele envia é usado.
local PASSO = 6 -- 0 a 5 mostram só as etapas do mapa, sem jogo

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vale = require(ReplicatedStorage:WaitForChild("Vale"))
local Regras = require(ReplicatedStorage:WaitForChild("Regras"))
local Config = require(ReplicatedStorage:WaitForChild("Config"))

local evento = Instance.new("RemoteEvent")
evento.Name = "ValeEvento"
evento.Parent = ReplicatedStorage

local vale = Vale.montar(PASSO)
local inicio = Instance.new("SpawnLocation")
inicio.Name = "Inicio"
inicio.Size = Vector3.new(6, 0.4, 6)
inicio.Position = Vale.INICIO
inicio.Transparency = 1
inicio.CanCollide = false
inicio.Anchored = true
inicio.Neutral = true
inicio.Duration = 0
inicio.Parent = workspace
if PASSO < 6 then
	return
end

---------------------------------------------------------------- salvamento
local ok, loja = pcall(function()
	return DataStoreService:GetDataStore(Config.salvamento)
end)
if not ok then
	loja = nil
	warn("[Vale] Sem salvamento: publique o jogo e ative Studio Access to API Services.")
end

local function tentar(f)
	for tentativa = 1, 3 do
		local certo, resposta = pcall(f)
		if certo then
			return true, resposta
		end
		if tentativa == 3 then
			warn("[Vale] Salvamento falhou:", resposta)
		else
			task.wait(tentativa)
		end
	end
	return false, nil
end

local sessoes = {} -- [Player] = { salvo, ganhos, rodada, salvando }

local function mostrar(jogador)
	local s = sessoes[jogador]
	if not s then
		return
	end
	local total = Regras.somar(s.salvo, s.ganhos)
	jogador:SetAttribute("Vagalumes", total.vagalumes)
	jogador:SetAttribute("Melhor", total.melhor)
	jogador:SetAttribute("NaRodada", s.rodada)
	local placar = jogador:FindFirstChild("leaderstats")
	if placar then
		placar["Lampiões"].Value = total.lampioes
		placar.Despertares.Value = total.despertares
	end
end

-- Grava só o que foi ganho desde a última vez, somado ao que já existe. Falha ao carregar não apaga nada.
local function salvar(jogador)
	local s = sessoes[jogador]
	if not loja or not s or s.salvando then
		return
	end
	local parte = s.ganhos
	if parte.lampioes == 0 and parte.despertares == 0 and parte.vagalumes == 0 and parte.melhor == 0 then
		return
	end
	s.salvando = true
	s.enviando = parte
	s.ganhos = Regras.limpar(nil)
	s.salvo = Regras.somar(s.salvo, parte)
	local certo, novo = tentar(function()
		return loja:UpdateAsync("j_" .. jogador.UserId, function(antigo)
			return Regras.somar(Regras.limpar(antigo), parte)
		end)
	end)
	if certo and novo then
		s.salvo = Regras.limpar(novo)
	elseif not certo then
		s.ganhos = Regras.somar(s.ganhos, parte) -- tenta de novo depois
		s.salvo = s.base
	end
	s.base = s.salvo
	s.salvando = false
	mostrar(jogador)
end

---------------------------------------------------------------- lampião na mão
local function darLampiao(personagem)
	local mao = personagem:WaitForChild("RightHand", 3) or personagem:FindFirstChild("Right Arm")
	if not mao or personagem:FindFirstChild("LampiaoDeMao") then
		return
	end
	local modelo = Instance.new("Model")
	modelo.Name = "LampiaoDeMao"
	local function peca(tamanho, x, y, z, cor, material)
		local p = Instance.new("Part")
		p.Size = tamanho
		p.Color = cor
		p.Material = material
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Massless = true
		p.CFrame = mao.CFrame
		p.Parent = modelo
		local solda = Instance.new("Weld")
		solda.Part0 = mao
		solda.Part1 = p
		solda.C0 = CFrame.new(x, y - mao.Size.Y / 2, z)
		solda.Parent = p
		return p
	end
	local madeira = Color3.fromRGB(74, 50, 42)
	peca(Vector3.new(0.12, 0.7, 0.12), 0, -0.3, 0, madeira, Enum.Material.Wood)
	peca(Vector3.new(0.95, 0.14, 0.95), 0, -0.68, 0, madeira, Enum.Material.Wood)
	peca(Vector3.new(0.95, 0.14, 0.95), 0, -1.72, 0, madeira, Enum.Material.Wood)
	local fogo = peca(Vector3.new(0.7, 0.9, 0.7), 0, -1.2, 0, Color3.fromRGB(255, 146, 58), Enum.Material.Neon)
	local luz = Instance.new("PointLight")
	luz.Color = Color3.fromRGB(255, 170, 90)
	luz.Range = 18
	luz.Brightness = 1.5
	luz.Parent = fogo
	modelo.Parent = personagem
end

---------------------------------------------------------------- rodada
local lago = Vale.grupo(vale, "lago")
local TOTAL = #lago
local acesos, quantos, comeco, fase = {}, 0, nil, "escuro"

local function acenderGrupo(nome, aceso)
	for _, p in Vale.grupo(vale, nome) do
		Vale.luz(p, aceso)
	end
end

local function novaNoite()
	fase = "vento"
	vale:SetAttribute("Fase", fase)
	for _, nome in { "olhos", "casas2", "ponte", "casas1" } do
		acenderGrupo(nome, false)
	end
	Vale.olhos(false)
	for i, p in lago do
		Vale.luz(p, false)
		p.Parent:SetAttribute("Aceso", false)
		if i % 8 == 0 then
			task.wait(0.15)
		end
	end
	acesos, quantos, comeco = {}, 0, nil
	for jogador, s in sessoes do
		s.rodada = 0
		mostrar(jogador)
	end
	vale:SetAttribute("Total", TOTAL)
	vale:SetAttribute("Acesos", 0)
	fase = "escuro"
	vale:SetAttribute("Fase", fase)
end

local function despertar()
	fase = "desperta"
	local tempo = math.max(1, math.floor(os.clock() - comeco))
	vale:SetAttribute("Tempo", tempo)
	for jogador, s in sessoes do
		if s.rodada > 0 then -- só conta para quem ajudou
			s.ganhos.despertares += 1
			local antes = Regras.somar(s.salvo, s.ganhos).melhor
			s.ganhos.melhor = Regras.melhorTempo(s.ganhos.melhor, tempo)
			jogador:SetAttribute("Recorde", antes == 0 or tempo < antes)
		else
			jogador:SetAttribute("Recorde", false)
		end
		mostrar(jogador)
	end
	vale:SetAttribute("Fase", fase)
	task.wait(2) -- a câmera chega antes de os olhos abrirem
	acenderGrupo("olhos", true)
	Vale.olhos(true, 1.6)
	for jogador in table.clone(sessoes) do
		task.spawn(salvar, jogador)
	end
	task.wait(Config.festa)
	novaNoite()
end

local function acender(i, jogador)
	if acesos[i] or fase ~= "escuro" then
		return
	end
	acesos[i] = true
	quantos += 1
	comeco = comeco or os.clock()
	Vale.luz(lago[i], true)
	lago[i].Parent:SetAttribute("Aceso", true)
	local s = sessoes[jogador]
	s.rodada += 1
	s.ganhos.lampioes += 1
	mostrar(jogador)
	vale:SetAttribute("Acesos", quantos)
	evento:FireAllClients("aceso", lago[i].Position, quantos)
	for _, m in Regras.marcos(quantos - 1, quantos, TOTAL) do
		acenderGrupo(m.grupo, true)
		evento:FireAllClients("marco", m.titulo)
	end
	if quantos >= TOTAL then
		task.spawn(despertar)
	end
end

local function procurar()
	for jogador, s in sessoes do
		local personagem = jogador.Character
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		local humano = personagem and personagem:FindFirstChildOfClass("Humanoid")
		if raiz and humano and humano.Health > 0 then
			local p = raiz.Position
			if fase == "escuro" then
				for i, luz in lago do
					if not acesos[i] and (luz.Position - p).Magnitude < Regras.ALCANCE then
						acender(i, jogador)
					end
				end
			end
			for k, onde in Vale.VAGALUMES do
				local tem = Regras.somar(s.salvo, s.ganhos).vagalumes
				if bit32.extract(tem, k - 1) == 0 and s.carregou and (onde - p).Magnitude < Regras.ALCANCE_VAGALUME then
					s.ganhos.vagalumes = bit32.bor(s.ganhos.vagalumes, bit32.lshift(1, k - 1))
					mostrar(jogador)
					evento:FireClient(jogador, "vagalume", onde, k)
				end
			end
		end
	end
end

---------------------------------------------------------------- jogadores
local function entrou(jogador)
	if sessoes[jogador] then
		return
	end
	local vazio = Regras.limpar(nil)
	local s = { salvo = vazio, base = vazio, ganhos = Regras.limpar(nil), rodada = 0, salvando = false, carregou = false }
	sessoes[jogador] = s
	local placar = Instance.new("Folder")
	placar.Name = "leaderstats"
	for _, nome in { "Lampiões", "Despertares" } do
		local v = Instance.new("IntValue")
		v.Name = nome
		v.Parent = placar
	end
	placar.Parent = jogador
	jogador.CharacterAdded:Connect(darLampiao)
	if jogador.Character then
		task.spawn(darLampiao, jogador.Character)
	end
	if loja then
		local certo, dados = tentar(function()
			return loja:GetAsync("j_" .. jogador.UserId)
		end)
		if certo and s.salvo == vazio then
			s.salvo = Regras.limpar(dados)
			s.base = s.salvo
		end
	end
	s.carregou = true
	mostrar(jogador)
end

Players.PlayerAdded:Connect(entrou)
Players.PlayerRemoving:Connect(function(jogador)
	while sessoes[jogador] and sessoes[jogador].salvando do
		task.wait(0.1)
	end
	salvar(jogador)
	sessoes[jogador] = nil
end)
game:BindToClose(function()
	local faltam = 0
	for jogador in table.clone(sessoes) do
		faltam += 1
		task.spawn(function()
			while sessoes[jogador] and sessoes[jogador].salvando do
				task.wait(0.1)
			end
			salvar(jogador)
			faltam -= 1
		end)
	end
	local limite = os.clock() + 25
	while faltam > 0 and os.clock() < limite do
		task.wait(0.1)
	end
end)

novaNoite()
for _, jogador in Players:GetPlayers() do
	task.spawn(entrou, jogador)
end
task.spawn(function()
	while true do
		task.wait(120)
		for jogador in table.clone(sessoes) do
			task.spawn(salvar, jogador)
		end
	end
end)
while true do
	task.wait(0.12)
	procurar()
end
