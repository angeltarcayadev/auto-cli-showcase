# GRUPO: 1 Configuración inicial
# DESCRIPCION: Crea un comando propio de este proyecto (por ejemplo generar-cv)
# USO: auto --nuevo-comando <nombre> [-m "descripción"]

Assert-Repo
$a = ConvertFrom-Argumentos $args
$nombre = $a.Pos[0]
if (-not $nombre) { $nombre = Read-Dato 'Nombre del comando (ej: generar-cv)' }
$nombre = Format-NombreRama $nombre
if (-not $nombre) { Stop-Auto 'Falta el nombre.' }
if (Get-InfoComandos | Where-Object { $_.Nombre -eq $nombre -and -not $_.Proyecto }) { Stop-Auto "'$nombre' ya es un comando de auto." 'Elegí otro nombre.' }
$desc = if ($a.Opts.mensaje -and $a.Opts.mensaje -ne $true) { $a.Opts.mensaje } else { Read-Dato 'Qué hace' "Comando $nombre" }
$dir = Join-Path (Join-Path (Get-Location).Path '.automations') 'commands'
New-Item -ItemType Directory -Force $dir | Out-Null
$ruta = Join-Path $dir "$nombre.ps1"
if (Test-Path $ruta) { Stop-Auto "Ya existe $ruta" }
$plantilla = @"
# GRUPO: 9 Proyecto
# DESCRIPCION: $desc
# USO: auto --$nombre

Assert-Repo
Write-Titulo '$nombre'

# Tu lógica acá. Disponibles: `$Config (configuración), Invoke-Git, Get-Git,
# Confirmar, Read-Dato, Select-Opcion, Write-Ok / Write-Aviso / Write-Error2.
# Para cortar con un error claro:  Stop-Auto 'mensaje' 'ayuda'

Write-Ok 'Hecho.'
"@
[IO.File]::WriteAllText($ruta, $plantilla.Replace("`r`n", "`n"))
Write-Ok "Creado .automations/commands/$nombre.ps1"
Write-Info "Ejecutalo con: auto --$nombre"
Write-Info 'También podés usarlo como hook en .automations.json, por ejemplo: "antesDeDesplegar": ["auto --' + $nombre + '"]'
