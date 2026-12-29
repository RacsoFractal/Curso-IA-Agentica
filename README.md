# Curso-IA-Agentica
Planeación, apuntes y recursos para el curso intersemestral "Inteligencia artificial agéntica" impartido por parte del Departamento de Computación de la Facultad de Ingeniería (UNAM).

## Requisitos

- GNU Make, `sh` y las utilidades de línea de comandos empleadas por el
  [Makefile](Makefile), entre ellas `find`, `sed`, `grep`, `sort` y `paste`.
  Para las metas de limpieza se necesita `realpath` con soporte para `-m`.
- Una distribución de TeX con `latexmk`, `pdflatex` y BibTeX. Debe incluir
  `subfiles`, los estilos bibliográficos `IEEEtran.bst` e `ieeetr.bst` y los
  paquetes de [`config/preamble.tex`](config/preamble.tex): `hyperref`, `url`,
  `comment`, `graphicx`, `inputenc`, `fontenc`, `csquotes`, `float`, `tcolorbox`
  con sus bibliotecas, `amsmath`, `geometry`, `lmodern`, `textcomp`, `adjustbox`,
  `multicol`, `caption`, `emptypage`, `xcolor`, `listings`, `mdframed`,
  `changepage`, `fancyhdr`, `lastpage`, `xparse`, `enumitem`, `needspace`,
  `lipsum`, `tocloft`, `epigraph`, `paracol`, `fontawesome5`, `tikz` y `etoc`,
  además de `babel` con el idioma español.
- `less` para `make rawlog`. El hook opcional `fractal` usa, para el visor,
  Zathura, `pgrep`, `setsid` y una sesión gráfica; sus scripts personales no
  son requisitos para compilar.

## Mapa del repositorio

| Ruta | Contenido |
|---|---|
| [`docs/info_curso/`](docs/info_curso/) | Temario, lineamientos, bibliografía y proyecto. |
| [`docs/material_apoyo/`](docs/material_apoyo/) | Plantilla, documentos de apoyo y libro agregador. |
| [`config/`](config/) | Preámbulo y configuración LaTeX compartida. |
| [`bibliography/main.bib`](bibliography/main.bib) | Base de datos bibliográfica. |
| [`code/`](code/), [`media/`](media/), [`prompts/`](prompts/) y [`slides/`](slides/) | Material por unidad; `code/` y `media/` también contienen recursos compartidos. |
| [`doc-to-slides-pipeline/`](doc-to-slides-pipeline/) | Pipeline autónoma de documento a presentación, separada de la compilación LaTeX. |

El árbol y las convenciones para ampliarlo están en [AGENTS.md](AGENTS.md).

## Compilar documentos

Ejecuta `make` desde la **raíz del repositorio**. El Makefile llama a
`latexmk` con `-cd-` para que la compilación no cambie a la carpeta de la
fuente: así se resuelven las rutas a `config/`, `bibliography/`, `code/` y
`media/` desde la raíz. `-norc` evita cargar archivos de configuración
`.latexmkrc`.

| Comando | Qué hace |
|---|---|
| `make` o `make main` | Compila `MAIN` si hace falta. Por defecto es `docs/material_apoyo/00_Template.tex`. |
| `make all` | Compila todas las fuentes encontradas, incluidos los agregadores. |
| `make info_curso` | Compila la sección de información del curso, sin agregadores. |
| `make material_apoyo` | Compila la sección de material de apoyo, sin agregadores. |
| `make docs/material_apoyo/00_Template.tex`, `make 00_Template.tex` o `make 00_Template` | Compila solo la fuente solicitada, por ruta o por nombre exacto. |
| `make estado` | Consulta el estado de los PDFs agregadores sin compilar. |
| `make rawlog` | Abre en `less` el `.log` de `MAIN`; debe existir un log de un intento anterior. |
| `make clean` | Borra los archivos intermedios, el informe si existe y el PDF de `MAIN`. |
| `make clean-all` | Borra los directorios de salida `build/`, `products/` y `reports/`. |

Para cambiar `MAIN`, usa la ruta de la fuente con o sin la extensión `.tex`.
La misma selección sirve para compilar, consultar el log o limpiar:

```sh
make MAIN=docs/info_curso/3_Proyecto
make MAIN=docs/info_curso/3_Proyecto.tex rawlog
```

Los atajos buscan el nombre exacto, no un prefijo. Si dos secciones tienen
una fuente del mismo nombre, indica la ruta completa desde la raíz, por
ejemplo `docs/material_apoyo/00_Template.tex`. Una meta `.tex` que no
corresponde a una fuente compilable (por ejemplo `config/preamble.tex`)
recibe un error específico; una meta desconocida sin extensión conserva
el diagnóstico habitual de GNU Make (`No rule to make target`).

Para construir solo el libro que reúne la información del curso y el
material de apoyo:

```sh
make docs/material_apoyo/material-completo.tex
```

El PDF resultante es `products/material_apoyo/material-completo.pdf`.
Por convención, las fuentes con nombre `material-completo*.tex` son
agregadores; el Makefile las reconoce por nombre, no por su contenido.
`make all` las incluye y las metas por sección las omiten. `make estado`
consulta únicamente esos PDFs con `make -q`: muestra `al día` si devuelve
cero y `desactualizado` ante cualquier código distinto de cero, incluso si la
consulta encuentra un error.

