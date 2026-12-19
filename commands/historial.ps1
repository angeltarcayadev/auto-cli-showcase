# GRUPO: 2 Día a día
# DESCRIPCION: Muestra los últimos commits de forma compacta y visual
# USO: auto --historial [cantidad]

Assert-Repo
$a = ConvertFrom-Argumentos $args
$n = if ($a.Pos[0]) { $a.Pos[0] } else { 15 }
& git log --oneline --graph --decorate -n $n
