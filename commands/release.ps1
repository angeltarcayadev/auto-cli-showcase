# GRUPO: 5 Despliegue
# DESCRIPCION: Crea el release en GitHub para la última versión, con notas del CHANGELOG
# USO: auto --release [--prerelease] [--borrador]

Assert-Repo
Assert-Gh
$a = ConvertFrom-Argumentos $args
$tag = Get-UltimaVersion
if (-not $tag) { Stop-Auto 'No hay versiones (tags).' 'Creá una con: auto --despliegue-prod' }
$notasArchivo = $null
if ($Config.changelog -and (Test-Path $Config.changelog)) {
    $ver = $tag.Substring($Config.prefijoTag.Length)
    $m = [regex]::Match((Get-Content $Config.changelog -Raw -Encoding UTF8), "(?ms)^## \[$([regex]::Escape($ver))\][^\n]*\n(.*?)(?=^## \[|\z)")
    if ($m.Success -and $m.Groups[1].Value.Trim()) { $notasArchivo = [IO.Path]::GetTempFileName(); [IO.File]::WriteAllText($notasArchivo, $m.Groups[1].Value.Trim()) }
}
if (-not (Confirmar "Crear el release $tag en GitHub?" -PorDefectoSi)) { Write-Aviso 'Cancelado.'; return }
Invoke-Git push $Config.remoto $tag | Out-Null
$ghArgs = @('release', 'create', $tag, '--title', $tag)
if ($notasArchivo) { $ghArgs += @('--notes-file', $notasArchivo) } else { $ghArgs += '--generate-notes' }
if ($a.Opts.prerelease) { $ghArgs += '--prerelease' }
if ($a.Opts.borrador) { $ghArgs += '--draft' }
& gh @ghArgs
if ($LASTEXITCODE -ne 0) { Stop-Auto 'gh no pudo crear el release.' 'Revisá que no exista ya y que tengas permisos.' }
Write-Ok "Release $tag creado."
