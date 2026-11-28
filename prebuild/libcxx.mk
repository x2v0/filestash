prebuild-libcxx:
	@mkdir -p $(PREBUILD_DIR)/lib
	@cp -v $(PREFIX)/aarch64-linux-android/lib/libc++_static.a $(PREBUILD_DIR)/lib/ || true
	@cp -v $(PREFIX)/aarch64-linux-android/lib/libc++abi.a $(PREBUILD_DIR)/lib/ || true
	@strip --strip-unneeded $(PREBUILD_DIR)/lib/libc++_static.a $(PREBUILD_DIR)/lib/libc++abi.a || true
