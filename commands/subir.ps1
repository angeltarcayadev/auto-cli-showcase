# GRUPO: 2 Día a día
# DESCRIPCION: Envía tus commits a GitHub
# USO: auto --subir

Assert-Repo
if (-not (Test-TieneRemoto)) { Stop-Auto 'No hay remoto conectado.' 'Usá: auto --conectar-remoto' }
$r = Get-RamaActual
Invoke-Git push -u $Config.remoto $r | Out-Null
Write-Ok "Subida '$r' a $($Config.remoto)."
