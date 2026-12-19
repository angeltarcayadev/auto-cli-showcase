# GRUPO: 3 Ramas
# DESCRIPCION: Cierra la tarea: integra tu rama en dev y la borra
# USO: auto --terminar-rama

Assert-Repo
$rama = Get-RamaActual
$base = $Config.ramaDesarrollo
if (Test-RamaProtegida $rama) { Stop-Auto "Estás en '$rama'." 'Cambiá a tu rama de trabajo para terminarla.' }
Assert-Limpio
if (-not (Confirmar "Integrar '$rama' en '$base' y borrar '$rama'?" -PorDefectoSi)) { Write-Aviso 'Cancelado.'; return }
$remoto = Test-TieneRemoto
if ($remoto) { Invoke-Git fetch $Config.remoto | Out-Null }
Invoke-Git switch $base | Out-Null
if ($remoto -and (Test-RamaRemota $base)) { Invoke-Git pull --ff-only $Config.remoto $base | Out-Null }
& git merge --no-ff $rama -m "merge: $rama en $base" *> $null
if ($LASTEXITCODE -ne 0) { Stop-Auto 'Hay conflictos al integrar.' 'Resolvelos con: auto --conflictos' }
if ($remoto) { Invoke-Git push $Config.remoto $base | Out-Null }
Invoke-Git branch -d $rama | Out-Null
if ($remoto -and (Test-RamaRemota $rama)) { & git push $Config.remoto --delete $rama *> $null }
Write-Ok "'$rama' integrada en '$base' y borrada."
