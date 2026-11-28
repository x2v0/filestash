# GOALS

Цели проекта сборки Filestash.apk (WebView + встроенный Go-сервер, по образцу mtapi).

## [x] Сборка статических библиотек в prebuild

- zlib, libpng, libjpeg-turbo, giflib, libwebp, libraw, lcms2, libc++
- Патч libwebp: `if(ANDROID)` -> `if(FALSE)` (Termux не NDK, NEON гарантирован)
- Результат: `[prebuild] All static libraries are ready.`

## [ ] Сборка Go-бинарника Filestash (static, CGO_ENABLED=1)

- `CGO_ENABLED=1 GOOS=android GOARCH=arm64`
- `-linkmode external -extldflags "-static"`
- Линковка с `.a` из `prebuild/`

## [ ] Минимизация размеров всех бинарников и конечной APK

- `strip` для всех статических библиотек и Go-бинарника
- Флаги компиляции: `-Os` / `-s -w` (Go), `-ffunction-sections -fdata-sections` + `--gc-sections`
- `zipalign` + минификация ресурсов в APK
- Цель: минимально возможный размер `.so` и `.apk` без потери функционала

## [ ] Упаковка в APK (по образцу mtapi)

- Go-бинарник переименовать в `libfilestash-server.so`, положить в `jniLibs/arm64-v8a/`
- `MainActivity`: `exec` бинарника + WebView на `http://127.0.0.1:<port>`
- Foreground Service, чтобы сервер не убивался в фоне

### [ ] Минимизация dist/filestash (сейчас 70M)

- `strip --strip-all` на `.a` не уменьшает бинарник (Go-линкер тянет `.o` целиком)
- Варианты: UPX (`--best --lzma`), убрать `libraw`, `-tags` без `fts5`
- Цель: < 30M без потери функционала

### [x] Минимизация dist/filestash

- До UPX: 70M (`.text` 19M + `.rodata` 23M + `.data.rel.ro` 5.5M + `.eh_frame` 226K)
- UPX `--best --lzma`: **70M → 14M** (20%, 5x сжатие)
- UPX-шаг добавлен в `Makefile` после `strip --strip-all`
- При запуске UPX-бинарник распаковывается в память (~1–2 сек, ~70M RAM на старте)
