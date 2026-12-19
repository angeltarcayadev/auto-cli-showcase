# GRUPO: 5 Despliegue
# DESCRIPCION: Vuelve producción a una versión anterior si algo salió mal
# USO: auto --revertir-prod [versión]

Assert-Repo
Assert-Limpio
$prod = $Config.ramaProduccion; $dev = $Config.ramaDesarrollo
$a = ConvertFrom-Argumentos $args
$tag = $a.Pos[0]
if (-not $tag) {
    $tags = @(Get-Git tag --sort=-v:refname | Where-Object { $_ -like "$($Config.prefijoTag)[0-9]*" } | Select-Object -First 10)
    if (-not $tags) { Stop-Auto 'No hay versiones (tags).' 'Se crean con: auto --despliegue-prod' }
    $tag = Select-Opcion 'A cuál versión volver?' $tags
}
if (-not (Test-Git rev-parse -q --verify "refs/tags/$tag")) { Stop-Auto "No existe la versión '$tag'." }
if (-not (Confirmar "Dejar '$prod' exactamente como estaba en $tag?")) { Write-Aviso 'Cancelado.'; return }
$vuelta = Get-RamaActual
try {
    Invoke-Git switch $prod | Out-Null
    if ((Test-TieneRemoto) -and (Test-RamaRemota $prod)) { Invoke-Git pull --ff-only $Config.remoto $prod | Out-Null }
    Invoke-Git read-tree -u --reset $tag | Out-Null
    Invoke-Git commit --allow-empty -m "revert: vuelve producción a $tag" | Out-Null
    $nueva = Get-SiguienteVersion 'parche'
    $nuevoTag = "$($Config.prefijoTag)$nueva"
    Invoke-Git tag -a $nuevoTag -m "Vuelve a $tag" | Out-Null
    if (Test-TieneRemoto) { Invoke-Git push $Config.remoto $prod | Out-Null; Invoke-Git push $Config.remoto $nuevoTag | Out-Null }
    Write-Ok "Producción vuelta a $tag (nueva versión $nuevoTag). El historial se conserva."
    if ((Test-RamaExiste $dev) -and (Confirmar "Aplicar la misma reversión en '$dev' para que el error no vuelva?")) {
        Invoke-Git switch $dev | Out-Null
        Invoke-Git read-tree -u --reset $tag | Out-Null
        Invoke-Git commit --allow-empty -m "revert: vuelve $dev a $tag" | Out-Null
        if (Test-TieneRemoto) { Invoke-Git push $Config.remoto $dev | Out-Null }
        Write-Ok "'$dev' también vuelta a $tag."
    }
} finally { if ($vuelta -and (Test-RamaExiste $vuelta) -and (Get-RamaActual) -ne $vuelta) { & git switch $vuelta *> $null } }
