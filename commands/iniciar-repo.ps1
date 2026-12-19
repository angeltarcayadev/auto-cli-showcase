# GRUPO: 1 Configuración inicial
# DESCRIPCION: Prepara la carpeta como repositorio con ramas main y dev
# USO: auto --iniciar-repo

if (-not (Get-Git rev-parse --show-toplevel)) {
    Invoke-Git init -b main | Out-Null
    Write-Ok 'Repositorio Git creado (rama main).'
}
Set-Location (Get-Git rev-parse --show-toplevel)

if (-not (Test-Path '.gitignore')) {
    $ignore = "node_modules/`n.env`n.env.*`ndist/`n*.log`n.DS_Store`nThumbs.db`n"
    [IO.File]::WriteAllText((Join-Path (Get-Location).Path '.gitignore'), $ignore)
    Write-Ok 'Creado .gitignore básico.'
}
if (-not (Test-Path '.automations.json')) {
    $cfg = "{`n  `"ramaProduccion`": `"main`",`n  `"ramaDesarrollo`": `"dev`"`n}`n"
    [IO.File]::WriteAllText((Join-Path (Get-Location).Path '.automations.json'), $cfg)
    Write-Ok 'Creado .automations.json (configuración de este proyecto).'
}
if (-not (Get-Git rev-parse --verify HEAD)) {
    Invoke-Git add -A | Out-Null
    Invoke-Git commit -m 'chore: inicializa proyecto' | Out-Null
    Write-Ok 'Primer commit: chore: inicializa proyecto'
}
if (-not (Test-RamaExiste $Config.ramaDesarrollo)) {
    Invoke-Git branch $Config.ramaDesarrollo | Out-Null
    Write-Ok "Rama '$($Config.ramaDesarrollo)' creada."
}
Write-Info "Siguiente paso: auto --conectar-remoto   (o auto --publicar-repo para crear el repo en GitHub)"
