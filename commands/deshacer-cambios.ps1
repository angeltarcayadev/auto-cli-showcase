# GRUPO: 6 Rescate y errores
# DESCRIPCION: Descarta los cambios no guardados de un archivo o de todos (no se puede recuperar)
# USO: auto --deshacer-cambios [archivo]

Assert-Repo
if (-not (Test-Cambios)) { Write-Aviso 'No hay cambios para descartar.'; return }
$a = ConvertFrom-Argumentos $args
$archivo = $a.Pos[0]
if (-not $archivo) {
    $mod = @(Get-Git diff --name-only HEAD)
    if (-not $mod) { Write-Aviso 'Solo hay archivos nuevos sin seguimiento; borralos a mano si no los querés.'; return }
    $archivo = Select-Opcion 'Qué descartar?' (@('(todos)') + $mod)
}
$que = if ($archivo -eq '(todos)') { 'TODOS los cambios' } else { $archivo }
Write-Aviso 'Esto no se puede deshacer.'
if (-not (Confirmar "Descartar $que?")) { Write-Aviso 'Cancelado.'; return }
if ($archivo -eq '(todos)') { Invoke-Git restore --staged --worktree . | Out-Null } else { Invoke-Git restore --staged --worktree -- $archivo | Out-Null }
Write-Ok 'Cambios descartados.'
