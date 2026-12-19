# Repositorio privado y público

| | Privado `auto-cli` | Público `auto-cli-showcase` |
|---|---|---|
| Contenido | Todo, incluida `personal/` | Copia limpia, sin lo marcado `export-ignore` |
| Para qué | Trabajar día a día | Compartir y publicar los releases |

`.gitattributes` define qué no sale al público (`personal/`, `.auto/`).

## Crear el privado (desde la carpeta del proyecto)

```powershell
gh auth login                      # una sola vez
auto --publicar-repo -n auto-cli --privado
```

## Crear el público

```powershell
auto --exportar-publico ../auto-cli-showcase   # copia limpia
cd ../auto-cli-showcase
git init -b main; git add -A; git commit -m "chore: versión inicial"
gh repo create auto-cli-showcase --public --source . --push
```

## Publicar una versión

```powershell
auto --despliegue-prod menor       # actualiza VERSION y CHANGELOG, mergea dev a main, crea el tag
auto --release                     # release en GitHub con las notas del CHANGELOG
```

Al subir un tag `v*`, el workflow `release.yml` corre las pruebas, empaqueta el `.zip` con `SHA256SUMS.txt` y crea el release solo. Para que el público tenga la misma versión, repetí el export y el push.

Nunca guardes tokens ni contraseñas en Git.
