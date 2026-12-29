#!/usr/bin/env bash
# Baixa, da fonte oficial e em versão fixa, material que não pode ser republicado aqui.
# Só copia arquivos; não executa nada do que baixa.
#   baixar.sh guia            guia completo de jogos Roblox (cerca de 1 MB)
#   baixar.sh referencias     artes de jogos reais e telas (cerca de 65 MB)
set -euo pipefail
destino="${BIBLIOTECA_ROBLOX:-$HOME/.cache/biblioteca-roblox}"

buscar() { # pasta, endereço, commit, [pastas...]
  local pasta="$destino/$1" url="$2" commit="$3"; shift 3
  if [ "$(git -C "$pasta" rev-parse HEAD 2>/dev/null || true)" = "$commit" ]; then echo "$pasta"; return; fi
  if [ -e "$pasta" ]; then echo "Já existe algo incompleto em $pasta. Confira e remova antes de baixar de novo." >&2; exit 1; fi
  mkdir -p "$destino"
  git init -q "$pasta"
  git -C "$pasta" remote add origin "$url"
  if [ $# -gt 0 ]; then git -C "$pasta" sparse-checkout set "$@"; fi
  git -C "$pasta" fetch -q --depth 1 --filter=blob:none origin "$commit"
  git -C "$pasta" checkout -q FETCH_HEAD
  echo "$pasta"
}

case "${1:-}" in
  guia) buscar roblox-game https://github.com/brockmartin/roblox-game-skill 3f38c3f6cce34d325b7e504bb7f39f41051d4c47 ;;
  referencias) buscar roblox-ai https://github.com/isaiahagi/roblox-ai 034eecb405d529e4a26654c0b6a5964857c875a4 \
      game-refs ui-styles map-refs x-refs docs ;;
  *) echo "Uso: baixar.sh guia | referencias" >&2; exit 2 ;;
esac
