# Diseño de terminal

Colores: fondo `#0d0f12`, superficie `#151922`, rojo marca `#ff3b3b`, rojo oscuro `#c62828`, verde `#4ade80`, azul `#60a5fa`, violeta `#c084fc`. Fuente: JetBrainsMono Nerd Font.

- **Prompt**: [`terminal/angel-tarcaya.omp.json`](../terminal/angel-tarcaya.omp.json) para oh-my-posh. Muestra sistema, hora (HH:mm:ss), CPU/RAM, tiempo del comando, Node, Git, usuario, ruta y estado.
- **Banner**: [`lib/banner.ps1`](../lib/banner.ps1). Cada `#` es un espacio con fondo rojo, así queda sólido sin depender de la fuente.
- **Perfil**: `./instalar.ps1 -Terminal` agrega ambos al perfil de PowerShell y muestra el banner al abrir la terminal.
