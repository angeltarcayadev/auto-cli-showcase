# GRUPO: 1 Configuración inicial
# DESCRIPCION: Conecta el repositorio local con uno de GitHub y sube main y dev
# USO: auto --conectar-remoto [url]

Assert-Repo
$a = ConvertFrom-Argumentos $args
$url = $a.Pos[0]
if (-not $url) { $url = Read-Dato 'URL del repositorio de GitHub' }
if (-not $url) { Stop-Auto 'Falta la URL.' 'Ej: https://github.com/usuario/proyecto.git' }
if (Test-TieneRemoto) { Invoke-Git remote set-url $Config.remoto $url | Out-Null } else { Invoke-Git remote add $Config.remoto $url | Out-Null }
Write-Ok "Remoto '$($Config.remoto)' → $url"
foreach ($r in @($Config.ramaProduccion, $Config.ramaDesarrollo)) {
    if (Test-RamaExiste $r) { Write-Paso "Subiendo $r..."; Invoke-Git push -u $Config.remoto $r | Out-Null }
}
Write-Ok 'Listo.'
