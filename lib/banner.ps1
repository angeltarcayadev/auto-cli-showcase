# Banner "Angel Tarcaya": cada # es un espacio con fondo rojo (#ff3b3b), sólido y sin depender de la fuente.
function Show-AngelBanner {
    $e = [char]27
    $r = "$e[48;2;255;59;59m"
    $z = "$e[0m"
    $art = @'
 #####  ###    ##  ######  ####### ##          ########  #####  ######   ######  #####  ##    ##  #####
##   ## ####   ## ##       ##      ##             ##    ##   ## ##   ## ##      ##   ##  ##  ##  ##   ##
####### ## ##  ## ##   ### #####   ##             ##    ####### ######  ##      #######   ####   #######
##   ## ##  ## ## ##    ## ##      ##             ##    ##   ## ##   ## ##      ##   ##    ##    ##   ##
##   ## ##   ####  ######  ####### #######        ##    ##   ## ##   ##  ###### ##   ##    ##    ##   ##
'@
    Write-Host ''
    foreach ($line in ($art -split '\r?\n')) {
        Write-Host (' ' + ($line -replace '#', "$r $z"))
    }
    Write-Host ''
}
