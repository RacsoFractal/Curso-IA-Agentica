# AGENTS.md

Instrucciones para los agentes de IA que trabajen en este repo
(Curso-IA-Agentica). Lee este archivo antes de cualquier cambio.

## Commits

Todos los commits deben seguir [Conventional Commits v1.0.0](https://www.conventionalcommits.org/en/v1.0.0/):

- Formato: `<tipo>(<scope>): <asunto>` con tipo en minúsculas
  (`feat`, `fix`, `docs`, `refactor`, `test`, `chore`, ...).
- Asunto ≤ 72 caracteres, en imperativo, sin punto final, en español.
- El cuerpo (opcional) explica el *porqué*, no el *qué* — el diff ya muestra el qué. También en español.
- Ejemplo real de este repo: `feat(ejemplos): añadir carpetas por tema con prompts y código`.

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

Estructura actual. **Obligatorio: si un cambio altera esta estructura
(crear, mover o borrar carpetas como `docs/` o `material/`), actualizar
esta sección en el mismo commit.**

```
Curso-IA-Agentica/
├── AGENTS.md                      # este archivo
├── README.md
├── LICENSE
├── .gitignore
├── prompt-engineering/
│   ├── prompts/                   # prompts del tema
│   └── codigo/                    # código de ejemplo del tema
├── tokenization/
│   ├── prompts/
│   └── codigo/
├── ai-coding/
│   ├── prompts/
│   └── codigo/
├── ai-harnesses/
│   ├── prompts/
│   └── codigo/
├── persistent-memory/
│   ├── prompts/
│   └── codigo/
├── agentic-architecture/
│   ├── prompts/
│   └── codigo/
└── doc-to-slides-pipeline/
    ├── bin/pipeline              # CLI: documento → presentación didáctica
    ├── skills/                   # skills de la pipeline
    ├── hooks/                    # hooks/SOP para Pi, Opencode, Claude, etc.
    └── docs/                     # documentación del agente de la pipeline
```

Convenciones del layout:

- Un folder por tema de curso, con `prompts/` y `codigo/` dentro.
- Los directorios vacíos llevan `.gitkeep` para que git los trackee.
- `doc-to-slides-pipeline/` es autónomo: su documentación interna vive en
  `doc-to-slides-pipeline/docs/AGENTS.md` (placeholder por ahora); este
  archivo manda para el repo completo.
- `material/`, `docs/` u otras secciones nuevas se agregan al árbol de arriba
  al crearlas, nunca "deja pasar" una rama con layout desactualizado.

## Convenciones adicionales

- Idioma: español para commits, PRs y documentación.
- Branches: `tipo/corto-descripción` en kebab-case (`feat/ejemplos`).
- Contenido placeholder: marcarlo explícitamente con
  `PLACEHOLDER` / "pendiente" para que nadie asuma que está implementado.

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
2. `./doc-to-slides-pipeline/bin/pipeline stages` responde.
3. Layout descrito arriba = estructura real (`find . -type d`).
4. Nada de secrets, `.env` ni archivos generados (ver `.gitignore`).
