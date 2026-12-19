<#
.SYNOPSIS  Instala auto en ~/.auto-cli y agrega el comando `auto` a tu perfil de PowerShell.
.PARAMETER Terminal   También instala el diseño de terminal (prompt de oh-my-posh y banner).
.PARAMETER SinPerfil  Copia los archivos sin tocar tu perfil.
#>
param([switch]$Terminal, [switch]$SinPerfil)
$ErrorActionPreference = 'Stop'
$origen = $PSScriptRoot
$destino = Join-Path $HOME '.auto-cli'

Write-Host "▌ Instalando auto en $destino"
New-Item -ItemType Directory -Force $destino | Out-Null
if ((Resolve-Path $origen).Path -ne (Resolve-Path $destino).Path) {
    foreach ($d in 'lib', 'commands', 'terminal') {
        $t = Join-Path $destino $d
        if (Test-Path $t) { Remove-Item $t -Recurse -Force }   # ruta fija dentro de ~/.auto-cli
        Copy-Item (Join-Path $origen $d) $destino -Recurse -Force
    }
    foreach ($f in 'auto.ps1', 'VERSION') { Copy-Item (Join-Path $origen $f) $destino -Force }
    # config.json es tuyo: solo se copia si todavía no existe
    if (-not (Test-Path (Join-Path $destino 'config.json'))) { Copy-Item (Join-Path $origen 'config.json') $destino }
}

if (-not $SinPerfil) {
    $bloque = Get-Content (Join-Path $origen 'terminal/profile.ps1') -Raw
    $extra = if ($Terminal) { Get-Content (Join-Path $origen 'terminal/terminal-block.ps1') -Raw } else { '' }
    $bloque = $bloque.Replace('#TERMINAL#', $extra.TrimEnd())
    $perfil = $PROFILE.CurrentUserCurrentHost
    New-Item -ItemType Directory -Force (Split-Path $perfil) | Out-Null
    $actual = if (Test-Path $perfil) { Get-Content $perfil -Raw } else { '' }
    if ($actual) {
        $copia = "$perfil.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
        Copy-Item $perfil $copia
        Write-Host "  › Respaldo: $copia"
    }
    # Si venías del bloque viejo "automations", se reemplaza por este
    $viejo = '(?s)\r?\n*# >>> automations >>>.*?# <<< automations <<<\r?\n?'
    if ($actual -match $viejo) { $actual = [regex]::Replace($actual, $viejo, "`n"); Write-Host "  › Bloque viejo 'automations' reemplazado." }
    $patron = '(?s)# >>> auto-cli >>>.*?# <<< auto-cli <<<\r?\n?'
    $nuevo = if ($actual -match $patron) { [regex]::Replace($actual, $patron, { param($m) $bloque }) } else { $actual.TrimEnd() + "`n`n" + $bloque }
    [IO.File]::WriteAllText($perfil, $nuevo.TrimStart())
    Write-Host "  ✔ Perfil actualizado: $perfil"
}
Write-Host '  ✔ Listo. Abrí una terminal nueva y probá:  auto'
if ($Terminal) { Write-Host '  ! Para el prompt necesitás oh-my-posh y una Nerd Font:  auto --doctor' }
