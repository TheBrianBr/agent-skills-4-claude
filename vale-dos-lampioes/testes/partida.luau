local function ok(c, t) if not c then error("ERRO " .. t) end print("ok  " .. t) end
local Vale, Regras = MODULOS.Vale, MODULOS.Regras
task.spawn(SERVIDOR)
avancar(4)
local vale = workspace.Vale
local lago = Vale.grupo(vale, "lago")
local total = #lago
local function acesas(g) local n = 0 for _, p in Vale.grupo(vale, g) do if p.Material == "Neon" then n += 1 end end return n end
ok(vale:GetAttribute("Fase") == "escuro" and acesas("lago") == 0 and acesas("ponte") == 0 and acesas("olhos") == 0, "começa tudo apagado, " .. total .. " lampiões")
ok(#Vale.palpebras == 4 and Vale.palpebras[1].peca.Transparency == 0, "coruja de olhos fechados")
BANCO.j_9 = { lampioes = 500, despertares = 3, vagalumes = 1, melhor = 90 }
local a, b, c = entrarJogador(9), entrarJogador(2), entrarJogador(3)
task.spawn(CLIENTE)
avancar(1)
local tela, cinema = a.PlayerGui.ValeTela, a.PlayerGui.ValeCinema
ok(cinema.Abertura.Visible and workspace.CurrentCamera.CameraType == "Scriptable", "abertura com câmera de cinema")
cinema.Abertura.Entrar.Activated:Fire()
avancar(1.5)
ok(workspace.CurrentCamera.CameraType == "Custom" and tela.Aviso.Titulo.Text == "Acorde a coruja", "botão entra no jogo e mostra o objetivo")
ok(a.leaderstats["Lampiões"].Value == 500 and a:GetAttribute("Vagalumes") == 1, "carregou o que estava salvo")
ok(a.Character:FindFirstChild("LampiaoDeMao") ~= nil, "lampião na mão")
local function ir(j, p) j.Character.HumanoidRootPart.Position = p avancar(0.3) end
ir(a, Vale.VAGALUMES[2])
ok(a:GetAttribute("Vagalumes") == 3 and tela.Aviso.Linha.Text == "2 de 5 encontrados", "vaga-lume dourado achado")
ir(a, Vector3.new(0, 200, 0))
local vistos, faltavam = {}, nil
for i, p in lago do
	if p.Material ~= "Neon" then ir(if i % 2 == 0 then b else a, p.Position) end
	local n = vale:GetAttribute("Acesos")
	if n / total >= 0.25 and not vistos[1] then vistos[1] = acesas("casas1") > 0 end
	if n / total >= 0.5 and not vistos[2] then vistos[2] = acesas("ponte") > 0 end
	if total - n == 3 then local g = 0 for _, x in tela:GetChildren() do if x.Name == "Guia" then g += 1 end end faltavam = g end
end
ok(vistos[1] and vistos[2], "vila e ponte acendem nos marcos")
ok(faltavam == 3, "guias mostram os últimos lampiões")
ok(vale:GetAttribute("Fase") == "desperta" and acesas("lago") == total, "todos acesos: a coruja desperta")
avancar(6)
ok(acesas("olhos") == 2 and Vale.palpebras[1].peca.Transparency == 1, "olhos abertos e acesos")
ok(a.leaderstats.Despertares.Value == 4 and b.leaderstats.Despertares.Value == 1 and c.leaderstats.Despertares.Value == 0, "só ganha despertar quem ajudou")
ok(cinema.Fim.Visible and cinema.Fim.Tempo.Text:match("^%d+:%d%d$"), "tela final com tempo " .. cinema.Fim.Tempo.Text)
ok(BANCO.j_9.despertares == 4 and BANCO.j_9.vagalumes == 3 and BANCO.j_9.lampioes > 500 and BANCO.j_2.despertares == 1, "salvou sem perder o que já tinha")
for _ = 1, 60 do avancar(1) end
ok(vale:GetAttribute("Fase") == "escuro" and vale:GetAttribute("Acesos") <= 2 and workspace.CurrentCamera.CameraType == "Custom", "a noite volta e outra rodada começa")
local n = 0 for _, x in workspace.EfeitosDoVale:GetChildren() do if x.Name == "LanternaDePapel" or x.Name == "Anel" then n += 1 end end
ok(n == 0, "efeitos da festa foram limpos")
-- salvamento fora do ar: não pode apagar nem perder
FALHAR = true
local antes, banco = b.leaderstats["Lampiões"].Value, BANCO.j_2.lampioes
ir(b, lago[10].Position) ir(b, Vector3.new(0, 200, 0))
avancar(130)
ok(b.leaderstats["Lampiões"].Value > antes and BANCO.j_2.lampioes == banco, "servidor de dados fora do ar: progresso guardado na memória")
FALHAR = false
local agoraB = b.leaderstats["Lampiões"].Value
sair(b) avancar(1)
ok(BANCO.j_2.lampioes == agoraB, "ao voltar, salva tudo na saída, sem contar em dobro")
a.Character.Humanoid.Health = 0
local q = vale:GetAttribute("Acesos")
ir(a, lago[30].Position)
ok(vale:GetAttribute("Acesos") == q, "personagem morto não acende")
local d = Regras.limpar({ lampioes = "x", vagalumes = 999, melhor = -4, despertares = 0 / 0 })
ok(d.lampioes == 0 and d.vagalumes == 7 and d.melhor == 0 and d.despertares == 0, "dados estragados não quebram o jogo")
encerrar() avancar(2)
print("sons tocados: " .. SONS)
