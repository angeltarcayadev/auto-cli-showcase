# GRUPO: 5 Despliegue
# DESCRIPCION: Construye el proyecto como se publica (comando definido en .automations.json)
# USO: auto --construir [ver]

Assert-Repo
$a = ConvertFrom-Argumentos $args
if (-not $Config.hooks.construir) {
    Stop-Auto 'Este proyecto no tiene definido cómo construirse.' 'En .automations.json agregá: "hooks": { "construir": "npm run build", "ver": "npm run preview" }'
}
Invoke-Hooks @($Config.hooks.construir) 'construir'
Write-Ok 'Construcción terminada.'
if ($a.Pos[0] -eq 'ver' -or $a.Opts.ver) {
    if (-not $Config.hooks.ver) { Write-Aviso 'No hay hooks.ver definido.'; return }
    Invoke-Hooks @($Config.hooks.ver) 'ver'
}
