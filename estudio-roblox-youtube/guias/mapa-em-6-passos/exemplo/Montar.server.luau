-- Monta o vale quando o jogo começa. Troque o 6 por 0, 1, 2, 3, 4 ou 5 para ver cada passo.
local PASSO = 6
local Vale = require(game:GetService("ReplicatedStorage"):WaitForChild("Vale"))
Vale.montar(PASSO)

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
