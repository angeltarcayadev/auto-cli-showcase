# GRUPO: 4 Pull Requests
# DESCRIPCION: Sube correcciones a un Pull Request ya abierto
# USO: auto --actualizar-pr [-t tipo] [-m "mensaje"]

Invoke-Comando 'guardar' $args
Invoke-Comando 'subir'
Write-Info 'GitHub actualiza el Pull Request automáticamente.'
