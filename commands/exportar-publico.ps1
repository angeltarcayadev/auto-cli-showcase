# GRUPO: 7 GitHub y repos
# DESCRIPCION: Exporta una copia limpia (sin lo marcado export-ignore) para el repo público
# USO: auto --exportar-publico <carpeta>

Assert-Repo
$a = ConvertFrom-Argumentos $args
$dest = $a.Pos[0]
if (-not $dest) { Stop-Auto 'Falta la carpeta de destino.' 'Ej: auto --exportar-publico ../mi-proyecto-publico' }
if ((Test-Path $dest) -and (Get-ChildItem $dest -Force -ErrorAction SilentlyContinue | Where-Object Name -ne '.git')) { Stop-Auto "La carpeta '$dest' no está vacía." }
New-Item -ItemType Directory -Force $dest | Out-Null
$zip = Join-Path ([IO.Path]::GetTempPath()) "auto-export-$([guid]::NewGuid().ToString('N')).zip"
Invoke-Git archive --format=zip -o $zip HEAD | Out-Null
Expand-Archive $zip -DestinationPath $dest -Force
Remove-Item $zip
Write-Ok "Copia limpia en $dest"
Write-Info 'Se respeta .gitattributes (export-ignore): lo personal no sale.'
