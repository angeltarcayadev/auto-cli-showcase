# GRUPO: 5 Despliegue
# DESCRIPCION: Publica lo que está en dev en el entorno de pruebas
# USO: auto --despliegue-dev

Assert-Repo
Assert-Limpio
if (-not (Test-TieneRemoto)) { Stop-Auto 'No hay remoto conectado.' 'Usá: auto --conectar-remoto' }
$dev = $Config.ramaDesarrollo
$vuelta = Get-RamaActual
Invoke-Git switch $dev | Out-Null
try {
    if (Test-RamaRemota $dev) { Invoke-Git pull --ff-only $Config.remoto $dev | Out-Null }
    Invoke-Git push $Config.remoto $dev | Out-Null
    Write-Ok "'$dev' publicada."
    if ($Config.urlDev) { Write-Info "Entorno de pruebas: $($Config.urlDev)" }
} finally { if ($vuelta -and $vuelta -ne $dev) { & git switch $vuelta *> $null } }
