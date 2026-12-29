#!/usr/bin/env bash
# Testa o obby em um Roblox simulado. Requer o interpretador "luau" (https://github.com/luau-lang/luau/releases).
# Uso: ./rodar.sh [caminho-do-luau]
set -euo pipefail
cd "$(dirname "$0")"
luau="${1:-luau}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
{ echo '--!nonstrict'; cat roblox_simulado.luau; echo 'do'; cat ../1-COLE-NO-ROBLOX.txt; echo; echo 'end'; cat teste.luau; } > "$tmp/tudo.luau"
"$luau" "$tmp/tudo.luau" > "$tmp/saida.txt" 2>&1 || { grep -v '^PECA' "$tmp/saida.txt"; exit 1; }
grep -v '^PECA' "$tmp/saida.txt"
