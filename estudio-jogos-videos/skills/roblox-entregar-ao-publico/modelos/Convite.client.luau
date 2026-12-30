--!strict
-- Botão "Chamar amigos". Coloque em StarterPlayer > StarterPlayerScripts.
-- Só aparece para quem pode convidar, fica fora do analógico e do pulo do celular e não dá prêmio.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")

local FRASE = "Chamar amigos"
local ESPERA = 25 -- segundos de jogo antes de aparecer, para não atrapalhar o começo

local jogador = Players.LocalPlayer

local function podeConvidar(): boolean
	local ok, pode = pcall(function()
		return SocialService:CanSendGameInviteAsync(jogador)
	end)
	return ok and pode == true
end

task.wait(ESPERA)
if not podeConvidar() then
	return
end

local tela = Instance.new("ScreenGui")
tela.Name = "ConviteTela"
tela.ResetOnSpawn = false
tela.DisplayOrder = 3

local botao = Instance.new("TextButton")
botao.Name = "Convidar"
botao.AnchorPoint = Vector2.new(1, 0.5)
botao.Position = UDim2.new(1, -12, 0.36, 0)
botao.Size = UDim2.fromOffset(148, 44)
botao.BackgroundColor3 = Color3.fromRGB(28, 24, 42)
botao.BackgroundTransparency = 0.15
botao.Text = FRASE
botao.TextColor3 = Color3.fromRGB(255, 244, 224)
botao.TextSize = 17
botao.Font = Enum.Font.GothamBold
botao.Parent = tela

local canto = Instance.new("UICorner")
canto.CornerRadius = UDim.new(0, 14)
canto.Parent = botao

local borda = Instance.new("UIStroke")
borda.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
borda.Color = Color3.fromRGB(255, 190, 96)
borda.Thickness = 1.5
borda.Transparency = 0.4
borda.Parent = botao

local ocupado = false
botao.Activated:Connect(function()
	if ocupado then
		return
	end
	ocupado = true
	if podeConvidar() then
		local ok, erro = pcall(function()
			SocialService:PromptGameInvite(jogador)
		end)
		if not ok then
			warn("Convite não abriu:", erro)
		end
	end
	GuiService.SelectedObject = nil
	task.wait(1)
	ocupado = false
end)

tela.Parent = jogador:WaitForChild("PlayerGui")