### Salidas y dependencias

El Makefile descubre fuentes con `docs/*/*.tex` y aplica la regla
`products/%.pdf: docs/%.tex`. `PSTEM` para `MAIN`, o `pstem` para otra fuente,
es la ruta sin `docs/` ni `.tex`. El PDF conserva esa ruta debajo de
`products/`; `bname` y `rname` reemplazan `/` por `.` para nombrar los
archivos intermedios y los informes, respectivamente. Así, el nombre de
la sección distingue a dos fuentes con el mismo nombre base. Ejemplo:

| Salida de `docs/material_apoyo/00_Template.tex` | Ruta |
|---|---|
| PDF de entrega | `products/material_apoyo/00_Template.pdf` |
| PDF intermedio y log | `build/material_apoyo.00_Template.pdf` y `build/material_apoyo.00_Template.log` |
| Registros de dependencias | `build/material_apoyo.00_Template.fls`, `build/material_apoyo.00_Template.fdb_latexmk` y `build/material_apoyo.00_Template.d` |
| Informe si el hook lo genera | `reports/material_apoyo.00_Template.txt` |

Tras una compilación exitosa, el Makefile deriva el `.d` de las entradas
realmente leídas por `pdflatex` (en `.fls`) y de las rutas a archivos BibTeX
`.bib` y `.bst` registradas por `latexmk` (en `.fdb_latexmk`). El `.d` registra
rutas del repositorio, como subdocumentos y recursos. Complementa, pero no
sustituye, las dependencias comunes que se consultan siempre:
`config/*.tex`, `bibliography/*.bib`, `code/*` y los archivos bajo `media/`.

Antes de `clean` o `clean-all`, `realpath -m` normaliza las rutas de salida.
La limpieza se detiene si alguna no resuelve exactamente a un directorio de
la lista permitida dentro del repositorio: `build/`, `products/` o `reports/`.
Esas tres salidas y el selector `local` están ignorados por Git.

### Hooks personales (opcionales)

Sin un hook activo, el flujo compartido produce PDFs sin informes,
notificaciones ni visor. Para activar un hook, coloca exactamente un nombre
registrado (por ejemplo, `fractal`) en el archivo `local` de la raíz. Usa
`make LOCAL= <meta>` para desactivarlo en una invocación, aunque exista
`local`.

El Makefile invoca el hook después de cada intento de compilación, también
si falla, de modo que pueda notificar el error sin alterar el resultado de
la compilación. El hook `fractal` delega el informe y la notificación a
`$HOME/.config/sh-scripts/latex-compile-notify.sh` y el ajuste del visor a
`$HOME/.config/sh-scripts/zathura-fit-width.sh`. Estos scripts no se
distribuyen en el repositorio.

- `HOOK_DOC` identifica el documento por su `pstem`, sin `docs/` ni
  `.tex`. Su valor por defecto es el de `MAIN`; las recetas pasan el del
  documento que procesan.
- `HOOK_VIEW` controla el visor: vacío lo desactiva y un valor no vacío lo
  habilita en `fractal` si existe un PDF. Para `all`, `info_curso` y
  `material_apoyo` se deja vacío por defecto: el lote puede notificar, pero
  no abre un visor por documento.
- `HOOK_ONLY=view` solicita solo el visor, sin informe ni notificación.
  `main` y los atajos hacen esa llamada al quedar disponible el PDF, incluso
  cuando no se recompila.
- `ZATHURA_WIDTH` vale `auto` por defecto; el script personal calcula el
  ancho para que la página quepa. Un número fija el ancho en píxeles.

Para registrar un hook nuevo, añade su nombre a `HOOKS` y define la meta
del mismo nombre en la sección de hooks personales del Makefile. Usa
`HOOK_DOC` para localizar las salidas y respeta `HOOK_VIEW` y `HOOK_ONLY`
para que funcione tanto en compilaciones por lote como en las llamadas de
solo visor. Escribe ese nombre en `local` para seleccionarlo; no versiones
el selector ni des por disponibles los scripts personales en otros equipos.

## Añadir una fuente

1. Guarda el `.tex` directamente en [`docs/info_curso/`](docs/info_curso/) o
   [`docs/material_apoyo/`](docs/material_apoyo/), según su propósito. Usa
   letras ASCII, dígitos, puntos, guiones o guiones bajos en el nombre, sin
   espacios. Puedes partir de la
   [plantilla](docs/material_apoyo/00_Template.tex), que usa `subfiles`.
2. Compílalo desde la raíz con `make` y su ruta completa. No hace falta
   registrarlo en el Makefile: el patrón de fuentes lo descubre.
3. Si quieres que también aparezca en el libro, añade o descomenta la
   llamada `\subfile{docs/<sección>/<nombre>}` donde corresponda en
   [`material-completo.tex`](docs/material_apoyo/material-completo.tex), y
   compila el libro para verificar ambas formas de uso.

## Licencias

- El material didáctico original se distribuye bajo [CC BY-NC-SA 4.0](LICENSE).
- La configuración LaTeX de `config/` se distribuye bajo [MIT](config/LICENSE).
- Los logotipos institucionales no están cubiertos por ninguna de esas
  licencias. Consulta [NOTICE](NOTICE) para el inventario, las dependencias
  de terceros y las condiciones de reutilización.
