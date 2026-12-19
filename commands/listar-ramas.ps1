# GRUPO: 3 Ramas
# DESCRIPCION: Lista las ramas locales y remotas, marcando en cuál estás
# USO: auto --listar-ramas

Assert-Repo
Write-Titulo 'Locales'
& git branch -vv
if (Test-TieneRemoto) { Write-Titulo 'Remotas'; & git branch -r }
