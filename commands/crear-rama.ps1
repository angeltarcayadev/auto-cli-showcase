# GRUPO: 3 Ramas
# DESCRIPCION: Crea una rama nueva para una tarea, partiendo de dev actualizado
# USO: auto --crear-rama [tipo] [nombre]    (ej: auto --crear-rama feature "sección hero")

Assert-Repo
$a = ConvertFrom-Argumentos $args
$tipos = @('feature', 'fix', 'style', 'docs', 'refactor', 'chore')
$pos = @($a.Pos)
$tipo = $a.Opts.tipo
if (-not $tipo -and $pos.Count -gt 0 -and $pos[0] -in $tipos) { $tipo = $pos[0]; $pos = @($pos | Select-Object -Skip 1) }
$nombre = $pos -join ' '
if (-not $nombre) { $nombre = Read-Dato 'Nombre de la rama (ej: sección hero)' }
if ($nombre -match '/') { $completo = Format-NombreRama $nombre }
else {
    if (-not $tipo) { $tipo = Select-Opcion 'Tipo de rama' $tipos }
    $completo = "$tipo/$(Format-NombreRama $nombre)"
}
if (-not $nombre) { Stop-Auto 'Falta el nombre.' }
if (Test-RamaExiste $completo) { Stop-Auto "La rama '$completo' ya existe." "Cambiá a ella con: auto --cambiar-rama" }
$base = $Config.ramaDesarrollo
if (-not (Test-RamaExiste $base)) { Stop-Auto "No existe la rama '$base'." 'Corré: auto --iniciar-repo' }
Resolve-CambiosPendientes
Invoke-Git switch $base | Out-Null
if ((Test-TieneRemoto) -and (Test-Git fetch $Config.remoto) -and (Test-RamaRemota $base)) { Invoke-Git pull --ff-only $Config.remoto $base | Out-Null }
Invoke-Git switch -c $completo | Out-Null
Write-Ok "Rama '$completo' creada desde '$base'."
