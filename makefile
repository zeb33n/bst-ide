CSRCS := $(shell find ./ -name "*.c")
BSTDIR ?=

all: build

install: build
	sudo cp bstide /usr/bin/.

build: $(CSRCS)
	gcc -O3 -ldag_viewer -lraylib -lyaml $(CSRCS) -o bstide

build-static: $(CSRCS)
	gcc -O3 -Iinclude -lgvc -lcdt -lcgraph -lyaml -lm -lX11 $(CSRCS) deps/libdag_viewer.a deps/libraylib.a -o bstide

debug: $(CSRCS)
	gcc -g -ldag_viewer -lraylib -lyaml $(CSRCS) -o bstide

appimage: appdir
	appimagetool BinaryBSTide.AppDir bstide.AppImage
	chmod +x bstide.AppImage

appdir: build
	bash scripts/appimage.sh
	
clean:
	rm bstide
	rm -rf BinaryBSTide.AppDir
	rm bstide.AppImage
