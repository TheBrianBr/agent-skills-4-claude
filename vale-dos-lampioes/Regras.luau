--!strict
-- Contas do jogo, separadas do resto para poderem ser testadas.
local Regras = {}

Regras.ALCANCE = 7.5 -- distância para acender um lampião
Regras.ALCANCE_VAGALUME = 5
-- Quando tantos por cento do lago estiverem acesos, outra parte do vale acorda.
Regras.MARCOS = {
	{ parte = 0.25, grupo = "casas1", titulo = "A vila abriu as janelas" },
	{ parte = 0.5, grupo = "ponte", titulo = "A ponte se acendeu" },
	{ parte = 0.75, grupo = "casas2", titulo = "O vale inteiro está vendo" },
}

export type Dados = { lampioes: number, despertares: number, vagalumes: number, melhor: number }

local function inteiro(v: any): number
	local n = tonumber(v)
	return if n and n == n and n > 0 and n < 1e9 then math.floor(n) else 0
end

function Regras.limpar(d: any): Dados
	local t = if type(d) == "table" then d else {}
	return {
		lampioes = inteiro(t.lampioes),
		despertares = inteiro(t.despertares),
		vagalumes = bit32.band(inteiro(t.vagalumes), 31),
		melhor = inteiro(t.melhor), -- 0 = ainda não tem
	}
end

function Regras.melhorTempo(a: number, b: number): number
	return if a == 0 then b elseif b == 0 then a else math.min(a, b)
end

-- Junta o que está salvo com o que o jogador fez agora. Nunca diminui nada.
function Regras.somar(salvo: Dados, ganhos: Dados): Dados
	return {
		lampioes = salvo.lampioes + ganhos.lampioes,
		despertares = salvo.despertares + ganhos.despertares,
		vagalumes = bit32.bor(salvo.vagalumes, ganhos.vagalumes),
		melhor = Regras.melhorTempo(salvo.melhor, ganhos.melhor),
	}
end

function Regras.quantos(mascara: number): number
	local n = 0
	for i = 0, 4 do
		n += bit32.extract(mascara, i)
	end
	return n
end

function Regras.tempo(segundos: number): string
	local s = math.max(0, math.floor(segundos))
	return string.format("%d:%02d", s // 60, s % 60)
end

-- Cada lampião toca a próxima nota de uma escala que sempre soa bem. Sobe e volta.
function Regras.nota(n: number): number
	local escala = { 0, 2, 4, 7, 9, 12, 14, 16, 19, 21 }
	local i = (n - 1) % 18
	return 2 ^ ((escala[(if i < 10 then i else 18 - i) + 1] - 9) / 12)
end

-- Marcos que passaram a valer entre "antes" e "agora".
function Regras.marcos(antes: number, agora: number, total: number)
	local lista = {}
	for _, m in Regras.MARCOS do
		local alvo = math.ceil(total * m.parte)
		if antes < alvo and agora >= alvo then
			table.insert(lista, m)
		end
	end
	return lista
end

return Regras
