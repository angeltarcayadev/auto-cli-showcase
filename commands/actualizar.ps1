# GRUPO: 2 Día a día
# DESCRIPCION: Trae los últimos cambios de GitHub a tu rama actual
# USO: auto --actualizar

Assert-Repo
if (-not (Test-TieneRemoto)) { Stop-Auto 'No hay remoto conectado.' 'Usá: auto --conectar-remoto' }
Assert-Limpio
$r = Get-RamaActual
if (-not (Test-RamaRemota $r)) { Invoke-Git fetch $Config.remoto | Out-Null }
if (-not (Test-RamaRemota $r)) { Write-Aviso "'$r' todavía no existe en GitHub (auto --subir)."; return }
Invoke-Git pull --ff-only $Config.remoto $r | Out-Null
Write-Ok "'$r' actualizada."
