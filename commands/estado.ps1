# GRUPO: 2 Día a día
# DESCRIPCION: Muestra en qué rama estás y qué archivos cambiaste
# USO: auto --estado

Assert-Repo
$r = Get-RamaActual
Write-Titulo "Rama: $r"
$up = Get-Git rev-parse --abbrev-ref '@{u}'
if ($up) {
    $ab = ((Get-Git rev-list --left-right --count 'HEAD...@{u}') -split '\s+')
    Write-Info "Remoto: $up  (por subir: $($ab[0]), por bajar: $($ab[1]))"
} else { Write-Info 'Esta rama todavía no está en GitHub (auto --subir).' }
$ult = Get-UltimaVersion
if ($ult) { Write-Info "Última versión: $ult" }
Write-Host ''
$s = Get-Git status --short
if ($s) { $s | ForEach-Object { Write-Host "  $_" } } else { Write-Ok 'Todo limpio.' }
