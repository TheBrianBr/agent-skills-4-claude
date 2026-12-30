-- Movimento só na tela de cada jogador: lampiões boiando e cachoeiras descendo.
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local vale = workspace:WaitForChild("Vale", 60)
if not vale then
	return
end
task.wait(1)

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
	if acumulado < 1 / 30 or GuiService.ReducedMotionEnabled then
		return
	end
	acumulado = 0
	local t = os.clock()
	for i, base in bases do
		novos[i] = base + Vector3.new(0, math.sin(t * 1.1 + fases[i]) * 0.22, 0)
	end
	for i, base in fiosBase do
		local h = alturas[i]
		local y = (base.Y - t * 26 - i * 7) % h + fios[i].Size.Y / 2
		novosFios[i] = CFrame.new(base.X, y, base.Z)
	end
	workspace:BulkMoveTo(partes, novos, Enum.BulkMoveMode.FireCFrameChanged)
	workspace:BulkMoveTo(fios, novosFios, Enum.BulkMoveMode.FireCFrameChanged)
end)
