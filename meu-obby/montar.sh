#!/usr/bin/env bash
# Gera 1-COLE-NO-ROBLOX.txt (script único) e MEU-OBBY.rbxlx a partir dos .luau. Uso: ./montar.sh [caminho-do-rojo]
set -euo pipefail
cd "$(dirname "$0")"
python3 - <<'P'
s = open("Obby.server.luau", encoding="utf-8").read()
kit = open("KitVisual.luau", encoding="utf-8").read().replace("--!nonstrict\n", "", 1)
linhas = s.split("\n")
i = next(n for n, l in enumerate(linhas) if l.startswith("local Kit = require("))
linhas[i] = "local Kit = (function()\n" + kit.rstrip() + "\nend)()"
open("1-COLE-NO-ROBLOX.txt", "w", encoding="utf-8").write("\n".join(linhas))
P
"${1:-rojo}" build default.project.json -o MEU-OBBY.rbxlx
