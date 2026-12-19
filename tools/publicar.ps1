<#
.SYNOPSIS  Publica auto-cli de punta a punta: repo privado, versión, release y repo público (showcase).
           Se puede volver a correr: salta lo que ya está hecho.
#>
$ErrorActionPreference = 'Stop'
$raiz = Split-Path $PSScriptRoot -Parent
$usuario = 'angeltarcayadev'
$privado = 'auto-cli'
$publico = 'auto-cli-showcase'
$auto = Join-Path $raiz 'auto.ps1'
Set-Location $raiz

function Paso($t) { Write-Host "`n▌ $t" -ForegroundColor Red }
function Ok($t) { Write-Host "  ✔ $t" -ForegroundColor Green }
function Run { & $args[0] @($args | Select-Object -Skip 1); if ($LASTEXITCODE -ne 0) { throw "Falló: $($args -join ' ')" } }

Paso 'Revisando herramientas'
foreach ($c in 'git', 'gh') { if (-not (Get-Command $c -ErrorAction SilentlyContinue)) { throw "Falta '$c'. Instalalo y volvé a correr." } }
& gh auth status *> $null
if ($LASTEXITCODE -ne 0) { Write-Host '  Iniciá sesión en GitHub (te abre el navegador):'; & gh auth login; if ($LASTEXITCODE -ne 0) { throw 'No se inició sesión en GitHub.' } }
Ok 'git y gh listos, sesión iniciada'

if (-not (& git config user.name)) { & git config --global user.name 'Angel Tarcaya' }
if (-not (& git config user.email)) { & git config --global user.email "$usuario@users.noreply.github.com" }

Paso "Repo privado $usuario/$privado"
if (-not (Test-Path (Join-Path $raiz '.git'))) {
    Run git init -b main
    Run git add -A
    Run git commit -m 'chore: versión inicial'
}
if (-not (& git branch --list dev)) { Run git branch dev }
& git switch dev *> $null
$tieneRemoto = [bool](& git remote)
if (-not $tieneRemoto) {
    Run gh repo create "$usuario/$privado" --private --source . --remote origin --description 'auto: asistente de Git y GitHub en castellano para cualquier proyecto (privado)'
    Run git push -u origin main
    Run git push -u origin dev
}
Ok "https://github.com/$usuario/$privado"

Paso 'Versión y release en el privado'
$version = (Get-Content (Join-Path $raiz 'VERSION') -Raw).Trim()
if (-not (& git tag --list "v$version")) {
    & $auto --despliegue-prod menor --si
    if ($LASTEXITCODE -ne 0) { throw 'Falló --despliegue-prod' }
    # Primera versión: dev y main son iguales, no hay nada que fusionar; se etiqueta main directamente.
    if (-not (& git tag --list "v$version")) {
        Run git tag -a "v$version" -m "Versión $version" main
        Run git push origin "v$version"
    }
}
& git switch dev *> $null
& gh release view "v$version" *> $null
if ($LASTEXITCODE -ne 0) { & $auto --release --si; if ($LASTEXITCODE -ne 0) { throw 'Falló --release' } }
Ok "Release v$version en el privado"

Paso "Repo público $usuario/$publico"
$destino = Join-Path (Split-Path $raiz -Parent) $publico
if (-not (Test-Path (Join-Path $destino '.git'))) {
    if (Test-Path $destino) { throw "La carpeta $destino ya existe y no es un repo. Movela o borrala y volvé a correr." }
    & $auto --exportar-publico $destino --si
    if ($LASTEXITCODE -ne 0) { throw 'Falló --exportar-publico' }
    Push-Location $destino
    try {
        Run git init -b main
        Run git add -A
        Run git commit -m 'chore: versión inicial'
        Run gh repo create "$usuario/$publico" --public --source . --remote origin --push --description 'auto: asistente de Git y GitHub en castellano para cualquier proyecto'
        Run git tag -a "v$version" -m "Versión $version"
        Run git push origin "v$version"
    } finally { Pop-Location }
}
Ok "https://github.com/$usuario/$publico"
Write-Host "`n  Listo. El release público lo arma GitHub Actions al recibir el tag v$version." -ForegroundColor Green
