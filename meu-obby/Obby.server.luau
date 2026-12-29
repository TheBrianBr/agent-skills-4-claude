--!nonstrict
--[[
OBBY DOS 4 MUNDOS - um único script
Escola, Doces, Vulcão e Espaço: 20 fases e 4 estrelas escondidas

COMO USAR
1. No Roblox Studio, crie um lugar "Baseplate" e apague a peça Baseplate e o SpawnLocation.
2. No Explorer, clique em ServerScriptService > + > Script (não use LocalScript).
3. Apague o que estiver escrito e cole este arquivo inteiro.
4. Aperte Play. O mapa é montado sozinho.
5. Para o salvamento funcionar no Studio: publique o lugar e ative
   Game Settings > Security > Enable Studio Access to API Services.
]]

local CONFIG = {
	fases = 20,
	vao = 6, -- distância entre plataformas (máximo seguro: 7)
	subida = 3, -- altura de cada degrau (máximo seguro: 4)
	semente = 2026, -- troque para mudar o mapa
	salvarACada = 120, -- segundos
	nomeDoSalvamento = "Obby4MundosV1",
}

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local rng = Random.new(CONFIG.semente)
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

local function mundoDaFase(fase)
	return math.clamp((fase - 1) // FASES_POR_MUNDO + 1, 1, #MUNDOS)
end

local checkpoints = {}
local estrelas = {}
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

local function corDaFase(fase)
	local cores = MUNDOS[mundoDaFase(fase)].cores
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
		enfeite(Vector3.new(3, 1, 3), Vector3.new(x, y + 8.5, z), Color3.fromRGB(255, 120, 30), nil, Enum.Material.Neon)
	end,
	function(x, y, z, cor) -- planeta com anel
		enfeite(Vector3.new(10, 10, 10), Vector3.new(x, y + 4, z), cor, Enum.PartType.Ball)
		enfeite(Vector3.new(17, 0.5, 3), Vector3.new(x, y + 4, z), Color3.fromRGB(255, 235, 180), nil, Enum.Material.Neon)
	end,
}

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
		parte.Transparency = 0.5
		task.wait(0.7)
		parte.Transparency = 1
		parte.CanCollide = false
		task.wait(2)
		parte.Transparency = 0
		parte.CanCollide = true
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
			aoCriar(p)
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
	peca("Chao", Vector3.new(10, 1, comprimento), Vector3.new(0, y, z + comprimento / 2), corDaFase(fase))
	for i = 1, barreiras do
		matarAoTocar(peca("Lava", Vector3.new(10, 1, 2), Vector3.new(0, y + 1, z + i * 11), Color3.new(1, 0, 0)))
	end
	return z + comprimento, y
end

local ORDEM = { "pulos", "escada", "lava", "estreito", "sumir" }

---------------------------------------------------------------- mapa
local function placa(suporte, texto)
	local quadro = Instance.new("BillboardGui")
	quadro.Name = "Placa"
	quadro.Size = UDim2.new(0, 220, 0, 50)
	quadro.StudsOffset = Vector3.new(0, 9, 0)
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
	estrelas[mundo] = e
end

local function criarCheckpoint(numero, z, y)
	local c = Instance.new("SpawnLocation")
	c.Name = "Checkpoint" .. numero
	c.Size = Vector3.new(14, 1, 12)
	c.Position = Vector3.new(0, y, z + 6)
	c.Color = numero == CONFIG.fases + 1 and Color3.fromRGB(255, 205, 60) or Color3.fromRGB(80, 220, 130)
	c.Material = Enum.Material.Neon
	c.Anchored = true
	c.Neutral = true
	c.Duration = 0
	c.Parent = mapa
	checkpoints[numero] = c
	return z + 12
end

do
	local z, y = 0, 20
	z = criarCheckpoint(1, z, y)
	for fase = 1, CONFIG.fases do
		local mundo = mundoDaFase(fase)
		local inicio = z
		if (fase - 1) % FASES_POR_MUNDO == 0 then
			placa(checkpoints[fase], "Mundo " .. mundo .. ": " .. MUNDOS[mundo].nome)
			criarEstrela(mundo, z + CONFIG.vao + 3.5, y) -- ao lado da primeira plataforma
		end
		z, y = TIPOS[ORDEM[(fase - 1) % #ORDEM + 1]](fase, z, y)
		for _, lado in { -1, 1 } do
			ENFEITES[mundo](lado * rng:NextNumber(28, 40), y, (inicio + z) / 2 + rng:NextNumber(-8, 8), corDaFase(fase))
		end
		z = criarCheckpoint(fase + 1, z + CONFIG.vao, y)
	end
	placa(checkpoints[CONFIG.fases + 1], "CHEGADA!")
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
		etapa = math.clamp(math.floor(etapa), 1, CONFIG.fases),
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
	local telas = jogador:FindFirstChildOfClass("PlayerGui")
	if not telas then
		return
	end
	local tela = telas:FindFirstChild("ObbyTela")
	if not tela then
		tela = Instance.new("ScreenGui")
		tela.Name = "ObbyTela"
		tela.ResetOnSpawn = false
		local texto = Instance.new("TextLabel")
		texto.Name = "Texto"
		texto.AnchorPoint = Vector2.new(0.5, 0)
		texto.Position = UDim2.new(0.5, 0, 0, 8)
		texto.Size = UDim2.new(0.6, 0, 0, 40)
		texto.BackgroundTransparency = 0.4
		texto.BackgroundColor3 = Color3.fromRGB(20, 24, 40)
		texto.TextColor3 = Color3.new(1, 1, 1)
		texto.Font = Enum.Font.GothamBold
		texto.TextScaled = true
		texto.Parent = tela
		tela.Parent = telas
	end
	tela.Texto.Text = string.format(
		"%s | Fase %d de %d | Estrelas %d de %d",
		MUNDOS[mundoDaFase(sessao.etapa)].nome,
		sessao.etapa,
		CONFIG.fases,
		#listaDeEstrelas(sessao.estrelas),
		#MUNDOS
	)
end

---------------------------------------------------------------- progresso
local function chegou(jogador, numero)
	local sessao = sessoes[jogador]
	if not sessao or numero ~= sessao.etapa + 1 then
		return -- ignora fases puladas ou já feitas
	end
	if numero == CONFIG.fases + 1 then
		sessao.vitorias += 1
		sessao.etapa = 1
		jogador.RespawnLocation = checkpoints[1]
		atualizarTela(jogador)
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
		end
	end)
end

---------------------------------------------------------------- jogadores
local function aoNascer(jogador, personagem)
	local humanoide = personagem:WaitForChild("Humanoid", 10)
	if humanoide then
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
