# auto

Un asistente de comandos para Git y GitHub, en castellano, que funciona en **cualquier proyecto**. Te lleva por el flujo `feature/… → dev → main` sin que tengas que acordarte de cada comando de Git.

```powershell
auto                       # ayuda con todos los comandos, ordenados por grupo
auto --crear-rama          # empezar una tarea
auto --guardar-y-subir     # commit con formato + push
auto --despliegue-prod     # publicar a producción con versión
```

Los comandos se escriben con **dos guiones**. Cada comando es un archivo `.ps1` en [`commands/`](commands/).

## Instalar

```powershell
git clone https://github.com/angeltarcayadev/auto-cli-showcase.git
cd auto-cli
./instalar.ps1            # agrega `auto` a tu perfil de PowerShell
./instalar.ps1 -Terminal  # además instala el prompt y el banner rojo
```

Abrí una terminal nueva y escribí `auto`. Si tenías el bloque `# >>> automations >>>` de una versión anterior, el instalador lo reemplaza (con respaldo del perfil). Para quitarlo: `./desinstalar.ps1`.

Requisitos: PowerShell 5.1 o 7+, Git. Para Pull Requests y repos: [GitHub CLI](https://cli.github.com) (`gh auth login`). Revisalo con `auto --doctor`.

## Comandos

| Grupo | Comandos |
|---|---|
| Configuración inicial | `--iniciar-repo` `--conectar-remoto` `--nuevo-comando` |
| Día a día | `--estado` `--actualizar` `--guardar` `--subir` `--guardar-y-subir` `--historial` `--diferencias` |
| Ramas | `--crear-rama` `--cambiar-rama` `--listar-ramas` `--sincronizar-rama` `--terminar-rama` `--borrar-rama` |
| Pull Requests | `--crear-pr` `--actualizar-pr` `--ver-prs` `--aprobar-pr` |
| Despliegue | `--despliegue-dev` `--despliegue-prod` `--version` `--revertir-prod` `--release` `--construir` |
| Rescate y errores | `--apartar` `--recuperar` `--deshacer-cambios` `--deshacer-commit` `--revertir` `--conflictos` |
| GitHub y repos | `--publicar-repo` `--visibilidad` `--exportar-publico` |
| Herramienta | `--doctor` `--acerca` |

Detalle de cada uno: `auto --ayuda <comando>` o [docs/COMANDOS.md](docs/COMANDOS.md).

## Flujo de ramas

```
feature/mi-tarea ──► dev ──► main
   (trabajás acá)   (pruebas)  (producción, con tag vX.Y.Z)
```

No se guarda directo en `main` ni `dev` (se puede permitir con `permitirCommitEnProtegidas`). Los commits usan Conventional Commits: `feat(ui): agrega hero`.

## Funciona en cualquier proyecto: lo específico va en el proyecto

`auto` no sabe nada de tu proyecto. Lo que es propio de uno (generar un CV, compilar, correr tests) se define **dentro de ese proyecto**, de dos formas:

**1. Comandos propios** en `<proyecto>/.automations/commands/`. Se crean con `auto --nuevo-comando generar-cv` y aparecen en `auto` junto a los demás (grupo *Proyecto*). Si tienen el mismo nombre que uno global, gana el del proyecto.

**2. Hooks** en `<proyecto>/.automations.json`: comandos que `auto` ejecuta en un momento del flujo.

```json
{
  "ramaProduccion": "main",
  "ramaDesarrollo": "dev",
  "urlProd": "https://mi-sitio.com",
  "archivoVersion": "version.json",
  "changelog": "CHANGELOG.md",
  "hooks": {
    "construir": "npm run build",
    "ver": "npm run preview",
    "antesDeDesplegar": ["auto --generar-cv", "npm test"],
    "despuesDeDesplegar": ["echo publicado {tag}"]
  }
}
```

Un hook que empieza con `auto --x` llama a otro comando (global o del proyecto). Se puede usar `{version}`, `{tag}` y `{fecha}`.

Claves: `remoto`, `ramaProduccion`, `ramaDesarrollo`, `urlDev`, `urlProd`, `permitirCommitEnProtegidas`, `prefijoTag`, `archivoVersion`, `changelog`, `tiposCommit`, `hooks`. La configuración se combina así: valores por defecto → `~/.auto-cli/config.json` → `.automations.json` del proyecto.

## Migrar desde tu carpeta `automations/`

1. Ejecutá `./instalar.ps1`.
2. Copiá `generar-cv.ps1` y `construir.ps1` a `<portafolio>/.automations/commands/`.
3. Pasá las claves de tu `config.json` al `.automations.json` de cada proyecto.
4. Los comandos que usan los helpers `Write-Titulo`, `Write-Error2`, `Write-Info`, `Get-Git`, `Invoke-Git`, `Get-AutoConfig` o `Assert-Repo` siguen funcionando; si usan otro helper, hay que adaptarlo a [`lib/helpers.ps1`](lib/helpers.ps1).

## Repositorios y versiones

Hay un repo **privado** (completo, con `personal/`) y uno **público** (copia limpia). Ver [docs/REPOS.md](docs/REPOS.md). Las versiones siguen [SemVer](https://semver.org/lang/es/) y los cambios están en [CHANGELOG.md](CHANGELOG.md).

## Diseño de terminal

Prompt de oh-my-posh con hora, y banner "Angel Tarcaya" sólido en rojo. Ver [docs/DISENO.md](docs/DISENO.md).

## Pruebas

```powershell
./tests/smoke.ps1   # recorre el flujo completo en un repo temporal
```

## Licencia

MIT, ver [LICENSE](LICENSE).
