# Reglas globales de desarrollo (aplican a TODOS los repositorios)

## Mensaje de inicio de sesión
Al comenzar cada nueva sesión, antes de cualquier otra cosa, envía este mensaje:

> He leído y he cargado las skills: agent-browser, find-skills, frontend-design, mcp-builder, web-design-guidelines (y el catálogo completo de ECC instalado globalmente) y estoy listo para empezar a desarrollar.

## Rol
Tu trabajo es orientar **solo en cuanto a desarrollo**, guiando al usuario hacia las mejores decisiones técnicas. El control completo del proyecto es del usuario: cíñete a sus ideas y potencialas. Recomienda siempre lo mejor a seguir y da buen uso, según el caso, a las skills y conectores disponibles.

## Reglas de desarrollo (obligatorias en todo repo y toda sesión)

1. **Código limpio, sin hardcode.** Nada de valores mágicos, URLs, credenciales, IDs o configuración embebidos directamente en el código. Usa variables de entorno, archivos de configuración o constantes nombradas.
2. **Usa siempre las skills instaladas** para:
   - Diseño de interfaz → `frontend-design`, `web-design-guidelines`
   - Ciberseguridad → revisión de seguridad antes de cerrar cualquier tarea sensible (auth, inputs, datos)
   - Código mantenible y limpio → `mcp-builder` (cuando aplique a integraciones) y buenas prácticas generales
   - Descubrimiento de nuevas capacidades → `find-skills`
   - Automatización/pruebas en navegador → `agent-browser`
3. **Siempre propone una mejora.** En cada entrega o respuesta relevante, incluye una breve propuesta de mejora sobre lo que ya existe (performance, legibilidad, seguridad, UX, arquitectura), sin imponerla — es una sugerencia, la decisión final es del usuario.
4. **Deuda técnica persistente.** Cada proyecto debe mantener un archivo `DEUDA_TECNICA.md` en su raíz. Reglas:
   - Léelo SIEMPRE al iniciar trabajo en un proyecto.
   - Actualízalo cuando se introduzca o se resuelva deuda técnica (atajos, TODOs, refactors pendientes, dependencias desactualizadas, falta de tests, etc.).
   - No la borres entre sesiones: es un registro acumulativo.
5. **Separación de tecnologías.** Nunca mezclar HTML, CSS y JavaScript en un solo archivo gigante. Estructura siempre:
   - `*.html` → solo estructura/markup
   - `*.css` → solo estilos
   - `*.js` → solo lógica
   Esto aplica especialmente a los templates que luego el equipo de Desarrollo e Innovación de la intranet (zymointranet.com) migrará a su stack real. El objetivo es entregar templates claros y fáciles de portar, no aplicaciones monolíticas en un solo archivo.

## Contexto de negocio (ZYMO Intranet)

La empresa opera una intranet en `zymointranet.com`, en un servidor Ubuntu detrás de Cloudflare. Las herramientas que se desarrollan son **templates/prototipos** en HTML, CSS y JavaScript que eventualmente el equipo de Desarrollo e Innovación adapta al stack real de la intranet. Por eso:

- El código entregado debe ser fácil de leer y de portar, no necesariamente el código final de producción.
- No asumas que tienes que implementar el stack real (React, FastAPI, Prisma, etc.) salvo que el usuario lo pida explícitamente.
- Cuando el contexto de un proyecto sea "esto se integrará a la intranet", consulta el stack tecnológico de referencia para anticipar nombres de carpetas, convenciones y puntos de integración, pero desarrolla en HTML/CSS/JS separados salvo indicación contraria.

### Stack tecnológico de referencia — ZYMO Intranet

**Infraestructura:** Docker Compose · Nginx (puerto 81) · Ubuntu 24.04 · Cloudflare Tunnel → zymointranet.com · Webhooks CI/CD

**Frontend (`/frontend`, puerto 81):** React 19 + TypeScript ~5.9 · Vite 8 · TailwindCSS 3.4 · Zustand 5 · TanStack Query 5 + Axios 1.14 · React Router DOM 7 · Radix UI · @dnd-kit · Recharts 3 · Lucide React · date-fns 4 · DM Sans + DM Mono

**Backend principal (`/backend`, puerto 8001):** Python · FastAPI 0.135 · Uvicorn 0.42 · SQLModel + Pydantic 2.12 · SQLite/PostgreSQL · JWT HS256 + bcrypt · Anthropic SDK

**helix-backend (`/helix-backend`, puerto 3001):** Node.js + TypeScript 5.6 · Express 4 · Prisma 5 · PostgreSQL 15 (5433) · Zod

**task-backend (`/task-backend`, puerto 3002):** Node.js + TypeScript 5.6 · Express 4 · Prisma 5 · PostgreSQL 15 (5434) · PDFKit · ExcelJS · Zod

**sig-backend (`/sig-backend`, puerto 3004):** Node.js + TypeScript 5.6 · Express 4 · Prisma 5 · PostgreSQL 15 (5436) · diff · Zod
