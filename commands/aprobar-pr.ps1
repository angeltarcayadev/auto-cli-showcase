# GRUPO: 4 Pull Requests
# DESCRIPCION: Integra (merge) un Pull Request y borra su rama
# USO: auto --aprobar-pr [número]

Assert-Repo
Assert-Gh
$a = ConvertFrom-Argumentos $args
$n = $a.Pos[0]
if (-not $n) {
    $prs = @(& gh pr list --json number,title --jq '.[] | "\(.number)  \(.title)"')
    if (-not $prs) { Write-Aviso 'No hay Pull Requests abiertos.'; return }
    $n = ((Select-Opcion 'Cuál integrar?' $prs) -split '\s+')[0]
}
if (-not (Confirmar "Integrar el PR #$n y borrar su rama?")) { Write-Aviso 'Cancelado.'; return }
& gh pr merge $n --merge --delete-branch
if ($LASTEXITCODE -ne 0) { Stop-Auto "No se pudo integrar el PR #$n." 'Revisá conflictos o revisiones pendientes en GitHub.' }
Write-Ok "PR #$n integrado."
