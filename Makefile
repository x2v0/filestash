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
		end=$$(date +%s); echo "[build] elapsed: $$((end-start))s"

so: build
	cp dist/filestash android/app/src/main/jniLibs/arm64-v8a/libfilestash-server.so
	echo "[so] copied to jniLibs/arm64-v8a/libfilestash-server.so"

apk: so
	@echo "[apk] building via wta..."
	@start=$$(date +%s); \
	WTA_NO_APKTOOL=1 WTA_SKIP_MANIFEST=1 $$HOME/w2a/bin/wta build -c wta.yaml; \
	end=$$(date +%s); echo "[apk] elapsed: $$((end-start))s"
	echo "[apk] built: build/filestash.apk"

.PHONY: all init build so apk
