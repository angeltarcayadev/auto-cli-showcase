# GRUPO: 2 Día a día
# DESCRIPCION: Guarda tus cambios en el historial (commit con formato tipo: mensaje)
# USO: auto --guardar [-t tipo] [-a alcance] [-m "mensaje"]

Assert-Repo
Assert-RamaDeTrabajo
if (-not (Test-Cambios)) { Write-Aviso 'No hay cambios para guardar.'; return }
$a = ConvertFrom-Argumentos $args
Write-Titulo 'Archivos modificados'
Get-Git status --short | ForEach-Object { Write-Host "  $_" }
Write-Host ''
$tipos = @($Config.tiposCommit)
$tipo = $a.Opts.tipo
if (-not $tipo -and $a.Pos.Count -gt 0 -and $a.Pos[0] -in $tipos) { $tipo = $a.Pos[0]; $a.Pos = @($a.Pos | Select-Object -Skip 1) }
if (-not $tipo) { $tipo = Select-Opcion 'Tipo de cambio' $tipos }
if ($tipo -notin $tipos) { Stop-Auto "Tipo '$tipo' no válido." "Usá uno de: $($tipos -join ', ')" }
$msg = $a.Opts.mensaje
if (-not $msg -or $msg -eq $true) { $msg = ($a.Pos -join ' ') }
if (-not $msg) { $msg = Read-Dato 'Mensaje (en presente, corto)' }
if ([string]::IsNullOrWhiteSpace($msg)) { Stop-Auto 'El mensaje no puede estar vacío.' }
$alc = if ($a.Opts.alcance -and $a.Opts.alcance -ne $true) { "($($a.Opts.alcance))" } else { '' }
Invoke-Git add -A | Out-Null
Invoke-Git commit -m "${tipo}${alc}: $msg" | Out-Null
Write-Ok "Guardado: ${tipo}${alc}: $msg"
