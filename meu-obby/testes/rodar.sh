#!/usr/bin/env bash
# Testa o obby em um Roblox simulado. Requer o interpretador "luau" (https://github.com/luau-lang/luau/releases).
# Uso: ./rodar.sh [caminho-do-luau]
set -euo pipefail
cd "$(dirname "$0")"
luau="${1:-luau}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
montar() { echo '--!nonstrict'; echo "local COM_SONS = $1"; cat roblox_simulado.luau; echo 'do'; cat "$2"; echo; echo 'end'; cat teste.luau; }
rodar() { "$luau" "$1" > "$1.txt" 2>&1 || { grep -v '^PECA' "$1.txt"; exit 1; }; grep -v '^PECA' "$1.txt"; }
montar false ../1-COLE-NO-ROBLOX.txt > "$tmp/tudo.luau"
rodar "$tmp/tudo.luau"
# outra vez, com números de áudio preenchidos
python3 - ../1-COLE-NO-ROBLOX.txt "$tmp/jogo.luau" <<'P'
import re, sys
s = open(sys.argv[1], encoding="utf-8").read()
for i, n in enumerate(["fase", "mundo", "estrela", "vitoria", "queda"], 1):
    s, k = re.subn(rf"(\t{n} = )0,", rf"\g<1>{i},", s, count=1); assert k == 1
s, k = re.subn(r"musica = \{ 0, 0, 0, 0, 0 \}", "musica = { 11, 12, 13, 14, 15 }", s); assert k == 1
open(sys.argv[2], "w", encoding="utf-8").write(s)
P
montar true "$tmp/jogo.luau" > "$tmp/sons.luau"
echo "--- com sons próprios"
rodar "$tmp/sons.luau" | tail -4
