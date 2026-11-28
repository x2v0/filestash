all:
	make init
	make build

init:
	go get ./...
	go generate -x ./server/...

# ---- prebuild: собрать статические библиотеки в ./prebuild (Termux/Android) ----
PREFIX ?= /data/data/com.termux/files/usr
PREBUILD_DIR ?= prebuild

prebuild:
	mkdir -p $(PREBUILD_DIR)
	cp -v $(PREFIX)/lib/libz.a          $(PREBUILD_DIR)/ || true
	cp -v $(PREFIX)/lib/libpng.a        $(PREBUILD_DIR)/ || true
	cp -v $(PREFIX)/lib/libjpeg.a       $(PREBUILD_DIR)/ || true
	cp -v $(PREFIX)/lib/libgif.a        $(PREBUILD_DIR)/ || true
	cp -v $(PREFIX)/lib/libwebp.a       $(PREBUILD_DIR)/ || true
	cp -v $(PREFIX)/lib/libraw.a        $(PREBUILD_DIR)/ || true
	cp -v $(PREFIX)/aarch64-linux-android/lib/libc++_static.a $(PREBUILD_DIR)/ || true
	cp -v $(PREFIX)/aarch64-linux-android/lib/libc++abi.a    $(PREBUILD_DIR)/ || true
	@echo "Stripping static libraries..."
	@for f in $(PREBUILD_DIR)/*.a; do strip --strip-debug "$$f"; done

build: prebuild
	go build --tags "fts5" -o dist/filestash$(if $(filter windows,$(GOOS)),.exe) cmd/main.go
