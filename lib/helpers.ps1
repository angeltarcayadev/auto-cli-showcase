# ============================================================
#  helpers.ps1 - Funciones compartidas por todos los comandos
#  Compatible con PowerShell 5.1 y 7
# ============================================================

# ---------- Salida con colores (rojo de marca #ff3b3b) ----------
$script:UsarAnsi = $false
try {
    $script:UsarAnsi = (-not [Console]::IsOutputRedirected) -and (-not $env:NO_COLOR) -and ($PSVersionTable.PSVersion.Major -ge 7 -or $env:WT_SESSION)
} catch {}

function Write-Color {
    param([string]$Texto, [string]$Rgb, [string]$Alterno = 'Gray', [switch]$SinSalto)
    if ($script:UsarAnsi) {
        $e = [char]27
        $t = "$e[38;2;${Rgb}m$Texto$e[0m"
        if ($SinSalto) { Write-Host $t -NoNewline } else { Write-Host $t }
    } else {
        if ($SinSalto) { Write-Host $Texto -ForegroundColor $Alterno -NoNewline } else { Write-Host $Texto -ForegroundColor $Alterno }
    }
}
function Write-Marca  { param([string]$t) Write-Color $t '255;59;59' 'Red' }
function Write-Titulo { param([string]$t) Write-Host ''; Write-Color "▌ $t" '255;59;59' 'Red' }
function Write-Paso   { param([string]$t) Write-Color "  › $t" '96;165;250' 'Cyan' }
function Write-Ok     { param([string]$t) Write-Color "  ✔ $t" '74;222;128' 'Green' }
function Write-Aviso  { param([string]$t) Write-Color "  ! $t" '250;204;21' 'Yellow' }
function Write-Error2 { param([string]$t) Write-Color "  ✖ $t" '255;95;95' 'Red' }
function Write-Info   { param([string]$t) Write-Color "    $t" '138;145;160' 'Gray' }
function Write-Tenue  { param([string]$t) Write-Info $t }

# ---------- Errores controlados ----------
function Stop-Auto {
    param([string]$Mensaje, [string]$Ayuda = '')
    $global:AutoAyuda = $Ayuda
    throw "AUTO: $Mensaje"
}

# ---------- Preguntas ----------
$global:AutoSi = $false
function Confirmar {
    param([string]$Mensaje, [switch]$PorDefectoSi)
    if ($global:AutoSi) { return $true }
    $sufijo = if ($PorDefectoSi) { '(S/n)' } else { '(s/N)' }
    $r = Read-Host "  ? $Mensaje $sufijo"
    if ([string]::IsNullOrWhiteSpace($r)) { return [bool]$PorDefectoSi }
    return ($r.Trim().ToLower() -in @('s', 'si', 'sí', 'y', 'yes'))
}
function Read-Dato {
    param([string]$Pregunta, [string]$Defecto = '')
    $sufijo = if ($Defecto) { " [$Defecto]" } else { '' }
    $r = Read-Host "  ? $Pregunta$sufijo"
    if ([string]::IsNullOrWhiteSpace($r)) { return $Defecto }
    return $r.Trim()
}
function Select-Opcion {
    param([string]$Titulo, [string[]]$Opciones)
    if (-not $Opciones -or $Opciones.Count -eq 0) { Stop-Auto 'No hay opciones para elegir.' }
    Write-Host "  $Titulo"
    for ($i = 0; $i -lt $Opciones.Count; $i++) { Write-Host ("    {0,2}) {1}" -f ($i + 1), $Opciones[$i]) }
    $r = Read-Host '  ? Número'
    $n = 0
    if (-not [int]::TryParse($r, [ref]$n) -or $n -lt 1 -or $n -gt $Opciones.Count) { Stop-Auto 'Opción no válida.' }
    return $Opciones[$n - 1]
}

