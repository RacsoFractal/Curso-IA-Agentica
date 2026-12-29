# AGENTS.md

Instrucciones para los agentes de IA que trabajen en este repo
(Curso-IA-Agentica). Lee este archivo antes de cualquier cambio.

## Commits

Todos los commits deben seguir [Conventional Commits v1.0.0](https://www.conventionalcommits.org/en/v1.0.0/):

- Formato: `<tipo>(<scope>): <asunto>` con tipo en minúsculas
  (`feat`, `fix`, `docs`, `refactor`, `test`, `chore`, ...).
- Asunto ≤ 72 caracteres, en imperativo, sin punto final, en español.
- El cuerpo (opcional) explica el *porqué*, no el *qué* — el diff ya muestra el qué. También en español.
- Ejemplo del formato del asunto (rama `feat/ejemplos`): `refactor(ejemplos): nombra las carpetas con los títulos del temario`.

## Pull requests

- Siempre en **draft** hasta que el autor diga lo contrario.
- El título sigue el mismo formato de Conventional Commits.
- La descripción debe tener, como mínimo, estas tres secciones:

  ```markdown
  ## Qué cambió?
  <lista de cambios, no un recuento línea por línea>

  ## Por qué?
  <motivación y problema que resuelve>

  ## Testing
  <evidencia de que se verificó: resultado de slides, muestra de ejecución
  de agentes, salida de notebook/CLI, etc.>
  ```

- Un PR = un concern. No mezclar cambios independientes en el mismo PR.

## Layout del repo

La raíz organiza el material por familia. `docs/` se divide en secciones
documentales; `media/`, `code/`, `prompts/` y `slides/` conservan las carpetas
por unidad del temario. **Obligatorio: si un cambio crea, mueve o borra una
carpeta de familia, sección o unidad, actualizar esta sección en el mismo PR.**

```
Curso-IA-Agentica/
├── AGENTS.md                      # este archivo
├── AUDIT.md
├── README.md
├── LICENSE
├── NOTICE
├── .gitignore
├── Makefile                       # compilación de las fuentes LaTeX
├── bibliography/
│   └── main.bib
├── config/                        # configuración LaTeX (MIT; config/LICENSE)
├── docs/
│   ├── info_curso/                # fuentes .tex de información del curso
│   └── material_apoyo/            # fuentes .tex de apoyo y libro agregador
├── media/                         # las 8 carpetas de unidad, más:
│   ├── logos/
│   └── example-figure.jpg
├── code/                          # las 8 carpetas de unidad, más:
│   └── ejemplo-estilos-listing.c
├── prompts/                       # las 8 carpetas de unidad
├── slides/                        # las 8 carpetas de unidad
├── build/                         # compilación intermedia (ignorado)
├── products/                      # PDFs por sección (ignorado)
├── reports/                       # informes de hooks (ignorado)
├── local                          # selector opcional de hook (ignorado)
└── doc-to-slides-pipeline/         # CLI autónomo: documento → presentación
    ├── bin/pipeline
    ├── skills/                    # skills de la pipeline
    ├── hooks/                     # hooks/SOP para Pi, Opencode, Claude, etc.
    └── docs/                      # documentación del agente de la pipeline
```

Carpetas de unidad (el número es el de la unidad en el temario):

| # | Título de la unidad | Carpeta |
|---|---|---|
| 01 | Fundamentos de la inteligencia artificial | `01_fundamentos_de_ia` |
| 02 | Impacto, riesgo e implicaciones éticas relacionadas al uso de IA | `02_impacto_riesgo_y_etica` |
| 03 | Ingeniería del prompt | `03_ingenieria_del_prompt` |
| 04 | Tokenización, ventana de contexto y sesiones | `04_tokenizacion` |
| 05 | Desarrollo y verificación de código con IA | `05_desarrollo_y_verificacion` |
| 06 | Harness agéntico y ejecución en el sistema operativo | `06_harness` |
| 07 | Documentos de contexto en el sistema de archivos | `07_documentos_de_contexto` |
| 08 | Arquitectura agéntica y sistemas multiagente | `08_arquitectura_agentica` |

Convenciones del layout:

- Cinco familias en la raíz: `media/`, `code/`, `prompts/`, `docs/` y `slides/`.
  No se crean familias nuevas sin acordarlo antes en un PR.
- Las fuentes LaTeX se guardan como archivos `.tex` directamente en
  `docs/info_curso/` o `docs/material_apoyo/`, sin subcarpetas. `docs/` no
  contiene carpetas de unidad.
- `media/`, `code/`, `prompts/` y `slides/` contienen las 8 carpetas de unidad
  de la tabla anterior y no se crean unidades fuera de ella. El nombre es el
  prefijo numérico de la unidad más un slug corto de su título: minúsculas, sin
  acentos y con guiones bajos. Los recursos compartidos de `code/` y `media/`
  señalados en el árbol no pertenecen a una unidad.
- Las carpetas de unidad vacías llevan `.gitkeep` para que git las trackee.
  Hasta que haya material, la carpeta vacía **es** el placeholder: no hace
  falta un archivo que lo diga.
- `doc-to-slides-pipeline/` es autónomo: su documentación interna vive en
  `doc-to-slides-pipeline/docs/AGENTS.md` (placeholder por ahora); este
  archivo manda para el repo completo.
- El material de una unidad se reparte por familia, no por unidad: por ejemplo,
  el código de la unidad 04 va en `code/04_tokenizacion/` y sus slides en
  `slides/04_tokenizacion/`.

## Convenciones adicionales

- Idioma: español para commits, PRs y documentación.
- Branches: `tipo/corto-descripción` en kebab-case (`feat/ejemplos`).
- Contenido placeholder: marcarlo explícitamente con
  `PLACEHOLDER` / "pendiente" para que nadie asuma que está implementado. Las
  carpetas de material vacías son la excepción: su emptiness ya es la señal.

## Evidencia de testing

La suite de tests **no es obligatoria**. Lo que sí se exige es evidencia
de que la verificación se realizó, adjuntada en la sección **Testing**
del PR. Ejemplos válidos según el tipo de cambio:

- Pipeline: resultado o captura de las slides que se generaron.
- Agentes (Opencode, Pi, Claude, etc.): muestra de la ejecución
  (transcripción, log o screenshot).
- Notebooks: salida de las celdas tras ejecutar el notebook.
- CLI: salida de los comandos corridos
  (p. ej. `./doc-to-slides-pipeline/bin/pipeline stages`).

Verificación mínima antes de abrir el PR:

1. `bash -n doc-to-slides-pipeline/bin/pipeline` si se tocó el CLI.
2. `./doc-to-slides-pipeline/bin/pipeline stages` responde (si se tocó la
   pipeline, o como comprobación de salud del repo).
3. Layout descrito arriba = estructura real
   (`find . -type d -not -path './.git*'`).
4. Nada de secrets, `.env` ni archivos generados (ver `.gitignore`).
