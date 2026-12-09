# Deuda técnica

Este archivo se actualiza con el paso de las sesiones. Léelo al iniciar cualquier tarea y actualízalo (sin borrar el historial) cuando se identifique o resuelva deuda técnica.

## Pendiente

- **ECC no está instalado globalmente en el equipo local.** La instalación en `~/.claude/` se hizo en un contenedor efímero de la nube y se pierde. Instalar en el equipo local (Git Bash): `git clone https://github.com/JuanAngarita34/ecc && cd ecc && ./install.sh --target claude --no-hooks javascript`, y copiar las reglas globales a `~/.claude/CLAUDE.md`.
- **Catálogo ECC sin recortar.** El repo incluye ~130 skills y ~99 commands, la mayoría fuera del stack (Kotlin, Rust, Django, etc.). No consumen contexto, pero agregan ruido. Reevaluar con `/agent-sort` cuando el repo tenga código.
- **Reglas ECC de lenguajes no usados.** `.claude/rules/ecc/` contiene reglas para ~20 lenguajes; solo `common/`, `web/`, `typescript/` y `react/` son relevantes.
- **Actualizaciones de ECC manuales.** No hay proceso para sincronizar el fork `JuanAngarita34/ecc` con el proyecto original ni para revisar cambios antes de reinstalar.

## Resuelto

- 2026-12-09 — Eliminado `.claude/.agents/` (120 archivos para Codex/OpenAI, sin uso en Claude Code).
- 2026-12-09 — Eliminado `.claude/settings.json` creado por ECC (`includeCoAuthoredBy: false`), que desactivaba la coautoría en commits sin autorización.
- 2026-12-09 — Definida en `CLAUDE.md` la prioridad de las reglas del usuario sobre las reglas de ECC.
- 2026-12-09 — Auditoría de seguridad de ECC: sin código malicioso, sin hooks activos, sin unicode oculto; 3 diferencias vs origen (solo rutas de enlaces reescritas por el instalador).
