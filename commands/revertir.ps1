# GRUPO: 6 Rescate y errores
# DESCRIPCION: Deshace un commit ya subido creando otro commit que lo anula
# USO: auto --revertir [commit]

Assert-Repo
Assert-Limpio
$a = ConvertFrom-Argumentos $args
$c = $a.Pos[0]
if (-not $c) {
    $lista = @(Get-Git log --oneline -n 15)
    $c = ((Select-Opcion 'Cuál commit anular?' $lista) -split ' ')[0]
}
if (-not (Confirmar "Anular el commit $c?")) { Write-Aviso 'Cancelado.'; return }
& git revert --no-edit $c *> $null
if ($LASTEXITCODE -ne 0) { Stop-Auto 'Hay conflictos al revertir.' 'Resolvelos con: auto --conflictos' }
Write-Ok "Commit $c anulado."
