# GRUPO: 3 Ramas
# DESCRIPCION: Actualiza tu rama con lo último que haya en dev
# USO: auto --sincronizar-rama

Assert-Repo
Assert-RamaDeTrabajo
Assert-Limpio
$base = $Config.ramaDesarrollo
if (Test-TieneRemoto) { Invoke-Git fetch $Config.remoto | Out-Null }
$origen = if (Test-RamaRemota $base) { "$($Config.remoto)/$base" } else { $base }
& git merge $origen -m "merge: sincroniza con $base" *> $null
if ($LASTEXITCODE -ne 0) { Stop-Auto 'Hay conflictos al sincronizar.' 'Resolvelos con: auto --conflictos' }
Write-Ok "Tu rama está al día con '$base'."
