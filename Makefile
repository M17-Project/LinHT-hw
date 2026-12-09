.PHONY: all fab side-fab extra web clean

BOARD = linht-hw
SIDE_DIR = side-pcb

# Fabrication files: kicad-fab (kicad-builder image). It runs ERC, DRC, the BOM
# checks and the JLCPCB panel checks, and it puts the V-cuts of the panel into
# the outline Gerber (JLCPCB reads V-cuts only from the outline).
# Settings: kicad-fab.toml, panel.json.
# kicad-fab gives exit code 1 when a check fails; the files then contain
# DO-NOT-ORDER.txt.
KICAD_FAB ?= kicad-fab
FAB_OUT := build/fab

# Markdown processing
MARKDOWN_SRC := $(wildcard *.md)
MARKDOWN_HTML := $(patsubst %.md, build/%.html, $(MARKDOWN_SRC))
MARKDOWN_EXT  := tables fenced_code codehilite attr_list def_list admonition toc
MARKDOWN_ARGS := $(foreach e,$(MARKDOWN_EXT),-x $(e))

# Web page
TEMPLATE_SRC_DIR := present/template
TEMPLATE_BUILD_DIR := build
TEMPLATE_OUTPUT_DIR := build/web
TEMPLATE_RENDER_DIR := $(TEMPLATE_OUTPUT_DIR)/imgs
TEMPLATE_FAB_DIR := $(TEMPLATE_OUTPUT_DIR)/files

