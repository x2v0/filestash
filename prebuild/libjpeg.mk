prebuild-libjpeg:
	@mkdir -p $(PREBUILD_TMP) $(PREBUILD_DIR)
	@if [ ! -f $(PREBUILD_DIR)/lib/libjpeg.a ]; then \
		cd $(PREBUILD_TMP) && wget -q https://github.com/libjpeg-turbo/libjpeg-turbo/releases/download/3.2.1/libjpeg-turbo-3.2.1.tar.gz && \
		tar -xf libjpeg-turbo-3.2.1.tar.gz && cd libjpeg-turbo-3.2.1 && mkdir -p build && cd build && \
		cmake .. -DCMAKE_INSTALL_PREFIX=$(abspath $(PREBUILD_DIR)) -DENABLE_SHARED=OFF -DENABLE_STATIC=ON -DWITH_JPEG8=1 -DCMAKE_BUILD_TYPE=MinSizeRel -DCMAKE_C_FLAGS="-ffunction-sections -fdata-sections" -DCMAKE_EXE_LINKER_FLAGS="-Wl,--gc-sections" && \
		make -j$$(nproc) && make install && \
		strip --strip-unneeded $(abspath $(PREBUILD_DIR))/lib/libjpeg.a && \
		true ; \
	fi
