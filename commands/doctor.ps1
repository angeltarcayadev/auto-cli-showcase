# GRUPO: 8 Herramienta
# DESCRIPCION: Revisa que tengas todo instalado
# USO: auto --doctor

Write-Titulo 'Revisión del entorno'
foreach ($t in @(@('git', 'obligatorio'), @('gh', 'Pull Requests, releases y repos'), @('oh-my-posh', 'prompt de la terminal'), @('node', 'si tu proyecto usa npm'), @('code', 'para --conflictos'))) {
    if (Get-Command $t[0] -ErrorAction SilentlyContinue) { Write-Ok "$($t[0]) ($($t[1]))" } else { Write-Aviso "$($t[0]) no encontrado ($($t[1]))" }
}
if (Get-Command gh -ErrorAction SilentlyContinue) {
    & gh auth status *> $null
    if ($LASTEXITCODE -eq 0) { Write-Ok 'gh con sesión iniciada' } else { Write-Aviso 'gh sin sesión: corré gh auth login' }
}
Write-Info "PowerShell $($PSVersionTable.PSVersion)"
Write-Info 'Fuente: instalá una Nerd Font (JetBrainsMono Nerd Font) y elegila en tu terminal.'
