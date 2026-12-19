# GRUPO: 5 Despliegue
# DESCRIPCION: Publica a producción: pasa dev a main y marca una versión
# USO: auto --despliegue-prod [parche|menor|mayor]

Assert-Repo
Assert-Limpio
if (-not (Test-TieneRemoto)) { Stop-Auto 'No hay remoto conectado.' 'Usá: auto --conectar-remoto' }
$a = ConvertFrom-Argumentos $args
$dev = $Config.ramaDesarrollo; $prod = $Config.ramaProduccion
if (-not (Test-RamaExiste $prod)) { Stop-Auto "No existe la rama '$prod'." }
Invoke-Git fetch $Config.remoto | Out-Null
$pendientes = @(Get-Git log "$prod..$dev" --oneline)
if ($pendientes.Count -eq 0) { Write-Aviso "'$dev' no tiene cambios nuevos respecto a '$prod'. No hay nada que publicar."; return }
Write-Titulo "Se van a publicar $($pendientes.Count) commit(s)"
$pendientes | ForEach-Object { Write-Host "  $_" }
Write-Host ''
$tipo = Select-TipoVersion $a.Pos[0]
$version = Get-SiguienteVersion $tipo
$tag = "$($Config.prefijoTag)$version"
if (Test-Git rev-parse -q --verify "refs/tags/$tag") { Stop-Auto "El tag $tag ya existe." }
if (-not (Confirmar "Publicar $tag en '$prod'?")) { Write-Aviso 'Cancelado.'; return }

$vuelta = Get-RamaActual
$vars = @{ version = $version; tag = $tag; fecha = (Get-Date -Format 'yyyy-MM-dd') }
try {
    # 1. Preparar la versión en dev
    Invoke-Git switch $dev | Out-Null
    if (Test-RamaRemota $dev) { Invoke-Git pull --ff-only $Config.remoto $dev | Out-Null }
    Invoke-Hooks $Config.hooks.antesDeDesplegar 'antes de desplegar' $vars
    if ($Config.archivoVersion) {
        $f = Join-Path (Get-Location).Path $Config.archivoVersion
        if ($f -like '*.json' -and (Test-Path $f)) {
            $t = Get-Content $f -Raw -Encoding UTF8
            [IO.File]::WriteAllText($f, ($t -replace '("version"\s*:\s*")[^"]+(")', "`${1}$version`${2}"))
        } else { [IO.File]::WriteAllText($f, "$version`n") }
    }
    if ($Config.changelog -and (Test-Path $Config.changelog)) {
        $c = Get-Content $Config.changelog -Raw -Encoding UTF8
        if ($c -notmatch "(?m)^## \[$([regex]::Escape($version))\]") { $c = $c -replace '(?m)^## \[Sin publicar\]\s*$', "## [Sin publicar]`n`n## [$version] - $($vars.fecha)" }
        [IO.File]::WriteAllText((Join-Path (Get-Location).Path $Config.changelog), $c)
    }
    if (Test-Cambios) {
        Invoke-Git add -A | Out-Null
        Invoke-Git commit -m "chore: prepara la versión $tag" | Out-Null
        Write-Ok "Versión preparada en '$dev'."
    }
    Invoke-Git push $Config.remoto $dev | Out-Null
    # 2. Pasar a producción
    Invoke-Git switch $prod | Out-Null
    if (Test-RamaRemota $prod) { Invoke-Git pull --ff-only $Config.remoto $prod | Out-Null }
    & git merge --no-ff $dev -m "release: $tag" *> $null
    if ($LASTEXITCODE -ne 0) { Stop-Auto 'Hay conflictos al pasar a producción.' 'Resolvelos con: auto --conflictos   (o cancelá con: auto --conflictos --abortar)' }
    Invoke-Git tag -a $tag -m "Versión $version" | Out-Null
    Invoke-Git push $Config.remoto $prod | Out-Null
    Invoke-Git push $Config.remoto $tag | Out-Null
    # 3. Alinear dev con main
    Invoke-Git switch $dev | Out-Null
    Invoke-Git merge --ff-only $prod | Out-Null
    Invoke-Git push $Config.remoto $dev | Out-Null
    Write-Ok "Producción actualizada: $tag"
    if ($Config.urlProd) { Write-Info "Sitio: $($Config.urlProd)" }
    Invoke-Hooks $Config.hooks.despuesDeDesplegar 'después de desplegar' $vars
} finally {
    if ($vuelta -and (Test-RamaExiste $vuelta) -and (Get-RamaActual) -ne $vuelta -and -not (Test-Git rev-parse -q --verify MERGE_HEAD)) { & git switch $vuelta *> $null }
}
