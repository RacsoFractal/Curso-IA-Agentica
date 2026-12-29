# ==============================================================================
# Makefile — Curso-IA-Agentica
# ==============================================================================
# Uso rápido:
#   make                                   compila MAIN (y llama a tu hook)
#   make docs/material_apoyo/00_Template.tex          compila SOLO ese documento
#   make 00_Template.tex / make 00_Template   lo mismo por nombre corto
#   make all                               compila todos los documentos
#   make info_curso / make material_apoyo  compila una sola sección
#   make rawlog                            abre el .log crudo de MAIN en less
#   make estado                            consulta sólo el estado de los libros agregadores
#   make clean                             limpia los restos de MAIN
#   make clean-all                         limpia build/, products/ y reports/
#   make MAIN=docs/info_curso/3_Proyecto.tex <meta>  apunta a otro documento
#
# Hooks personales (archivo `local`, NO se versiona):
#   `local` en la raíz contiene el nombre de TU hook (p. ej. `fractal`). Si
#   existe, make lo llama después de cada compilación —también cuando falla—
#   para tus tareas personales (informe, notificación, visor). Cada quien
#   define su bloque de hook al final de este archivo y lo registra en HOOKS.
#   Sin `local`, solo corre el flujo compartido: .tex -> .pdf, ni informes ni
#   visores (eso es trabajo de cada hook).
# ==============================================================================

MAIN ?= docs/material_apoyo/00_Template.tex
# MAIN puede escribirse con o sin extensión .tex: si no la tiene, se agrega
ifeq ($(suffix $(MAIN)),)
	override MAIN := $(MAIN).tex
endif

# ------------------------------------------------------------------------------
# Nombres seguros
# ------------------------------------------------------------------------------
# Nada que venga de metas, archivos del árbol o variables de línea de comandos
# llega al shell ni a la sintaxis de make sin validar antes su nombre contra
# ^[A-Za-z0-9._/-]+$ (sin espacios, comillas, `;`, `%`, `$`, …). La validación
# es make puro, sin shell: _rm_ok elimina de la cadena cada carácter permitido;
# si queda algo sobrante, el nombre es inválido y make aborta con $(error).
OK_CHARS	:= a b c d e f g h i j k l m n o p q r s t u v w x y z \
               A B C D E F G H I J K L M N O P Q R S T U V W X Y Z \
               0 1 2 3 4 5 6 7 8 9 . _ / -
_rm_ok	= $(if $(2),$(call _rm_ok,$(subst $(firstword $(2)),,$(1)),$(wordlist 2,$(words $(2)),$(2))),$(1))
badname	= $(call _rm_ok,$(1),$(OK_CHARS))

LATEXMK	:= latexmk

BUILD					:= build
PRODUCTS			:= products
REPORTS				:= reports
# Sólo estos tres directorios (o su misma ruta con barra final, ./, …) pueden
# recibir el rm -rf de la limpieza: además del filtro de nombres seguros aquí,
# guard-clean verifica por realpath que el destino sea exactamente uno de ellos.
$(if $(call badname,$(BUILD)),$(error BUILD contiene caracteres no permitidos: '$(BUILD)'))
$(if $(call badname,$(PRODUCTS)),$(error PRODUCTS contiene caracteres no permitidos: '$(PRODUCTS)'))
$(if $(call badname,$(REPORTS)),$(error REPORTS contiene caracteres no permitidos: '$(REPORTS)'))
# -norc: ignora cualquier .latexmkrc (que se ejecutaría como Perl). Las
# comillas de -outdir van en la definición para que $(BUILD) nunca rompa el
# shell donde se use $(LATEXMK_FLAGS).
LATEXMK_FLAGS	:= -pdf -interaction=nonstopmode -file-line-error -norc -cd- -outdir='$(BUILD)'
# MAINSTEM es la ruta de MAIN sin su extensión .tex
MAINSTEM	:= $(patsubst %.tex,%,$(MAIN))
SUBMAKE	:= $(MAKE)

