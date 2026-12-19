# GRUPO: 5 Despliegue
# DESCRIPCION: Crea una etiqueta de versión (tag) vMAYOR.MENOR.PARCHE
# USO: auto --version [parche|menor|mayor]

Assert-Repo
$a = ConvertFrom-Argumentos $args
$tipo = Select-TipoVersion $a.Pos[0]
$version = Get-SiguienteVersion $tipo
$tag = "$($Config.prefijoTag)$version"
if (Test-Git rev-parse -q --verify "refs/tags/$tag") { Stop-Auto "El tag $tag ya existe." }
if (-not (Confirmar "Crear la versión $tag en el commit actual?" -PorDefectoSi)) { Write-Aviso 'Cancelado.'; return }
Invoke-Git tag -a $tag -m "Versión $version" | Out-Null
Write-Ok "Versión $tag creada. Subila con: git push $($Config.remoto) $tag"
