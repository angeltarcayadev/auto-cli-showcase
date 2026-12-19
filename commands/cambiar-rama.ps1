# GRUPO: 3 Ramas
# DESCRIPCION: Te deja elegir a qué rama ir
# USO: auto --cambiar-rama [rama]

Assert-Repo
$a = ConvertFrom-Argumentos $args
$actual = Get-RamaActual
$destino = $a.Pos[0]
if (-not $destino) {
    $ramas = @(Get-Git branch --format='%(refname:short)' | Where-Object { $_ -ne $actual })
    if (-not $ramas) { Write-Aviso 'No hay otras ramas.'; return }
    $destino = Select-Opcion "Estás en '$actual'. Ir a:" $ramas
}
if (-not (Test-RamaExiste $destino)) { Stop-Auto "No existe la rama '$destino'." 'Mirá la lista con: auto --listar-ramas' }
Resolve-CambiosPendientes
Invoke-Git switch $destino | Out-Null
Write-Ok "Ahora estás en '$destino'."