# El mismo documento tiene tres nombres derivados de su ruta de producto
# (ej. material_apoyo/00_Template, sin docs/ ni .tex):
#   PSTEM  = material_apoyo/00_Template	(docs/ eliminado)
#   bname  = material_apoyo.00_Template	(nombre en build/: la ruta
#            completa colapsada con puntos, para que dos documentos con el
#            mismo nombre base —p. ej. info_curso/00_Template.tex frente a
#            material_apoyo/00_Template.tex— no compartan auxiliares)
#   rname  = material_apoyo.00_Template	(nombre en reports/)
#   pstem  = PSTEM para cualquier otra fuente .tex (p. ej. $@ en un atajo)
PSTEM		:= $(patsubst docs/%,%,$(MAINSTEM))
bname		= $(subst /,.,$(1))
rname		= $(subst /,.,$(1))
pstem		= $(patsubst docs/%,%,$(patsubst %.tex,%,$(1)))

# ------------------------------------------------------------------------------
# Identidad local y hooks personales
# ------------------------------------------------------------------------------

LOCAL := $(strip $(shell cat local 2>/dev/null </dev/null))
HOOKS := fractal
ifneq ($(LOCAL),)
  # 'local' debe contener EXACTAMENTE un hook registrado: un solo token, sin
  # espacios, sin comodines (%), sin metacaracteres. El $(filter) simple
  # aceptaba 'fractal%' o dos palabras, que luego caían en texto de shell.
  ifneq ($(words $(LOCAL)),1)
    $(error 'local' debe contener exactamente un nombre de hook; dice: '$(LOCAL)')
  endif
  ifeq ($(filter $(HOOKS),$(LOCAL)),)
    $(error 'local' dice '$(LOCAL)', pero ese hook no está definido; hooks registrados: $(HOOKS))
  endif
endif
HOOK_DOC  ?= $(PSTEM)
HOOK_VIEW ?= $(if $(filter all info_curso material_apoyo,$(MAKECMDGOALS)),,1)
# HOOK_ONLY=view: solo abre el visor (sin informe ni notificación). Lo piden
# main y el atajo .tex cuando el documento ya estaba compilado.
HOOK_ONLY ?=

# ZATHURA_WIDTH: ancho del visor zathura en el hook fractal (visor de PDFs).
# 'auto' calcula el ancho a partir de la altura real del tile para que la
# página quepa entera; un número fija ese ancho en píxeles. El detalle vive en
# los scripts del hook ($HOME/.config/sh-scripts/…).
ZATHURA_WIDTH ?= auto

# HOOK_DOC, HOOK_VIEW y ZATHURA_WIDTH se interpolan en texto de shell dentro
# del hook: sólo se aceptan tokens simples [A-Za-z0-9._/-] (el vacío vale).
$(if $(call badname,$(HOOK_DOC)),$(error HOOK_DOC contiene caracteres no permitidos: '$(HOOK_DOC)'))
$(if $(call badname,$(HOOK_VIEW)),$(error HOOK_VIEW contiene caracteres no permitidos: '$(HOOK_VIEW)'))
$(if $(call badname,$(ZATHURA_WIDTH)),$(error ZATHURA_WIDTH contiene caracteres no permitidos: '$(ZATHURA_WIDTH)'))

