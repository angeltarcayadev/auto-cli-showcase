# GRUPO: 7 GitHub y repos
# DESCRIPCION: Cambia el repositorio entre privado y público
# USO: auto --visibilidad privado|publico

Assert-Repo
Assert-Gh
$a = ConvertFrom-Argumentos $args
$v = $a.Pos[0]
if ($v -notin @('privado', 'publico')) { Stop-Auto 'Indicá privado o publico.' 'Ej: auto --visibilidad publico' }
$aviso = if ($v -eq 'publico') { ' Todos podrán ver el código y todo el historial.' } else { '' }
if (-not (Confirmar "Cambiar el repo a $v?$aviso")) { Write-Aviso 'Cancelado.'; return }
$gh = if ($v -eq 'publico') { 'public' } else { 'private' }
& gh repo edit --visibility $gh --accept-visibility-change-consequences
if ($LASTEXITCODE -ne 0) { Stop-Auto 'No se pudo cambiar la visibilidad.' }
Write-Ok "Repositorio ahora $v."
