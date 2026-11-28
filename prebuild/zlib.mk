prebuild-zlib:
	@mkdir -p $(PREBUILD_TMP) $(PREBUILD_DIR)
	@if [ ! -f $(PREBUILD_DIR)/lib/libz.a ]; then \
		cd $(PREBUILD_TMP) && wget -q https://github.com/madler/zlib/releases/download/v1.3.2/zlib-1.3.2.tar.xz && \
		tar -xf zlib-1.3.2.tar.xz && cd zlib-1.3.2 && CFLAGS='-Os -ffunction-sections -fdata-sections' ./configure --static --prefix=$(abspath $(PREBUILD_DIR)) && \
		make -j$$(nproc) && make install && \
		strip --strip-unneeded $(abspath $(PREBUILD_DIR))/lib/libz.a && \
		true ; \
	fi
