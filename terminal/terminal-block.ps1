# Prompt de oh-my-posh con el diseño de Angel Tarcaya
Invoke-Expression (@(& 'oh-my-posh' init pwsh --config (Join-Path $AutoCli 'terminal/angel-tarcaya.omp.json')) -join "`n")
Import-Module Terminal-Icons -ErrorAction SilentlyContinue

# Banner solo en la primera línea de cada sesión
. (Join-Path $AutoCli 'lib/banner.ps1')
$global:OmpPrompt = $function:prompt
$global:FirstTerminalRun = $true
function prompt {
    if ($global:FirstTerminalRun) {
        Clear-Host
        Show-AngelBanner
        $global:FirstTerminalRun = $false
    }
    & $global:OmpPrompt
}
