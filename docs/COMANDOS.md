
## Configuración inicial

| Comando | Qué hace | Uso |
|---|---|---|
| `--conectar-remoto` | Conecta el repositorio local con uno de GitHub y sube main y dev | `auto --conectar-remoto [url]` |
| `--iniciar-repo` | Prepara la carpeta como repositorio con ramas main y dev | `auto --iniciar-repo` |
| `--nuevo-comando` | Crea un comando propio de este proyecto (por ejemplo generar-cv) | `auto --nuevo-comando <nombre> [-m "descripción"]` |

## Día a día

| Comando | Qué hace | Uso |
|---|---|---|
| `--actualizar` | Trae los últimos cambios de GitHub a tu rama actual | `auto --actualizar` |
| `--diferencias` | Resumen de lo que cambió y todavía no guardaste | `auto --diferencias` |
| `--estado` | Muestra en qué rama estás y qué archivos cambiaste | `auto --estado` |
| `--guardar` | Guarda tus cambios en el historial (commit con formato tipo: mensaje) | `auto --guardar [-t tipo] [-a alcance] [-m "mensaje"]` |
| `--guardar-y-subir` | Hace --guardar y --subir en un solo paso | `auto --guardar-y-subir [-t tipo] [-m "mensaje"]` |
| `--historial` | Muestra los últimos commits de forma compacta y visual | `auto --historial [cantidad]` |
| `--subir` | Envía tus commits a GitHub | `auto --subir` |

## Ramas

| Comando | Qué hace | Uso |
|---|---|---|
| `--borrar-rama` | Borra una rama que ya no necesitás (local y en GitHub) | `auto --borrar-rama [rama]` |
| `--cambiar-rama` | Te deja elegir a qué rama ir | `auto --cambiar-rama [rama]` |
| `--crear-rama` | Crea una rama nueva para una tarea, partiendo de dev actualizado | `auto --crear-rama [tipo] [nombre]    (ej: auto --crear-rama feature "sección hero")` |
| `--listar-ramas` | Lista las ramas locales y remotas, marcando en cuál estás | `auto --listar-ramas` |
| `--sincronizar-rama` | Actualiza tu rama con lo último que haya en dev | `auto --sincronizar-rama` |
| `--terminar-rama` | Cierra la tarea: integra tu rama en dev y la borra | `auto --terminar-rama` |

## Pull Requests

| Comando | Qué hace | Uso |
|---|---|---|
| `--actualizar-pr` | Sube correcciones a un Pull Request ya abierto | `auto --actualizar-pr [-t tipo] [-m "mensaje"]` |
| `--aprobar-pr` | Integra (merge) un Pull Request y borra su rama | `auto --aprobar-pr [número]` |
| `--crear-pr` | Sube tu rama y abre un Pull Request hacia dev | `auto --crear-pr [-m "título"]` |
| `--ver-prs` | Lista los Pull Requests abiertos del repositorio | `auto --ver-prs` |

## Despliegue

| Comando | Qué hace | Uso |
|---|---|---|
| `--construir` | Construye el proyecto como se publica (comando definido en .automations.json) | `auto --construir [ver]` |
| `--despliegue-dev` | Publica lo que está en dev en el entorno de pruebas | `auto --despliegue-dev` |
| `--despliegue-prod` | Publica a producción: pasa dev a main y marca una versión | `auto --despliegue-prod [parche|menor|mayor]` |
| `--release` | Crea el release en GitHub para la última versión, con notas del CHANGELOG | `auto --release [--prerelease] [--borrador]` |
| `--revertir-prod` | Vuelve producción a una versión anterior si algo salió mal | `auto --revertir-prod [versión]` |
| `--version` | Crea una etiqueta de versión (tag) vMAYOR.MENOR.PARCHE | `auto --version [parche|menor|mayor]` |

## Rescate y errores

| Comando | Qué hace | Uso |
|---|---|---|
| `--apartar` | Guarda tus cambios temporalmente, sin commit, para cambiar de rama | `auto --apartar [-m "nota"]` |
| `--conflictos` | Te guía cuando Git encuentra un conflicto al integrar ramas | `auto --conflictos [--abortar]` |
| `--deshacer-cambios` | Descarta los cambios no guardados de un archivo o de todos (no se puede recuperar) | `auto --deshacer-cambios [archivo]` |
| `--deshacer-commit` | Deshace el último commit si no lo subiste, manteniendo los cambios | `auto --deshacer-commit` |
| `--recuperar` | Recupera los cambios apartados (o los lista con --lista) | `auto --recuperar [--lista]` |
| `--revertir` | Deshace un commit ya subido creando otro commit que lo anula | `auto --revertir [commit]` |

## GitHub y repos

| Comando | Qué hace | Uso |
|---|---|---|
| `--exportar-publico` | Exporta una copia limpia (sin lo marcado export-ignore) para el repo público | `auto --exportar-publico <carpeta>` |
| `--publicar-repo` | Crea el repositorio en GitHub (privado por defecto) y sube todo | `auto --publicar-repo [-n nombre] [--privado | --publico]` |
| `--visibilidad` | Cambia el repositorio entre privado y público | `auto --visibilidad privado|publico` |

## Herramienta

| Comando | Qué hace | Uso |
|---|---|---|
| `--acerca` | Muestra la versión de auto y dónde está instalado | `auto --acerca` |
| `--doctor` | Revisa que tengas todo instalado | `auto --doctor` |
