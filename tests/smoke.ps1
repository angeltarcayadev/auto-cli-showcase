# Prueba de humo: recorre el flujo completo en un repo temporal con un remoto local.
$ErrorActionPreference = 'Continue'
$auto = Join-Path $PSScriptRoot '../auto.ps1'
$tmp = Join-Path ([IO.Path]::GetTempPath()) "auto-smoke-$([guid]::NewGuid().ToString('N'))"
$fallos = 0
function Prueba([string]$nombre, [scriptblock]$bloque) {
    try { & $bloque; Write-Host "  ok    $nombre" -ForegroundColor Green }
    catch { $script:fallos++; Write-Host "  FALLA $nombre -> $($_.Exception.Message)" -ForegroundColor Red }
}
function Auto { $o = & $auto @args *>&1 | Out-String; if ($LASTEXITCODE -ne 0) { throw "auto $args => $o" }; $o }
function AutoFalla { $o = & $auto @args *>&1 | Out-String; if ($LASTEXITCODE -eq 0) { throw "auto $args debía fallar" }; $o }
function Verificar($cond, $msg) { if (-not $cond) { throw $msg } }

New-Item -ItemType Directory $tmp | Out-Null
$remoto = Join-Path $tmp 'remoto.git'; $obra = Join-Path $tmp 'obra'
git init -q --bare -b main $remoto
New-Item -ItemType Directory $obra | Out-Null; Set-Location $obra
git config --global user.email 'test@example.com'; git config --global user.name 'Test'
git config --global init.defaultBranch main

Prueba 'iniciar-repo crea repo, ramas y config' {
    Set-Content README.md 'hola'
    Auto --iniciar-repo | Out-Null
    Verificar (Test-Path .gitignore) 'sin .gitignore'; Verificar (Test-Path .automations.json) 'sin config'
    Verificar ((git branch --list dev)) 'sin dev'; Verificar ((git log -1 --pretty=%s) -eq 'chore: inicializa proyecto') 'primer commit'
}
Prueba 'conectar-remoto sube main y dev' { Auto --conectar-remoto $remoto | Out-Null; Verificar ((git ls-remote --heads origin).Count -eq 2) 'no subió' }
Prueba 'guardar bloquea main y dev' {
    Set-Content x.txt 'x'
    Verificar ((AutoFalla --guardar -t feat -m x) -match 'No se trabaja directo en .main.') 'main'
    git switch -q dev; Verificar ((AutoFalla --guardar -t feat -m x) -match 'No se trabaja directo en .dev.') 'dev'
    Remove-Item x.txt
}
Prueba 'crear-rama normaliza el nombre' { Auto --crear-rama feature 'sección hero' | Out-Null; Verificar ((git branch --show-current) -eq 'feature/seccion-hero') "rama: $(git branch --show-current)" }
Prueba 'guardar con formato' { Set-Content a.txt 'x'; Auto --guardar -t feat -a ui -m 'agrega hero' | Out-Null; Verificar ((git log -1 --pretty=%s) -eq 'feat(ui): agrega hero') 'formato' }
Prueba 'subir (rama nueva)' { Auto --subir | Out-Null; Verificar ((git ls-remote --heads origin feature/seccion-hero)) 'no subió' }
Prueba 'estado' { Verificar ((Auto --estado) -match 'feature/seccion-hero') 'estado' }
Prueba 'terminar-rama' { Auto --terminar-rama --si | Out-Null; Verificar ((git branch --show-current) -eq 'dev') 'no volvió a dev'; Verificar (-not (git branch --list feature/seccion-hero)) 'no borró' }
Prueba 'apartar y recuperar' { Set-Content b.txt 'y'; git add b.txt; Auto --apartar -m nota | Out-Null; Verificar (-not (Test-Path b.txt)) 'no apartó'; Auto --recuperar | Out-Null; Verificar (Test-Path b.txt) 'no recuperó'; git add -A; git commit -qm 'chore: b' }
Prueba 'deshacer-commit' { Auto --deshacer-commit --si | Out-Null; Verificar ((git status --porcelain) -match 'b.txt') 'no deshizo'; git add -A; git commit -qm 'chore: b' }
Prueba 'deshacer-cambios' { Set-Content README.md 'cambiado'; Auto --deshacer-cambios README.md --si | Out-Null; Verificar ((Get-Content README.md) -eq 'hola') 'no restauró' }

