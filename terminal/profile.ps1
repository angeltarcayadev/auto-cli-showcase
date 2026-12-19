# >>> auto-cli >>>
# Bloque administrado por auto-cli (instalar.ps1). No lo edites a mano: se reemplaza al reinstalar.
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$AutoCli = Join-Path $HOME '.auto-cli'

# Comando auto (disponible en cualquier proyecto Git)
function auto { & (Join-Path $AutoCli 'auto.ps1') @args }

#TERMINAL#
# <<< auto-cli <<<