# ---------- Argumentos ----------
$global:AutoBooleanas = @('si', 'ver', 'abortar', 'prerelease', 'borrador', 'md', 'forzar', 'privado', 'publico', 'lista')
$global:AutoAlias = @{ m = 'mensaje'; t = 'tipo'; a = 'alcance'; n = 'nombre'; y = 'si'; h = 'ayuda' }
function ConvertFrom-Argumentos {
    param([object[]]$Tokens)
    $pos = New-Object System.Collections.ArrayList
    $opts = @{}
    $Tokens = @($Tokens)
    for ($i = 0; $i -lt $Tokens.Count; $i++) {
        $t = [string]$Tokens[$i]
        if ($t -match '^--?([A-Za-z][\w-]*)(?:=(.*))?$') {
            $n = $Matches[1].ToLower()
            $val = $Matches[2]
            if ($global:AutoAlias.ContainsKey($n)) { $n = $global:AutoAlias[$n] }
            if ($null -ne $val -and $val -ne '') { $opts[$n] = $val }
            elseif ($n -in $global:AutoBooleanas) { $opts[$n] = $true }
            elseif ($i + 1 -lt $Tokens.Count -and ([string]$Tokens[$i + 1]) -notmatch '^-') { $i++; $opts[$n] = [string]$Tokens[$i] }
            else { $opts[$n] = $true }
        } else { [void]$pos.Add($t) }
    }
    return @{ Pos = @($pos); Opts = $opts }
}

# ---------- Git ----------
function Get-Git {
    # Devuelve la salida o $null si git falla. No muestra errores.
    $o = & git @args 2>$null
    if ($LASTEXITCODE -ne 0) { return $null }
    return $o
}
function Invoke-Git {
    # Función simple (sin param) para que opciones como -m o -b pasen tal cual a git.
    $salida = & git @args 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0) { Stop-Auto "git $($args -join ' ') falló." (($salida | Out-String).Trim()) }
    return $salida
}
function Test-Git { & git @args *> $null; return ($LASTEXITCODE -eq 0) }

function Assert-Repo {
    if (-not (Get-Git rev-parse --show-toplevel)) { Stop-Auto 'Esta carpeta no es un repositorio Git.' 'Corré: auto --iniciar-repo' }
}
function Get-RamaActual { $r = Get-Git branch --show-current; if ($r) { return ([string]($r | Select-Object -First 1)).Trim() } return '' }
function Test-RamaExiste { param([string]$Rama) Test-Git show-ref --verify --quiet "refs/heads/$Rama" }
function Test-TieneRemoto { return [bool](Get-Git remote | Where-Object { $_ -eq $Config.remoto }) }
function Test-RamaRemota { param([string]$Rama) Test-Git show-ref --verify --quiet "refs/remotes/$($Config.remoto)/$Rama" }
function Test-Cambios { return [bool](Get-Git status --porcelain) }
function Assert-Limpio {
    if (Test-Cambios) { Stop-Auto 'Tenés cambios sin guardar.' 'Guardalos con: auto --guardar   o apartalos con: auto --apartar' }
}
function Test-RamaProtegida { param([string]$Rama) return ($Rama -in @($Config.ramaProduccion, $Config.ramaDesarrollo)) }
function Assert-RamaDeTrabajo {
    $r = Get-RamaActual
    if ((Test-RamaProtegida $r) -and -not $Config.permitirCommitEnProtegidas) {
        Stop-Auto "No se trabaja directo en '$r'." 'Creá una rama propia con: auto --crear-rama'
    }
}
function Assert-Gh {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { Stop-Auto 'Falta GitHub CLI (gh).' 'Instalalo con: winget install GitHub.cli   y luego: gh auth login' }
    & gh auth status *> $null
    if ($LASTEXITCODE -ne 0) { Stop-Auto 'GitHub CLI no tiene sesión iniciada.' 'Corré: gh auth login' }
}
function Format-NombreRama {
    param([string]$Texto)
    $n = $Texto.Normalize([Text.NormalizationForm]::FormD)
    $sb = New-Object Text.StringBuilder
    foreach ($c in $n.ToCharArray()) { if ([Globalization.CharUnicodeInfo]::GetUnicodeCategory($c) -ne 'NonSpacingMark') { [void]$sb.Append($c) } }
    $s = $sb.ToString().ToLower() -replace '[^a-z0-9/_.-]+', '-'
    return $s.Trim('-')
}
function Resolve-CambiosPendientes {
    # Ofrece guardar o apartar antes de cambiar de rama.
    if (-not (Test-Cambios)) { return }
    Write-Aviso 'Tenés cambios sin guardar.'
    $op = Select-Opcion 'Qué hacemos con ellos?' @('Apartarlos (vuelven con auto --recuperar)', 'Cancelar')
    if ($op -like 'Cancelar*') { Stop-Auto 'Cancelado.' }
    Invoke-Git stash push -u -m "auto $(Get-Date -Format 'yyyy-MM-dd HH:mm')" | Out-Null
    Write-Ok 'Cambios apartados.'
}
function Invoke-Comando {
    param([string]$Nombre, [object[]]$Argumentos = @())
    $f = Find-Comando $Nombre
    if (-not $f) { Stop-Auto "No existe el comando '--$Nombre'." }
    & $f.FullName @Argumentos
}

