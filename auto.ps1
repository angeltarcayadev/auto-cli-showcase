# ============================================================
#  auto.ps1 - Punto de entrada
#  Uso:  auto --<comando> [argumentos]
#  Ej:   auto --crear-rama
#        auto --guardar
#        auto --ayuda
# ============================================================

$ErrorActionPreference = 'Continue'
$AutoRoot = $PSScriptRoot
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

. (Join-Path $AutoRoot 'lib\helpers.ps1')
. (Join-Path $AutoRoot 'lib\banner.ps1')
$AutoVersion = (Get-Content (Join-Path $AutoRoot 'VERSION') -Raw -ErrorAction SilentlyContinue)
if ($AutoVersion) { $AutoVersion = $AutoVersion.Trim() } else { $AutoVersion = '?' }

$GruposOrden = @{}

function Show-Ayuda {
    param([string]$Detalle, [switch]$Markdown)
    $cmds = Get-InfoComandos
    if ($Detalle) {
        $c = $cmds | Where-Object Nombre -eq $Detalle
        if (-not $c) { Write-Error2 "No existe el comando '--$Detalle'."; return }
        Write-Titulo "auto --$($c.Nombre)"; Write-Host "  $($c.Desc)"
        if ($c.Uso) { Write-Info "Uso: $($c.Uso)" }
        if ($c.Proyecto) { Write-Info 'Comando propio de este proyecto.' }
        return
    }
    if ($Markdown) {
        $actual = ''
        foreach ($c in ($cmds | Where-Object { -not $_.Proyecto } | Sort-Object Grupo, Nombre)) {
            if ($c.Grupo -ne $actual) { $actual = $c.Grupo; ''; "## $($actual.Substring(2))"; ''; '| Comando | Qué hace | Uso |'; '|---|---|---|' }
            "| ``--$($c.Nombre)`` | $($c.Desc) | ``$($c.Uso)`` |"
        }
        return
    }
    if ($script:UsarAnsi) { Show-AngelBanner }
    Write-Marca "auto $AutoVersion  ·  $($cmds.Count) comandos"
    Write-Info 'Uso: auto --<comando>      Detalle: auto --ayuda <comando>'
    $actual = ''
    foreach ($c in ($cmds | Sort-Object Grupo, Nombre)) {
        if ($c.Grupo -ne $actual) { $actual = $c.Grupo; Write-Titulo $actual.Substring(2) }
        Write-Color ("  --{0,-20}" -f $c.Nombre) '96;165;250' 'Cyan' -SinSalto
        $extra = if ($c.Proyecto) { ' (proyecto)' } else { '' }
        Write-Host "$($c.Desc)$extra"
    }
    Write-Host ''
}

# ---------- Leer el comando ----------
$todos = @($args)
if ($todos -contains '--si' -or $todos -contains '-y') { $global:AutoSi = $true; $todos = @($todos | Where-Object { $_ -ne '--si' -and $_ -ne '-y' }) }
if ($todos.Count -eq 0) { $todos = @('--ayuda') }
$comando = if ($todos.Count -gt 0) { [string]$todos[0] } else { '--ayuda' }
$resto = @(if ($todos.Count -gt 1) { $todos[1..($todos.Count - 1)] })

if (-not $comando.StartsWith('--')) {
    Write-Error2 "Los comandos se escriben con dos guiones. Ejemplo: auto --$comando"
    exit 1
}
$nombre = $comando.Substring(2).ToLower()
if ($nombre -eq 'version-herramienta') { $nombre = 'acerca' }

# ---------- Ejecutar ----------
$codigo = 0
$raiz = Get-Git rev-parse --show-toplevel
if ($raiz) { Push-Location $raiz }
try {
    $Config = Get-AutoConfig
    if ($nombre -in @('ayuda', 'help', 'h')) {
        $a = ConvertFrom-Argumentos $resto
        Show-Ayuda -Detalle $a.Pos[0] -Markdown:([bool]$a.Opts.md)
    } else {
        $f = Find-Comando $nombre
        if (-not $f) {
            $parecidos = @(Get-InfoComandos | Where-Object { $_.Nombre -like "*$nombre*" } | ForEach-Object { "--$($_.Nombre)" })
            Stop-Auto "No existe el comando '--$nombre'." $(if ($parecidos) { "¿Quisiste decir: $($parecidos -join ', ')?" } else { "Escribí 'auto' para ver la lista." })
        }
        $global:AutoAyuda = ''
        & $f.FullName @resto
        Write-Host ''
    }
}
catch {
    $msg = $_.Exception.Message
    if ($msg.StartsWith('AUTO: ')) { Write-Error2 $msg.Substring(6); if ($global:AutoAyuda) { Write-Info $global:AutoAyuda } }
    else { Write-Error2 "Error inesperado: $msg"; Write-Info "$($_.InvocationInfo.ScriptName):$($_.InvocationInfo.ScriptLineNumber)" }
    Write-Host ''
    $codigo = 1
}
finally {
    if ($raiz) { Pop-Location }
}
exit $codigo
