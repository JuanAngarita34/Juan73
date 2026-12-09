#!/usr/bin/env bash
# Verifica la instalación local de Claude Code + ECC + reglas globales. Solo lee; no modifica nada.
set -u

CLAUDE_DIR="${HOME}/.claude"
RULES_HEADER="# Reglas globales de desarrollo (aplican a TODOS los repositorios)"
MIN_NODE_MAJOR=18
ok=0
fail=0

pass() { echo "  [OK]    $1"; ok=$((ok + 1)); }
bad()  { echo "  [FALLA] $1"; fail=$((fail + 1)); }
info() { echo "  [INFO]  $1"; }

echo "== Herramientas =="
if command -v node >/dev/null 2>&1; then
  node_major=$(node -p 'process.versions.node.split(".")[0]')
  if [ "$node_major" -ge "$MIN_NODE_MAJOR" ]; then pass "Node $(node -v)"; else bad "Node $(node -v) (se requiere >= ${MIN_NODE_MAJOR})"; fi
else
  bad "Node no encontrado en esta terminal"
fi
command -v git >/dev/null 2>&1 && pass "$(git --version)" || bad "git no encontrado"
command -v claude >/dev/null 2>&1 && pass "Claude Code $(claude --version 2>/dev/null | head -1)" || info "CLI 'claude' no está en el PATH de esta terminal (normal si usas solo la app de escritorio)"

echo "== Reglas globales =="
if [ -f "${CLAUDE_DIR}/CLAUDE.md" ] && [ "$(head -1 "${CLAUDE_DIR}/CLAUDE.md" | tr -d '\r\357\273\277')" = "$RULES_HEADER" ]; then
  pass "CLAUDE.md global presente"
else
  bad "CLAUDE.md global ausente o con otro contenido"
fi

echo "== settings.json =="
settings="${CLAUDE_DIR}/settings.json"
if [ -f "$settings" ]; then
  SETTINGS_PATH="$settings" node -e '
    const fs = require("fs");
    const raw = fs.readFileSync(process.env.SETTINGS_PATH);
    if (raw[0] === 0xff || raw[0] === 0xfe) { console.log("ENC"); process.exit(); }
    let s; try { s = JSON.parse(raw.toString("utf8").replace(/^﻿/, "")); } catch { console.log("JSON"); process.exit(); }
    if (s.includeCoAuthoredBy === false) console.log("COAUTHOR");
    if (s.hooks && Object.keys(s.hooks).length) console.log("HOOKS");
    console.log("PARSED");
  ' > /tmp/ecc-settings-check.txt 2>&1
  grep -q ENC /tmp/ecc-settings-check.txt && bad "settings.json está en UTF-16; reescríbelo en UTF-8"
  grep -q JSON /tmp/ecc-settings-check.txt && bad "settings.json no es JSON válido"
  grep -q PARSED /tmp/ecc-settings-check.txt && pass "settings.json es JSON válido"
  grep -q COAUTHOR /tmp/ecc-settings-check.txt && bad "includeCoAuthoredBy=false (coautoría desactivada)" || true
  grep -q HOOKS /tmp/ecc-settings-check.txt && bad "settings.json tiene hooks configurados" || pass "Sin hooks en settings.json"
  rm -f /tmp/ecc-settings-check.txt
else
  info "No existe settings.json (Claude Code usa valores por defecto)"
fi

echo "== ECC =="
state="${CLAUDE_DIR}/ecc/install-state.json"
if [ -f "$state" ]; then
  STATE_PATH="$state" node -e '
    const s = require(process.env.STATE_PATH);
    const fs = require("fs");
    const missing = s.operations.filter(o => o.destinationPath && !fs.existsSync(o.destinationPath));
    const sel = s.resolution.selectedModules || [];
    console.log(`PROFILE ${s.request.profile}`);
    console.log(`HOOKS ${s.request.hookConsent} ${sel.includes("hooks-runtime")}`);
    console.log(`FILES ${s.operations.length} ${missing.length}`);
    console.log(`MODULES ${sel.length}`);
    console.log(`DATE ${s.installedAt}`);
  ' > /tmp/ecc-state-check.txt 2>&1
  read -r _ profile < <(grep ^PROFILE /tmp/ecc-state-check.txt)
  read -r _ consent hooks_mod < <(grep ^HOOKS /tmp/ecc-state-check.txt)
  read -r _ total missing < <(grep ^FILES /tmp/ecc-state-check.txt)
  read -r _ modules < <(grep ^MODULES /tmp/ecc-state-check.txt)
  read -r _ date < <(grep ^DATE /tmp/ecc-state-check.txt)
  [ "$profile" = "full" ] && pass "Perfil full (${modules} módulos, instalado ${date})" || bad "Perfil instalado: ${profile}"
  [ "$hooks_mod" = "false" ] && pass "Hooks de ECC no instalados (consentimiento: ${consent})" || bad "El módulo hooks-runtime está instalado"
  [ "$missing" = "0" ] && pass "Los ${total} archivos de ECC están en su lugar" || bad "${missing} de ${total} archivos de ECC faltan"
  rm -f /tmp/ecc-state-check.txt
else
  bad "No se encontró ${state} (ECC no instalado)"
fi
echo "  skills=$(ls "${CLAUDE_DIR}/skills" 2>/dev/null | wc -l) commands=$(ls "${CLAUDE_DIR}/commands" 2>/dev/null | wc -l) agents=$(ls "${CLAUDE_DIR}/agents" 2>/dev/null | wc -l)"

if [ -d "${HOME}/ecc/.git" ]; then
  git -C "${HOME}/ecc" fetch -q origin 2>/dev/null
  behind=$(git -C "${HOME}/ecc" rev-list --count HEAD..@{u} 2>/dev/null || echo "?")
  [ "$behind" = "0" ] && pass "Clon ~/ecc actualizado" || info "Clon ~/ecc tiene ${behind} commits nuevos disponibles"
fi

echo
echo "Resultado: ${ok} OK, ${fail} fallas"
[ "$fail" -eq 0 ]
