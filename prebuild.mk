PREBUILD_DIR ?= prebuild
PREBUILD_TMP ?= $(PREBUILD_DIR)/tmp
PREFIX ?= /data/data/com.termux/files/usr

prebuild: prebuild-zlib prebuild-libpng prebuild-libjpeg prebuild-giflib prebuild-libwebp prebuild-libraw prebuild-lcms2 prebuild-libcxx strip-prebuild clean-prebuild-extras
	@echo "[prebuild] All static libraries are ready."

include prebuild/*.mk

strip-prebuild:
	@echo "Stripping libc++ (--strip-all)..."
	@if [ -f $(PREBUILD_DIR)/lib/libc++_static.a ]; then strip --strip-all $(PREBUILD_DIR)/lib/libc++_static.a $(PREBUILD_DIR)/lib/libc++abi.a; fi
	@echo "Stripping all static libraries (--strip-unneeded)..."
	@find $(PREBUILD_DIR)/lib -type f -name '*.a' ! -name 'libc++_static.a' ! -name 'libc++abi.a' -exec strip --strip-unneeded {} \;

clean-prebuild-extras:
	@echo "[prebuild] Removing non-library artifacts (tmp, bin, share, lib/cmake, lib/pkgconfig)..."
	@rm -rf $(PREBUILD_TMP) $(PREBUILD_DIR)/bin $(PREBUILD_DIR)/share $(PREBUILD_DIR)/lib/cmake $(PREBUILD_DIR)/lib/pkgconfig $(PREBUILD_DIR)/lib/libpng
	@find $(PREBUILD_DIR) -name '*.la' -delete

clean-prebuild:
	rm -rf $(PREBUILD_TMP) $(PREBUILD_DIR)/*.a

.PHONY: prebuild clean-prebuild