# ---------- Versiones (tags vX.Y.Z) ----------
function Get-UltimaVersion {
    # No se pasa un patrón con * a git: PowerShell lo expandiría contra archivos (VERSION).
    $t = @(Get-Git tag --sort=-v:refname | Where-Object { $_ -like "$($Config.prefijoTag)[0-9]*" })
    if ($t.Count) { return [string]$t[0] }
    return $null
}
function Get-SiguienteVersion {
    param([string]$Tipo)
    $ult = Get-UltimaVersion
    $base = if ($ult) { $ult.Substring($Config.prefijoTag.Length) } else { '0.0.0' }
    if ($base -notmatch '^(\d+)\.(\d+)\.(\d+)') { Stop-Auto "La última versión '$ult' no tiene formato X.Y.Z." }
    $ma = [int]$Matches[1]; $mi = [int]$Matches[2]; $pa = [int]$Matches[3]
    switch ($Tipo) {
        { $_ -in 'mayor', 'major' } { $ma++; $mi = 0; $pa = 0 }
        { $_ -in 'menor', 'minor' } { $mi++; $pa = 0 }
        { $_ -in 'parche', 'patch' } { $pa++ }
        default { Stop-Auto "Tipo de versión '$Tipo' no válido." 'Usá: parche, menor o mayor' }
    }
    return "$ma.$mi.$pa"
}
function Select-TipoVersion {
    param($Pedido)
    if ($Pedido) { return $Pedido }
    $ult = Get-UltimaVersion
    $txt = if ($ult) { "última: $ult" } else { 'todavía no hay versiones' }
    $op = Select-Opcion "Tipo de versión ($txt)" @('parche (correcciones pequeñas)', 'menor (funcionalidad nueva)', 'mayor (cambio grande)')
    return ($op -split ' ')[0]
}

# ---------- Hooks del proyecto ----------
function Invoke-Hooks {
    param($Lista, [string]$Etapa, [hashtable]$Vars = @{})
    foreach ($cmd in @($Lista | Where-Object { $_ })) {
        $c = [string]$cmd
        foreach ($k in $Vars.Keys) { $c = $c.Replace("{$k}", [string]$Vars[$k]) }
        Write-Paso "[$Etapa] $c"
        $global:LASTEXITCODE = 0
        if ($c -match '^auto\s+--([\w-]+)\s*(.*)$') {
            # Un hook puede llamar a otro comando de auto (incluidos los del proyecto)
            $rest = if ($Matches[2]) { @($Matches[2] -split '\s+') } else { @() }
            Invoke-Comando $Matches[1] $rest
        } else { Invoke-Expression $c }
        if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { Stop-Auto "Falló el paso '$c'." "Etapa: $Etapa" }
    }
}

