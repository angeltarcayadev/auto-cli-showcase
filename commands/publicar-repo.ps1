# GRUPO: 7 GitHub y repos
# DESCRIPCION: Crea el repositorio en GitHub (privado por defecto) y sube todo
# USO: auto --publicar-repo [-n nombre] [--privado | --publico]

Assert-Repo
Assert-Gh
if (-not (Get-Git rev-parse --verify HEAD)) { Stop-Auto 'No hay commits.' 'Corré: auto --iniciar-repo' }
if (Test-TieneRemoto) { Stop-Auto "Ya hay un remoto '$($Config.remoto)'." 'Usá: auto --subir' }
$a = ConvertFrom-Argumentos $args
$nombre = if ($a.Opts.nombre -and $a.Opts.nombre -ne $true) { $a.Opts.nombre } else { Split-Path (Get-Location).Path -Leaf }
$vis = if ($a.Opts.publico) { '--public' } else { '--private' }
if (-not (Confirmar "Crear '$nombre' en GitHub como $($vis.TrimStart('-')) y subir todo?")) { Write-Aviso 'Cancelado.'; return }
& gh repo create $nombre $vis --source . --remote $Config.remoto
if ($LASTEXITCODE -ne 0) { Stop-Auto 'gh no pudo crear el repositorio.' 'Revisá el nombre (¿ya existe?) y tu sesión: gh auth status' }
foreach ($r in @($Config.ramaProduccion, $Config.ramaDesarrollo)) { if (Test-RamaExiste $r) { Invoke-Git push -u $Config.remoto $r | Out-Null } }
Write-Ok "Repositorio '$nombre' creado y subido."