TEMPLATE_J2 := $(wildcard $(TEMPLATE_SRC_DIR)/*.html.j2)
TEMPLATE_JSON := $(wildcard $(TEMPLATE_SRC_DIR)/*.json)
COPIED_J2 := $(patsubst $(TEMPLATE_SRC_DIR)/%, $(TEMPLATE_BUILD_DIR)/%, $(TEMPLATE_J2))
COPIED_JSON := $(patsubst $(TEMPLATE_SRC_DIR)/%, $(TEMPLATE_BUILD_DIR)/%, $(TEMPLATE_JSON))
RENDERED_HTML := $(patsubst build/%.html.j2, build/web/%.html, $(COPIED_J2))

RENDER_ARGS := --preset follow_pcb_editor --background transparent --quality high -w 1440 -h 1080

STATIC_DIRS := $(shell find present/template -mindepth 1 -maxdepth 1 -type d)

# The web page renders the board itself (follow_pcb_editor preset): kicad-fab
# skips its board renders.
all: fab side-fab extra render web
	@if [ -e build/fab-failed ]; then echo "kicad-fab: a check failed (see build/fab/manifest.json): DO NOT ORDER"; exit 1; fi

fab:
	@rm -f build/fab-failed
	$(KICAD_FAB) build --skip render --out $(FAB_OUT) . || { mkdir -p build; touch build/fab-failed; }
	@mkdir -p $(TEMPLATE_FAB_DIR)
	cp $(FAB_OUT)/panel/$(BOARD)_panel_gerbers.zip $(TEMPLATE_FAB_DIR)/gerbers_jlcpcb.zip
	cp $(FAB_OUT)/panel/$(BOARD)_panel_pos_jlcpcb.csv $(FAB_OUT)/panel/$(BOARD)_panel_bom_jlcpcb.csv \
		$(FAB_OUT)/panel/$(BOARD)_panel.png \
		$(FAB_OUT)/fab/$(BOARD)_gerbers.zip $(FAB_OUT)/fab/$(BOARD)_pos_jlcpcb.csv \
		$(FAB_OUT)/bom/$(BOARD)_bom_jlcpcb.csv $(FAB_OUT)/bom/$(BOARD)_bom_mouser.csv \
		$(FAB_OUT)/bom/$(BOARD)_bom_alternates.csv $(FAB_OUT)/bom/$(BOARD)_bom_other.csv \
		$(FAB_OUT)/$(BOARD)_schematic.pdf $(FAB_OUT)/README.md $(FAB_OUT)/manifest.json \
		$(TEMPLATE_FAB_DIR)/
	cp $(FAB_OUT)/$(BOARD).step.xz $(TEMPLATE_FAB_DIR)/$(BOARD)_model.step.xz
	cp $(FAB_OUT)/$(BOARD)-*.zip $(TEMPLATE_FAB_DIR)/ 2>/dev/null || true
	@if [ -e $(FAB_OUT)/fab/DO-NOT-ORDER.txt ]; then cp $(FAB_OUT)/fab/DO-NOT-ORDER.txt $(TEMPLATE_FAB_DIR)/; fi

# Side buttons PCB: one bare board, no panel (no V-cuts). It stays on KiKit:
# its pads are on the board edge by design, which the kicad-fab DRC rejects.
side-fab: $(SIDE_DIR)/side-pcb.kicad_pcb
	@mkdir -p $(TEMPLATE_FAB_DIR)
	kikit fab jlcpcb --no-drc $< build/fab_side-pcb
	cp build/fab_side-pcb/gerbers.zip $(TEMPLATE_FAB_DIR)/side-pcb_gerbers.zip

# Files that kicad-fab does not make: the ASCII BOM and positions for the
# assembler, the black and white schematic, the VRML model for the web page.
extra: fab $(BOARD).kicad_sch $(BOARD).kicad_pcb
	@mkdir -p $(TEMPLATE_FAB_DIR)
	kicad-cli sch export pdf -b -n -o $(TEMPLATE_FAB_DIR)/$(BOARD)_schematic_bw.pdf $(BOARD).kicad_sch
	kicad-cli sch export bom $(BOARD).kicad_sch --fields "Reference,Value,Footprint,QUANTITY,PN,LCSC" --labels "Refs,Value,Footprint,Qty,PN,LCSC" --group-by "Value,Footprint,PN,LCSC" --field-delimiter "	" --string-delimiter "" --ref-delimiter " " -o $(TEMPLATE_FAB_DIR)/$(BOARD)_bom.txt
	kicad-cli pcb export pos $(BOARD).kicad_pcb --side both --format ascii --units mm -o $(TEMPLATE_FAB_DIR)/$(BOARD)_pos.txt
	kicad-cli pcb export vrml $(BOARD).kicad_pcb -o $(TEMPLATE_FAB_DIR)/$(BOARD)_model.vrml
	@gzip -c $(TEMPLATE_FAB_DIR)/$(BOARD)_model.vrml > $(TEMPLATE_FAB_DIR)/$(BOARD)_model.vrml.gz
	@xz -f $(TEMPLATE_FAB_DIR)/$(BOARD)_model.vrml

render: $(BOARD).kicad_pcb
	@mkdir -p $(TEMPLATE_RENDER_DIR)
	kicad-cli pcb render $(RENDER_ARGS) --side top -o $(TEMPLATE_RENDER_DIR)/$(BOARD)-front.png $^
	kicad-cli pcb render $(RENDER_ARGS) --side bottom -o $(TEMPLATE_RENDER_DIR)/$(BOARD)-back.png $^
	kicad-cli pcb render $(RENDER_ARGS) --side top --rotate "315,0,315" -o $(TEMPLATE_RENDER_DIR)/$(BOARD)-preview.png $^

web: $(MARKDOWN_HTML) $(COPIED_J2) $(COPIED_JSON) $(RENDERED_HTML) build/web/CHANGELOG.html

# Build the README for the website, linking to the rendered changelog.
build/README.html: README.md
	@mkdir -p build
	python3 -m markdown $(MARKDOWN_ARGS) $< \
		| sed 's/href="CHANGELOG\.md"/href="CHANGELOG.html"/' > $@

# Convert Markdown files to HTML using python-markdown.
build/%.html: %.md
	@mkdir -p build
	python3 -m markdown $(MARKDOWN_ARGS) $< > $@

# Publish the generated changelog with the website.
build/web/CHANGELOG.html: build/CHANGELOG.html
	@mkdir -p $(dir $@)
	cp $< $@

build/%.html.j2: present/template/%.html.j2
	@mkdir -p build
	@cp $< $@

build/%.json: present/template/%.json
	@cp $< $@

build/web/%.html: build/%.html.j2 build/%.json build/README.html
	@mkdir -p build/web
	@rsync -a $(STATIC_DIRS) build/web/
	JINJA2_PATH=build jinja2 --format=json -D datetime="$$(date '+%Y-%m-%d %H:%M UTC')" $< build/$*.json -o $@

clean:
	rm -rf build
