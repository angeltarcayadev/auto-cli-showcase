# GRUPO: 6 Rescate y errores
# DESCRIPCION: Recupera los cambios apartados (o los lista con --lista)
# USO: auto --recuperar [--lista]

Assert-Repo
$a = ConvertFrom-Argumentos $args
$lista = @(Get-Git stash list)
if ($a.Opts.lista) { if ($lista) { $lista | ForEach-Object { Write-Host "  $_" } } else { Write-Aviso 'No hay nada apartado.' }; return }
if (-not $lista) { Write-Aviso 'No hay nada apartado.'; return }
$elegido = if ($lista.Count -eq 1) { $lista[0] } else { Select-Opcion 'Cuál recuperar?' $lista }
$ref = ($elegido -split ':')[0]
& git stash pop $ref *> $null
if ($LASTEXITCODE -ne 0) { Stop-Auto 'Conflicto al recuperar.' 'Resolvelo con: auto --conflictos' }
Write-Ok 'Cambios recuperados.'
