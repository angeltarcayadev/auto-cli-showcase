<# Quita auto: borra ~/.auto-cli y el bloque del perfil (con respaldo previo). #>
$ErrorActionPreference = 'Stop'
$perfil = $PROFILE.CurrentUserCurrentHost
if (Test-Path $perfil) {
    $actual = Get-Content $perfil -Raw
    $patron = '(?s)\r?\n*# >>> auto-cli >>>.*?# <<< auto-cli <<<\r?\n?'
    if ($actual -match $patron) {
        Copy-Item $perfil "$perfil.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
        [IO.File]::WriteAllText($perfil, ([regex]::Replace($actual, $patron, '')).TrimEnd() + "`n")
        Write-Host '  ✔ Bloque quitado del perfil.'
    }
}
$destino = Join-Path $HOME '.auto-cli'
if (Test-Path $destino) { Remove-Item (Join-Path $destino '*') -Recurse -Force; Remove-Item $destino -Force; Write-Host '  ✔ Carpeta ~/.auto-cli borrada.' }
Write-Host '  ✔ Desinstalado. Abrí una terminal nueva.'
