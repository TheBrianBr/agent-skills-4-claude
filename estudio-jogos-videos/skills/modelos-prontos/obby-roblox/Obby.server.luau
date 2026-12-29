--!nonstrict
--[[
OBBY PRONTO - um único script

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
	nomeDoSalvamento = "ObbyV1",
}

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local rng = Random.new(CONFIG.semente)
local mapa = Instance.new("Folder")
mapa.Name = "Obby"
mapa.Parent = workspace

local checkpoints = {}
local sessoes = {} -- [Player] = { etapa, vitorias }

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
	return Color3.fromHSV((fase * 0.07) % 1, 0.6, 1)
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
	for _ = 1, quantidade do
		z += CONFIG.vao
		y += subida
		local p = peca(
			"Plataforma",
			Vector3.new(largura, 1, comprimento),
			Vector3.new(rng:NextNumber(-1, 1), y, z + comprimento / 2),
			corDaFase(fase)
		)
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
	local comprimento = 44
	peca("Chao", Vector3.new(10, 1, comprimento), Vector3.new(0, y, z + comprimento / 2), corDaFase(fase))
	for i = 1, 3 do
		matarAoTocar(peca("Lava", Vector3.new(10, 1, 2), Vector3.new(0, y + 1, z + i * 11), Color3.new(1, 0, 0)))
	end
	return z + comprimento, y
end

local ORDEM = { "pulos", "escada", "lava", "estreito", "sumir" }

---------------------------------------------------------------- mapa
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
		z, y = TIPOS[ORDEM[(fase - 1) % #ORDEM + 1]](fase, z, y)
		z = criarCheckpoint(fase + 1, z + CONFIG.vao, y)
	end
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
	return {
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

-- Só grava se houver avanço; assim, uma falha ao carregar nunca apaga o progresso.
local function salvar(jogador)
	local sessao = sessoes[jogador]
	if not loja or not sessao then
		return
	end
	local novo = { etapa = sessao.etapa, vitorias = sessao.vitorias }
	tentar(function()
		return loja:UpdateAsync("j_" .. jogador.UserId, function(antigo)
			if antigo ~= nil and not maisAvancado(novo, limpar(antigo)) then
				return nil
			end
			return novo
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
		texto.Size = UDim2.new(0.4, 0, 0, 40)
		texto.BackgroundTransparency = 0.4
		texto.BackgroundColor3 = Color3.fromRGB(20, 24, 40)
		texto.TextColor3 = Color3.new(1, 1, 1)
		texto.Font = Enum.Font.GothamBold
		texto.TextScaled = true
		texto.Parent = tela
		tela.Parent = telas
	end
	tela.Texto.Text = string.format("Fase %d de %d", sessao.etapa, CONFIG.fases)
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
	for _, nome in { "Fase", "Vitórias" } do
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
