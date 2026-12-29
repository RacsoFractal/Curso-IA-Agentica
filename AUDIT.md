# AUDIT.md — descubrimientos de auditoría, decisiones y estatus de su resolución

**Cómo usar este archivo.** Una sección por ítem, con la misma numeración que en la revisión en conversación.
Cada sección guarda el PROBLEMA encontrado por el auditor, la RESPUESTA DEL USUARIO, la DECISIÓN
y el ESTATUS. El texto del problema y de la respuesta es el registro: no se debe reescribir;
solo cambia el ESTATUS. Las sesiones futuras deben leer primero este archivo y trabajar los ítems
con estatus PENDIENTE según las líneas del «Plan de ejecución de la sesión (ítems con estatus PENDIENTE)».

Leyenda de estatus:
- `PENDIENTE` — a ser arreglado en esta sesión de trabajo (incluyendo el plan de implementación)
- `HECHO` — implementado y verificado en esta sesión de trabajo (ver «Registro de sesión»)
- `SIGUIENTE TURNO` — programado para el siguiente turno, pequeño
- `REGISTRADO` — aplazado deliberadamente; plan registrado aquí para ser ejecutado después
- `CERRADO` — decisión tomada; nada que implementar
- `DESCARTADO` — descartado por el usuario, o ya resuelto por el estado del repositorio

---

## Estatus del checklist

| # | Ítem | Estatus |
|---|------|---------|
| 1 | EJEMPLO | PENDIENTE |

---

## Plan de ejecución de la sesión (ítems con estatus PENDIENTE)

- Línea A — `rol del subagente asignado` (**intención/alcance/aclaraciones**): #ítems involucrados
Instrucciones

---

## Ítems

### #1 — EJEMPLO / Placeholder para ejemplificar el uso `[PENDIENTE]`

**PROBLEMA (auditoría: auditoría donde se encontró el problema).** Descripción del problema.
Este ítem es meramente un ejemplo, el placeholder de ejemplo para enseñar cómo se debe de utilizar
este archivo. Este no es el verdadero ítem 1 del documento de auditoría y deberá ser reemplazado con ítems reales que se presenten con la primera auditoría, a partir de ahí, las siguientes funcionarán tomando como
ejemplo lo que ya existe.

**Respuesta del usuario.** La respuesta directa del usuario cuando se le presentó en conversación
el ítem de la auditoría.

**Decisión.** PENDIENTE — justificación del estatus del ítem según la consideración de gravedad y respuesta
del usuario.
Notas para el registro: cualquier información relevante de conservar que no entre en ningún otro lugar del ítem.

**Plan para cuando se retome.**
1. Numeración detallada para que se retome.
2. El ítem en una sesión próxima.
3. De manera exitosa.

---

## Registro de sesión (2026-12-28) — migración del flujo LaTeX

**Punto 1 — compilación y verificación.** Cerrado por el líder.
`make LOCAL= all` compiló los seis documentos desde limpio, sin errores ni
citas o referencias indefinidas en los registros finales.
`make clean-all BUILD=../` rechazó la ruta sin borrar archivos.
Con `local`, `make` generó el informe y abrió Zathura.

**Revisión del punto 1.** La revisión funcional no encontró bloqueantes.
La auditoría de seguridad independiente no se completó y el líder decidió
no retomarla.

**Punto 2 — exclusiones, estructura y documentación.** Cerrado por el líder.
Se añadieron las reglas `/build/`, `/products/`, `/reports/` y `/local` a
`.gitignore`. Se actualizó `AGENTS.md` para reflejar las dos secciones de
`docs/`, se documentó la compilación en `README.md`, se creó `NOTICE` y se
corrigió una referencia al nombre anterior del agregador en un comentario
de `00_Template.tex`.

**Verificación del punto 2.** `git check-ignore` confirmó las cuatro
exclusiones y el barrido de rutas antiguas no encontró coincidencias.

---

## Decisiones tomadas (última fecha registrada 2026-MM-DD)

1. #1 hacer el ítem de ejemplo — se reemplazará en el primer uso real. Decidido.

**Resuelto 2027-MM-DD:** decisiones críticas para el registro, tomadas en la última sesión, punto donde
retomar.

---

## Especificaciones registradas

### Algo registrado (#1 + #1, para ser hecho después)

Descripción de la especificación.
