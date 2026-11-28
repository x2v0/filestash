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

## Образец упаковки (утверждено)

Собираем Filestash.apk по аналогии с `mtapi` + `w2a`:

- **mtapi** (https://github.com/x2v0/mtapi) — Go-сервер на `127.0.0.1:7788` внутри APK + WebView UI. Структура: `android/app/src/main/jniLibs/arm64-v8a/libmtapi-server.so`, `MainActivity.java` (`requestAllPermissions` + WebView + JS-interface), `Makefile` (`so`/`apk`/`install`/`clean`).
- **w2a** (https://github.com/x2v0/w2a) — Go CLI-сборщик WebView-оболочек (`bin/wta`), патчит манифест, вливает HTML, подписывает APK.
- **Filestash** повторяет схему mtapi: Go-бинарник → `libfilestash-server.so`, WebView на `http://127.0.0.1:<port>`, `MainActivity` с `exec` и `Foreground Service`, сборка APK через `w2a`/`wta`.

### Структура Filestash-APK (план, по образцу mtapi)

```
filestash/
├── Makefile                         # so / apk / install / clean
├── android/app/src/main/
│   ├── AndroidManifest.xml          # permissions + activity
│   ├── java/.../MainActivity.java   # exec .so + WebView + Foreground Service
│   ├── jniLibs/arm64-v8a/
│   │   └── libfilestash-server.so   # Go-бинарник (tracked)
│   └── res/
├── prebuild/                        # статические .a (zlib, png, jpeg, ...)
├── cmd/                             # Go-исходники Filestash
└── dist/filestash                   # собранный бинарник (до копирования в .so)
```

### Отличия от mtapi

- mtapi — это *API-bridge* (REST-эндпоинты), Filestash — *файловый менеджер* (WebView + UI на `http://127.0.0.1:8334/admin`).
- Порт: у mtapi `7788`, у Filestash `8334` (уже работает и проверен на скрине).
- Permissions: у mtapi 18+ dangerous, у Filestash — минимум (нужен только `INTERNET` + `FOREGROUND_SERVICE` + `POST_NOTIFICATIONS` для уведомления сервиса).
- Keystore: `~/.config/w2a/keystore.p12` (общий с w2a) — переиспользуем, не создаём новый.

### Порядок работ (по GOALS)

1. [x] prebuild статических библиотек
2. [x] Go-бинарник Filestash (`CGO_ENABLED=1 GOOS=android GOARCH=arm64`, static, без UPX)
3. [ ] `MainActivity.java` + `AndroidManifest.xml` + `Foreground Service` (по образцу mtapi)
4. [ ] Копирование `dist/filestash` → `jniLibs/arm64-v8a/libfilestash-server.so`
5. [ ] Сборка APK через `w2a`/`wta` (или напрямую `aapt2` + `d8` + `apksigner`)
6. [ ] Минимизация APK: `strip`, `zipalign`, minify resources
7. [ ] Установка + запуск: `make install`, проверка WebView на `127.0.0.1:8334/admin`

## [x] Упаковка в APK (по образцу mtapi + w2a) — закрыто

- [x] `MainActivity.java` — `exec` из `nativeLibraryDir`, WebView на `127.0.0.1:8334/admin`
- [x] `AndroidManifest.xml` — `extractNativeLibs="true"`, `INTERNET`, `FOREGROUND_SERVICE`
- [x] `jniLibs/arm64-v8a/libfilestash-server.so` — Go-бинарник (69 MB, до сжатия в zip — 22 MB APK)
- [x] `wta.yaml` — `type: custom`, `custom.sources/jniLibs/manifest`, `app.package: dev.filestash`
- [x] `Makefile` — цели `so` (копирование в jniLibs) и `apk` (сборка через wta)
- [x] Фикс `WTA_SKIP_MANIFEST=1` в `w2a/internal/build/common.go` (коммит `f9e3a7a`)
- [x] APK собран: `build/filestash.apk` (22 MB), установлен, WebView работает

### Решённые проблемы

- **UPX удалён** (`Makefile`): UPX-бинарник падал при `exec` в Android
- **`Permission denied` при `exec` из `getFilesDir()`** — Android 10+ блокирует exec; фикс: `exec` из `nativeLibraryDir` + `extractNativeLibs="true"`
- **Битый `AndroidManifest.xml`** после in-place патча `SetPackageInPlace` (`dev.filestash` длиннее `com.webtoapp`) — фикс: `WTA_SKIP_MANIFEST=1` + `if !skipManifest` в `applyCommon`