# ---------- Configuración ----------
function ConvertTo-Hashtable {
    param($Objeto)
    if ($null -eq $Objeto) { return $null }
    if ($Objeto -is [System.Management.Automation.PSCustomObject]) {
        $h = @{}
        foreach ($p in $Objeto.PSObject.Properties) { $h[$p.Name] = ConvertTo-Hashtable $p.Value }
        return $h
    }
    if ($Objeto -is [System.Collections.IList]) { return @($Objeto | ForEach-Object { ConvertTo-Hashtable $_ }) }
    return $Objeto
}
function Merge-Config {
    param([hashtable]$Base, [hashtable]$Extra)
    foreach ($k in @($Extra.Keys)) {
        if ($Base[$k] -is [hashtable] -and $Extra[$k] -is [hashtable]) { Merge-Config $Base[$k] $Extra[$k] }
        else { $Base[$k] = $Extra[$k] }
    }
}
function Get-AutoConfig {
    $cfg = @{
        remoto = 'origin'; ramaProduccion = 'main'; ramaDesarrollo = 'dev'; urlDev = ''; urlProd = ''
        permitirCommitEnProtegidas = $false; prefijoTag = 'v'; archivoVersion = ''; changelog = ''
        tiposCommit = @('feat', 'fix', 'style', 'refactor', 'docs', 'chore', 'perf', 'test', 'build', 'ci')
        hooks = @{ construir = ''; ver = ''; antesDeDesplegar = @(); despuesDeDesplegar = @() }
    }
    $archivos = @((Join-Path $AutoRoot 'config.json'))
    $raiz = Get-Git rev-parse --show-toplevel
    if ($raiz) { $archivos += (Join-Path $raiz '.automations.json') }
    foreach ($a in $archivos) {
        if (Test-Path $a) {
            try { Merge-Config $cfg (ConvertTo-Hashtable (Get-Content $a -Raw -Encoding UTF8 | ConvertFrom-Json)) }
            catch { Stop-Auto "No se pudo leer $a" 'Revisá que sea JSON válido.' }
        }
    }
    return $cfg
}

# ---------- Comandos (globales y del proyecto) ----------
function Get-CarpetasComandos {
    $c = @()
    $raiz = Get-Git rev-parse --show-toplevel
    if ($raiz) { $p = Join-Path (Join-Path $raiz '.automations') 'commands'; if (Test-Path $p) { $c += $p } }
    $c += (Join-Path $AutoRoot 'commands')
    return $c
}
function Find-Comando {
    param([string]$Nombre)
    foreach ($dir in (Get-CarpetasComandos)) {
        $f = Join-Path $dir "$Nombre.ps1"
        if (Test-Path $f) { return Get-Item $f }
    }
    return $null
}
function Get-InfoComandos {
    $vistos = @{}
    $lista = @()
    foreach ($dir in (Get-CarpetasComandos)) {
        $esProyecto = ($dir -notlike "$AutoRoot*")
        Get-ChildItem $dir -Filter '*.ps1' | ForEach-Object {
            if ($vistos.ContainsKey($_.BaseName)) { return }
            $vistos[$_.BaseName] = $true
            $l = Get-Content $_.FullName -TotalCount 5 -Encoding UTF8
            $g = ($l | Where-Object { $_ -match '^# GRUPO:' }) -replace '^# GRUPO:\s*', ''
            $d = ($l | Where-Object { $_ -match '^# DESCRIPCION:' }) -replace '^# DESCRIPCION:\s*', ''
            $u = ($l | Where-Object { $_ -match '^# USO:' }) -replace '^# USO:\s*', ''
            if (-not $g) { $g = '9 Otros' }
            $lista += [pscustomobject]@{ Grupo = [string]$g; Nombre = $_.BaseName; Desc = [string]$d; Uso = [string]$u; Proyecto = $esProyecto; Ruta = $_.FullName }
        }
    }
    return $lista
}
