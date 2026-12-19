# GRUPO: 6 Rescate y errores
# DESCRIPCION: Deshace el último commit si no lo subiste, manteniendo los cambios
# USO: auto --deshacer-commit

Assert-Repo
$up = Get-Git rev-parse --abbrev-ref '@{u}'
if ($up -and -not (Get-Git rev-list "$up..HEAD")) { Stop-Auto 'El último commit ya está en GitHub.' 'Usá: auto --revertir' }
$ult = Get-Git log -1 --pretty='%h %s'
if (-not $ult) { Stop-Auto 'No hay commits.' }
if (-not (Confirmar "Deshacer '$ult' (los cambios quedan en tus archivos)?")) { Write-Aviso 'Cancelado.'; return }
Invoke-Git reset --soft 'HEAD~1' | Out-Null
Write-Ok 'Commit deshecho; tus cambios siguen preparados.'
