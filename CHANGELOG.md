# Cambios

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y versiones [SemVer](https://semver.org/lang/es/).

## [Sin publicar]

## [0.1.1] - 2026-12-19

### Corregido
- El banner vuelve a usar las letras `█╗` originales de la terminal, pintadas en rojo de marca, en lugar de los bloques sólidos.

## [0.1.0] - 2026-12-19

### Agregado
- Comando `auto` general, para cualquier proyecto, con 37 comandos en castellano escritos con dos guiones y agrupados: configuración inicial, día a día, ramas, Pull Requests, despliegue, rescate y errores, GitHub y repos, herramienta.
- Un archivo por comando en `commands/`, con cabeceras `# GRUPO:`, `# DESCRIPCION:` y `# USO:` que arman la ayuda.
- Comandos propios de cada proyecto en `.automations/commands/` (`--nuevo-comando`) y hooks en `.automations.json` (`construir`, `ver`, `antesDeDesplegar`, `despuesDeDesplegar`).
- Flujo `feature/… → dev → main` con tags `vX.Y.Z`, `--despliegue-prod`, `--revertir-prod` y `--release`.
- Pull Requests con `gh`, rescate (`--apartar`, `--conflictos`, `--deshacer-*`) y repos (`--publicar-repo`, `--visibilidad`, `--exportar-publico`).
- Diseño de terminal: prompt de oh-my-posh con hora y banner en rojo.
- `instalar.ps1` / `desinstalar.ps1` con respaldo del perfil, bloque idempotente y reemplazo del bloque viejo `automations`.
- Prueba de humo de punta a punta y workflows de CI y de release.

[Sin publicar]: https://github.com/angeltarcayadev/auto-cli-showcase/compare/v0.1.1...HEAD
[0.1.1]: https://github.com/angeltarcayadev/auto-cli-showcase/releases/tag/v0.1.1
[0.1.0]: https://github.com/angeltarcayadev/auto-cli-showcase/releases/tag/v0.1.0
