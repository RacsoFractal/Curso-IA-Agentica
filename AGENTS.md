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

Estructura acordada del repo. Las carpetas de material se crean vacías (con su
`.gitkeep`) a medida que se materializa el material de cada unidad: si una
familia o una carpeta de unidad no existe todavía, créala antes de agregar
contenido. **Obligatorio: si un cambio altera esta estructura (crear, mover o
borrar carpetas de familia o de unidad), actualizar esta sección en el mismo
PR.**

La raíz declara la **familia del material** y cada familia se subdivide en una
carpeta por **unidad del temario** del curso:

```
Curso-IA-Agentica/
├── AGENTS.md                      # este archivo
├── README.md
├── LICENSE
├── .gitignore
├── media/                         # material audiovisual (imágenes, video)
│   ├── 01_fundamentos_de_ia/      # una carpeta por unidad del temario
│   ├── 02_impacto_riesgo_y_etica/
│   ├── 03_ingenieria_del_prompt/
│   ├── 04_tokenizacion/
│   ├── 05_desarrollo_y_verificacion/
│   ├── 06_harness/
│   ├── 07_documentos_de_contexto/
│   └── 08_arquitectura_agentica/
├── code/                          # código ejecutable de ejemplo
│                                   # (las mismas 8 carpetas de unidad)
├── prompts/                       # prompts del curso
│                                   # (las mismas 8 carpetas de unidad)
├── docs/                          # documentos de apoyo
│                                   # (las mismas 8 carpetas de unidad)
├── slides/                        # diapositivas generadas
│                                   # (las mismas 8 carpetas de unidad)
└── doc-to-slides-pipeline/        # CLI: documento → presentación didáctica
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
- Cada familia contiene las 8 carpetas de unidad de la tabla anterior, y solo
  esas: no se crean carpetas de unidad fuera de la tabla. El nombre es el
  prefijo numérico de la unidad más un slug corto de su título: minúsculas, sin
  acentos y con guiones bajos.
- Los directorios vacíos llevan `.gitkeep` para que git los trackee. Hasta que
  haya material, la carpeta vacía **es** el placeholder: no hace falta un
  archivo que lo diga.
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
