# GRUPO: 6 Rescate y errores
# DESCRIPCION: Guarda tus cambios temporalmente, sin commit, para cambiar de rama
# USO: auto --apartar [-m "nota"]

Assert-Repo
if (-not (Test-Cambios)) { Write-Aviso 'No hay nada que apartar.'; return }
$a = ConvertFrom-Argumentos $args
$nota = if ($a.Opts.mensaje -and $a.Opts.mensaje -ne $true) { $a.Opts.mensaje } else { Read-Dato 'Descripción para reconocerlo después' "auto $(Get-Date -Format 'yyyy-MM-dd HH:mm')" }
Invoke-Git stash push -u -m $nota | Out-Null
Write-Ok "Apartado: $nota"
