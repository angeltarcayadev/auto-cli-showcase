# GRUPO: 6 Rescate y errores
# DESCRIPCION: Te guía cuando Git encuentra un conflicto al integrar ramas
# USO: auto --conflictos [--abortar]

Assert-Repo
$a = ConvertFrom-Argumentos $args
if ($a.Opts.abortar) {
    foreach ($op in 'merge', 'revert', 'rebase', 'cherry-pick') { & git $op --abort *> $null }
    Write-Ok 'Operación cancelada: todo volvió a como estaba.'; return
}
$u = @(Get-Git diff --name-only --diff-filter=U)
if ($u.Count -eq 0) { Write-Ok 'No hay conflictos.'; return }
Write-Titulo "Archivos en conflicto ($($u.Count))"
$u | ForEach-Object { Write-Host "  ✖ $_" }
Write-Host ''
Write-Paso 'Buscá <<<<<<<, ======= y >>>>>>> en cada archivo, dejá el código final y borrá esas marcas.'
if (Get-Command code -ErrorAction SilentlyContinue) {
    if (Confirmar 'Abrirlos en VS Code?' -PorDefectoSi) { $u | ForEach-Object { & code $_ } }
}
Read-Host '  ? Cuando termines de resolverlos, apretá Enter'
$pend = @($u | Where-Object { (Test-Path $_) -and (Select-String -Path $_ -Pattern '^(<<<<<<<|>>>>>>>)' -Quiet) })
if ($pend.Count -gt 0) { Stop-Auto 'Todavía quedan marcas de conflicto en:' ($pend -join ', ') }
$u | ForEach-Object { Invoke-Git add -- $_ | Out-Null }
if (Test-Git rev-parse -q --verify MERGE_HEAD) { Invoke-Git commit --no-edit | Out-Null; Write-Ok 'Integración completada.' }
else { Write-Ok 'Conflictos resueltos y preparados. Terminá con el comando que estabas usando o con: git continue.' }
