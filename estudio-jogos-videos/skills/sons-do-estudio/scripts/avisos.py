"""Liga ou desliga os avisos sonoros do Claude Code neste computador.
Uso: python3 avisos.py ligar | desligar | testar"""
import json, platform, shutil, subprocess, sys
from pathlib import Path

ORIGEM = Path(__file__).resolve().parent.parent / "avisos"
CLAUDE = Path.home() / ".claude"
PASTA = CLAUDE / "sons-do-estudio"
AJUSTES = CLAUDE / "settings.json"
EVENTOS = {"SessionStart": "comecou", "Stop": "terminou", "Notification": "preciso-de-voce", "SubagentStop": "ajudante-terminou", "SessionEnd": "ate-logo"}


def comando(nome):
    arq = (PASTA / f"{nome}.wav").as_posix()
    if platform.system() == "Windows":
        return f"powershell.exe -NoProfile -Command \"(New-Object Media.SoundPlayer '{arq}').PlaySync()\""
    if platform.system() == "Darwin":
        return f"afplay '{arq}' || true"
    return f"(paplay '{arq}' || pw-play '{arq}' || aplay -q '{arq}' || ffplay -nodisp -autoexit -loglevel quiet '{arq}') >/dev/null 2>&1 || true"


def gancho(nome, **extra):
    return {"type": "command", "command": comando(nome), "async": True, "timeout": 10, **extra}


def limpar(hooks):
    """Tira só o que este script colocou; os outros hooks ficam."""
    for evento in list(hooks):
        grupos = []
        for g in hooks[evento]:
            antes = g.get("hooks", [])
            resto = [h for h in antes if "sons-do-estudio" not in h.get("command", "")]
            if resto or not antes:
                grupos.append({**g, "hooks": resto} if antes else g)
        if grupos:
            hooks[evento] = grupos
        else:
            del hooks[evento]


def main(acao):
    if acao == "testar":
        return subprocess.run(comando("terminou"), shell=True).returncode
    ajustes = json.loads(AJUSTES.read_text(encoding="utf-8")) if AJUSTES.exists() else {}
    if AJUSTES.exists():
        shutil.copy2(AJUSTES, AJUSTES.with_name("settings.antes-dos-sons.json"))
    hooks = ajustes.setdefault("hooks", {})
    limpar(hooks)
    if acao == "ligar":
        PASTA.mkdir(parents=True, exist_ok=True)
        for nome in [*EVENTOS.values(), "enviado"]:
            shutil.copy2(ORIGEM / f"{nome}.wav", PASTA)
        for evento, nome in EVENTOS.items():
            hooks.setdefault(evento, []).append({"hooks": [gancho(nome)]})
        # só quando algo é enviado para o GitHub
        hooks.setdefault("PostToolUse", []).append({"matcher": "Bash", "hooks": [gancho("enviado", **{"if": "Bash(git push *)"})]})
    if not hooks:
        del ajustes["hooks"]
    AJUSTES.write_text(json.dumps(ajustes, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print("Avisos ligados. Reinicie o Claude Code." if acao == "ligar" else "Avisos desligados.")


if len(sys.argv) != 2 or sys.argv[1] not in ("ligar", "desligar", "testar"):
    sys.exit(__doc__)
sys.exit(main(sys.argv[1]))
