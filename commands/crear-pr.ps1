# GRUPO: 4 Pull Requests
# DESCRIPCION: Sube tu rama y abre un Pull Request hacia dev
# USO: auto --crear-pr [-m "título"]

Assert-Repo
Assert-Gh
Assert-RamaDeTrabajo
Assert-Limpio
$a = ConvertFrom-Argumentos $args
$rama = Get-RamaActual
$titulo = if ($a.Opts.mensaje -and $a.Opts.mensaje -ne $true) { $a.Opts.mensaje } else { Read-Dato 'Título del PR' ([string](Get-Git log -1 --pretty=%s)) }
$desc = Read-Dato 'Descripción (opcional)'
Invoke-Git push -u $Config.remoto $rama | Out-Null
& gh pr create --base $Config.ramaDesarrollo --head $rama --title $titulo --body $desc
if ($LASTEXITCODE -ne 0) { Stop-Auto 'gh no pudo crear el Pull Request.' 'Revisá si ya existe uno para esta rama: auto --ver-prs' }
Write-Ok 'Pull Request creado.'