# Comando propio del proyecto + hooks genéricos (así se resuelve lo específico, como generar un CV)
Prueba 'nuevo-comando crea un comando del proyecto' { Auto --nuevo-comando generar-cv -m 'Genera el CV' | Out-Null; Verificar (Test-Path .automations/commands/generar-cv.ps1) 'sin archivo'; Verificar ((Auto --ayuda) -match 'generar-cv') 'no aparece en ayuda'; Verificar ((Auto --generar-cv) -match 'Hecho') 'no corre' }
Prueba 'ayuda de un comando' { Verificar ((Auto --ayuda guardar) -match 'Uso:') 'ayuda' }
Set-Content .automations.json '{ "archivoVersion": "VERSION", "hooks": { "antesDeDesplegar": ["auto --generar-cv", "Set-Content hook.txt {version}"] } }'
git add -A; git commit -qm 'chore: config y comando'; git push -q origin dev *> $null

Prueba 'despliegue-prod: hooks, tag y alineación' {
    Auto --despliegue-prod parche --si | Out-Null
    Verificar ((git tag) -contains 'v0.0.1') 'sin tag'
    Verificar ((Get-Content VERSION).Trim() -eq '0.0.1') 'VERSION'
    Verificar ((Get-Content hook.txt).Trim() -eq '0.0.1') 'el hook no recibió {version}'
    Verificar ((git rev-parse main) -eq (git ls-remote origin refs/heads/main).Split()[0]) 'main no publicada'
    Verificar ((git rev-parse dev) -eq (git rev-parse main)) 'dev no alineada'
    Verificar ((git ls-remote --tags origin) -match 'v0.0.1') 'tag no subido'
    Verificar ((git branch --show-current) -eq 'dev') 'no volvió a la rama'
}
Prueba 'despliegue-prod sin cambios no hace nada' { Verificar ((Auto --despliegue-prod parche --si) -match 'nada que publicar') 'debía avisar' }
Prueba 'version menor' { Auto --version menor --si | Out-Null; Verificar ((git tag) -contains 'v0.1.0') 'sin v0.1.0' }
Prueba 'revertir-prod' {
    Set-Content nuevo.txt 'n'; git add -A; git commit -qm 'feat: nuevo'; Auto --despliegue-prod menor --si | Out-Null
    Verificar (Test-Path nuevo.txt) 'sin nuevo.txt'
    Auto --revertir-prod v0.0.1 --si | Out-Null
    git switch -q main; Verificar (-not (Test-Path nuevo.txt)) 'no revirtió archivos'; Verificar ((git log -1 --pretty=%s) -match 'revert') 'sin commit revert'; git switch -q dev
}
Prueba 'conflictos sin conflictos' { Verificar ((Auto --conflictos) -match 'No hay conflictos') 'conflictos' }
Prueba 'exportar-publico respeta export-ignore' {
    New-Item -ItemType Directory personal | Out-Null; Set-Content personal/x.txt 's'; Set-Content .gitattributes 'personal/ export-ignore'
    git add -A; git commit -qm 'chore: personal'
    Auto --exportar-publico (Join-Path $tmp 'pub') | Out-Null
    Verificar (Test-Path (Join-Path $tmp 'pub/README.md')) 'sin README'; Verificar (-not (Test-Path (Join-Path $tmp 'pub/personal'))) 'salió personal'
}
Prueba 'comando inexistente sugiere' { Verificar ((AutoFalla --guard) -match '--guardar') 'sin sugerencia' }
Prueba 'sin dos guiones avisa' { Verificar ((AutoFalla guardar) -match 'dos guiones') 'sin aviso' }
Prueba 'ayuda --md' { Verificar ((Auto --ayuda --md) -match '\| `--guardar`') 'md' }
Prueba 'doctor' { Verificar ((Auto --doctor) -match 'git') 'doctor' }

Set-Location $PSScriptRoot; Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
if ($fallos) { Write-Host "`n$fallos prueba(s) fallaron." -ForegroundColor Red; exit 1 } else { Write-Host "`nTodo bien." -ForegroundColor Green }
