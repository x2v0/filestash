all:
	make init
	make build

init:
	go get ./...
	go generate -x ./server/...

include prebuild.mk

build: prebuild
	@echo "[build] go build + strip..."
	@start=$$(date +%s); \
		CGO_LDFLAGS_ALLOW="-l:lib.*\\.a" \
		CGO_CFLAGS="-Os -ffunction-sections -fdata-sections -I$(CURDIR)/prebuild/include" \
		CGO_LDFLAGS="-L$(CURDIR)/prebuild/lib -L$(CURDIR)/prebuild -Wl,--gc-sections -Wl,--as-needed" \
		go build -trimpath -ldflags="-s -w" --tags "fts5" -o dist/filestash$(if $(filter windows,$(GOOS)),.exe) cmd/main.go && \
		strip --strip-all dist/filestash$(if $(filter windows,$(GOOS)),.exe); \
		upx --best --lzma dist/filestash$(if $(filter windows,$(GOOS)),.exe) || true; \
		end=$$(date +%s); echo "[build] elapsed: $$((end-start))s"