SOURCES			:= $(wildcard docs/*/*.tex)
# Un nombre hostil en el árbol (una .tex de un PR malicioso) se rechaza en
# tiempo de parseo, antes de que llegue a ninguna meta, receta o .d.
$(foreach s,$(SOURCES),$(if $(call badname,$(s)),$(error nombre de archivo no seguro en el árbol: '$(s)'; usa sólo [A-Za-z0-9._/-])))
PSTEMS			:= $(patsubst docs/%,%,$(patsubst %.tex,%,$(SOURCES)))
PDFS				:= $(patsubst %,$(PRODUCTS)/%.pdf,$(PSTEMS))
# bname debe ser inyectivo: dos fuentes jamás pueden compartir nombre en build/
# (compartirían auxiliares, rawlog y clean). Con la sección plegada dentro no
# hay colisiones prácticas; la residual (nombres con puntos que colapsan igual)
# se detecta aquí y aborta.
BNAMES		:= $(foreach p,$(PSTEMS),$(call bname,$(p)))
BNAME_DUPES	:= $(strip $(foreach b,$(sort $(BNAMES)),$(if $(word 2,$(filter $(b),$(BNAMES))),$(b))))
$(if $(BNAME_DUPES),$(error dos documentos comparten nombre en build/: $(BNAME_DUPES); renombra uno de ellos))
# MAIN debe nombrar un documento real del repositorio: evita que una MAIN
# arbitraria escriba productos fuera de products/ o falle luego sin explicación.
$(if $(call badname,$(MAINSTEM)),$(error MAIN contiene caracteres no permitidos: '$(MAIN)'))
$(if $(filter $(PSTEM),$(PSTEMS)),,$(error MAIN no es un documento del repositorio: '$(MAIN)'; usa una ruta como docs/material_apoyo/00_Template.tex))
# Ficheros de apoyo del repositorio: configuración, bibliografía, código y media.
# safe_list descarta con aviso cualquier ruta cuyo nombre no pase el filtro:
# nunca se cuela como palabra del grafo ni como sintaxis de make. Los
# comodines de deps_comunes siguen activos incluso cuando ya existe un .d.
# Los .d complementan esas dependencias con lo que cada documento consumió
# de verdad (bibliografías incluidas).
safe_list	= $(foreach f,$(1),$(if $(call badname,$(f)),$(warning descartando dependencia con nombre no seguro: $(f)),$(f)))
deps_comunes	= $(call safe_list,$(wildcard config/*.tex bibliography/*.bib code/*) $(shell find media -type f </dev/null))

# Un "agregador" es un documento que integra otros con \subfile (p. ej.
# docs/material_apoyo/material-completo.tex). Por convención de nombres,
# TODO documento material-completo*.tex es un agregador: se descubre con
# $(wildcard), sin shell y sin leer el contenido —un \subfile en un comentario
# no lo disfraza y un nombre hostil no llega a ninguna parte—. Futuros
# agregadores siguiendo la convención se detectan solos. Son lentos de
# compilar, así que las secciones NO los incluyen: se compilan bajo demanda
# (su .tex como meta) o con `make all`.
AGGREGATORS	:= $(wildcard docs/*/material-completo*.tex)
AGG_PDFS		:= $(patsubst %,$(PRODUCTS)/%.pdf,$(foreach a,$(AGGREGATORS),$(call pstem,$(a))))

.DELETE_ON_ERROR:

# Dependencias generadas por compile_doc tras compilar (idénticos en espíritu a
# los .d de `gcc -MMD`): qué leyó realmente cada documento —\subfile, \input,
# imágenes, bibliografías…— destilado de build/<bname>.fls (lo que pdflatex
# abrió) y de build/<bname>.fdb_latexmk (lo que bibtex abrió: .bib y .bst, que
# el .fls nunca registra). Un agregador (p. ej.
# docs/material_apoyo/material-completo.tex) rastrea así sus partes y cada
# documento su preámbulo, sin configuración manual. Cada ruta pasa un filtro
# de nombres seguros ANTES de envolverse en $(wildcard …): una ruta con nombres
# hostiles se descarta con aviso y nunca llega cruda a la sintaxis de make.
# $(wildcard …) hace además que un archivo borrado desaparezca del grafo en
# vez de romper make con "No rule to make target".
-include $(wildcard $(BUILD)/*.d)

define compile_doc
	@mkdir -p '$(BUILD)' '$(@D)' '$(dir $(REPORTS)/$(call rname,$*).txt)'
	@status=0; \
	$(LATEXMK) $(LATEXMK_FLAGS) -jobname='$(call bname,$*)' '$<' || status=$$?; \
	if [ $$status -eq 0 ]; then \
		bn='$(BUILD)/$(call bname,$*)'; \
		cp -- "$$bn.pdf" '$@' || status=$$?; \
		deps=$$( { sed -n -e 's|^INPUT \./||p' -e 's|^INPUT ||p' "$$bn.fls"; \
			sed -n 's|^  "\([^"]*\)" [0-9].*|\1|p' "$$bn.fdb_latexmk" \
			| sed 's|^\./||' | grep -E '\.(bib|bst)$$'; } \
			| grep -E '^(docs|config|bibliography|media|code)/' | sort -u ); \
		unsafe=$$(printf '%s\n' "$$deps" | grep -vE '^[A-Za-z0-9._/-]+$$' | sed '/^$$/d' || true); \
		if [ -n "$$unsafe" ]; then \
			echo "aviso: dependencias descartadas por nombre no seguro ($$bn): $$unsafe" >&2; \
		fi; \
		printf '%s: %s\n' '$@' "$$(printf '%s\n' "$$deps" \
			| grep -E '^[A-Za-z0-9._/-]+$$' \
			| sed 's|.*|$$(wildcard &)|' | paste -sd' ')" \
			> "$$bn.d"; \
	fi; \
	$(if $(LOCAL),$(SUBMAKE) --no-print-directory '$(LOCAL)' 'HOOK_DOC=$*' 'HOOK_VIEW=$(HOOK_VIEW)',:) || true; \
	exit $$status
endef

$(PRODUCTS)/%.pdf: docs/%.tex $(deps_comunes)
	$(call compile_doc)

# El libro docs/material_apoyo/material-completo.tex integra la información
# del curso y sus documentos de apoyo con \subfile: sus dependencias las traza
# automáticamente el .d que genera la receta (p. ej.
# build/material_apoyo.material-completo.d), igual que para cualquier
# agregador futuro (material-completo*.tex).

# Atajos de meta: la meta puede ser la ruta del .tex, su nombre con extensión
# o su nombre a secas (make 00_Template.tex / make 00_Template /
# make 0_Temario). src_of resuelve la meta a su fuente: una ruta existente
# pasa tal cual; un nombre corto se busca entre $(SOURCES) por nombre EXACTO
# (sin adivinar prefijos). Si el nombre existe en dos secciones, exige la ruta
# —nunca elige al azar—. Si una meta no corresponde a ninguna fuente, sólo
# las que terminan en .tex reciben el diagnóstico específico de documento no
# compilable; una meta desconocida sin extensión conserva el diagnóstico de make.
src_of = $(if $(filter $(1),$(SOURCES)),$(1),\
           $(foreach s,$(SOURCES),$(if $(filter $(1) $(1).tex,$(notdir $(s))),$(s))))

# Toda meta debe ser un nombre simple y seguro: una meta con espacios o
# metacaracteres rompería las recetas en silencio.
$(foreach g,$(MAKECMDGOALS),$(if $(call badname,$(g)),$(error meta inválida: '$(g)'; sólo se aceptan nombres [A-Za-z0-9._/-])))
# Un .tex que no es documento del repositorio (p. ej. config/preamble.tex) se
# rechaza con un mensaje que explica el alcance, en vez de fallar luego con
# "No rule to make target 'products/config/preamble.pdf'".
$(foreach g,$(filter %.tex,$(MAKECMDGOALS)),$(if $(strip $(call src_of,$(g))),,$(error '$(g)' no es un documento compilable: sólo lo son las fuentes docs/<sección>/*.tex, p. ej. docs/material_apoyo/00_Template.tex)))
DOC_GOALS := $(foreach g,$(filter-out $(HOOKS),$(MAKECMDGOALS)),\
                $(if $(filter %.tex,$(call src_of,$(g))),$(g)))
$(foreach g,$(DOC_GOALS),$(if $(word 2,$(call src_of,$(g))),\
    $(error '$(g)' es ambiguo: $(strip $(call src_of,$(g))). Usa la ruta completa)))

ifneq ($(DOC_GOALS),)
.PHONY: $(DOC_GOALS)

# El submake evita la recursión
$(DOC_GOALS):
	@$(MAKE) --no-print-directory '$(PRODUCTS)/$(call pstem,$(call src_of,$@)).pdf'
	@$(if $(LOCAL),$(SUBMAKE) --no-print-directory '$(LOCAL)' 'HOOK_DOC=$(call pstem,$(call src_of,$@))' 'HOOK_VIEW=1' 'HOOK_ONLY=view',:) || true
endif

# ------------------------------------------------------------------------------
# Objetivos principales
# ------------------------------------------------------------------------------

.DEFAULT_GOAL := main

main: $(PRODUCTS)/$(PSTEM).pdf
	@$(if $(LOCAL),$(SUBMAKE) --no-print-directory '$(LOCAL)' 'HOOK_DOC=$(PSTEM)' 'HOOK_VIEW=1' 'HOOK_ONLY=view',:) || true

all: $(PDFS)

info_curso:     $(filter-out $(AGG_PDFS),$(filter $(PRODUCTS)/info_curso/%,$(PDFS)))
material_apoyo: $(filter-out $(AGG_PDFS),$(filter $(PRODUCTS)/material_apoyo/%,$(PDFS)))

# Sólo consulta los libros agregadores mediante make -q; no compila nada.
estado:
	@for pdf in $(AGG_PDFS); do \
		if $(MAKE) -q --no-print-directory "$$pdf"; then echo "al día:        $$pdf"; \
		else echo "desactualizado: $$pdf"; fi; \
	done

rawlog:
	@less '$(BUILD)/$(call bname,$(PSTEM)).log'

# ------------------------------------------------------------------------------
# Limpieza
# ------------------------------------------------------------------------------

clean: guard-clean
	rm -rf -- '$(BUILD)/$(call bname,$(PSTEM))'.* \
		'$(REPORTS)/$(call rname,$(PSTEM)).txt' \
		'$(PRODUCTS)/$(PSTEM).pdf'

clean-all: guard-clean
	rm -rf -- '$(BUILD)' '$(PRODUCTS)' '$(REPORTS)'

# Guardia de limpieza (allowlist): sólo se acepta lo que, tras normalizar
# (barra final, ./, .., //), resuelve por realpath a build/, products/ o
# reports/ DENTRO del repositorio. Todo lo demás —rutas absolutas, .., *,
# media, cualquier otro nombre— se rechaza con error claro y NADA se
# borra. Los valores ya pasaron el filtro de nombres seguros al arrancar, así
# que aquí no hay metacaracteres que escapar.
guard-clean:
	@root=$$(pwd -P); \
	for d in "$(BUILD)" "$(PRODUCTS)" "$(REPORTS)"; do \
		[ -n "$$d" ] || { echo "Ruta de limpieza vacía" >&2; exit 2; }; \
		rp=$$(realpath -m -- "$$d") || exit 2; \
		ok=""; \
		for n in build products reports; do [ "$$rp" = "$$root/$$n" ] && ok=1; done; \
		[ -n "$$ok" ] || { echo "Ruta inválida para limpiar: '$$d' (sólo se permite: build products reports)" >&2; exit 2; }; \
	done

# ------------------------------------------------------------------------------
# Hooks personales
# ------------------------------------------------------------------------------

fractal:
ifneq ($(HOOK_ONLY),view)
	@mkdir -p '$(dir $(REPORTS)/$(call rname,$(HOOK_DOC)).txt)'
	@'$(HOME)/.config/sh-scripts/latex-compile-notify.sh' \
		'$(BUILD)/$(call bname,$(HOOK_DOC)).log' '$(REPORTS)/$(call rname,$(HOOK_DOC)).txt' || true
endif
	@if [ -n "$(HOOK_VIEW)" ] && test -f '$(PRODUCTS)/$(HOOK_DOC).pdf'; then \
		pgrep -xa zathura | grep -q "$(notdir $(PRODUCTS)/$(HOOK_DOC).pdf)" \
		|| { setsid -f zathura '$(PRODUCTS)/$(HOOK_DOC).pdf' >/dev/null 2>&1; \
		     '$(HOME)/.config/sh-scripts/zathura-fit-width.sh' "$(ZATHURA_WIDTH)" \
		       '$(PRODUCTS)/$(HOOK_DOC).pdf' || true; }; \
	fi

.PHONY: main all info_curso material_apoyo estado rawlog clean clean-all guard-clean $(DOC_GOALS) $(HOOKS)
