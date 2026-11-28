prebuild-libpng:
	@mkdir -p $(PREBUILD_TMP) $(PREBUILD_DIR)
	@if [ ! -f $(PREBUILD_DIR)/lib/libpng.a ]; then \
		cd $(PREBUILD_TMP) && wget -q https://download.sourceforge.net/libpng/libpng-1.6.59.tar.gz && \
		tar -xf libpng-1.6.59.tar.gz && cd libpng-1.6.59 && mkdir -p build && cd build && \
		cmake .. -DCMAKE_INSTALL_PREFIX=$(abspath $(PREBUILD_DIR)) -DPNG_SHARED=OFF -DPNG_STATIC=ON -DPNG_TESTS=OFF -DCMAKE_BUILD_TYPE=MinSizeRel -DCMAKE_C_FLAGS="-ffunction-sections -fdata-sections" -DCMAKE_EXE_LINKER_FLAGS="-Wl,--gc-sections" && \
		make -j$$(nproc) && make install && \
		strip --strip-unneeded $(abspath $(PREBUILD_DIR))/lib/libpng.a && \
		true ; \
	fi
