# GRUPO: 3 Ramas
# DESCRIPCION: Borra una rama que ya no necesitás (local y en GitHub)
# USO: auto --borrar-rama [rama]

Assert-Repo
$a = ConvertFrom-Argumentos $args
$actual = Get-RamaActual
$rama = $a.Pos[0]
if (-not $rama) {
    $ramas = @(Get-Git branch --format='%(refname:short)' | Where-Object { $_ -ne $actual -and -not (Test-RamaProtegida $_) })
    if (-not $ramas) { Write-Aviso 'No hay ramas para borrar.'; return }
    $rama = Select-Opcion 'Cuál borrar?' $ramas
}
if (Test-RamaProtegida $rama) { Stop-Auto "Nunca se borra '$rama'." }
if ($rama -eq $actual) { Stop-Auto 'No podés borrar la rama en la que estás.' 'Cambiá con: auto --cambiar-rama' }
if (-not (Test-RamaExiste $rama)) { Stop-Auto "No existe la rama '$rama'." }
if (-not (Confirmar "Borrar '$rama' (local y GitHub)?")) { Write-Aviso 'Cancelado.'; return }
& git branch -d $rama *> $null
if ($LASTEXITCODE -ne 0) {
    if (Confirmar "'$rama' tiene commits sin integrar. Borrarla igual?") { Invoke-Git branch -D $rama | Out-Null } else { Write-Aviso 'Cancelado.'; return }
}
if ((Test-TieneRemoto) -and (Test-RamaRemota $rama)) { & git push $Config.remoto --delete $rama *> $null }
Write-Ok "Rama '$rama' borrada."
