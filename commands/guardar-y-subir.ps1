# GRUPO: 2 Día a día
# DESCRIPCION: Hace --guardar y --subir en un solo paso
# USO: auto --guardar-y-subir [-t tipo] [-m "mensaje"]

Invoke-Comando 'guardar' $args
Invoke-Comando 'subir'
