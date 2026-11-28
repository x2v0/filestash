prebuild-libwebp:
	@mkdir -p $(PREBUILD_TMP) $(PREBUILD_DIR)
	@if [ ! -f $(PREBUILD_DIR)/lib/libwebp.a ]; then \
		cd $(PREBUILD_TMP) && wget -q https://github.com/webmproject/libwebp/archive/refs/tags/v1.6.0.tar.gz && \
		tar -xf v1.6.0.tar.gz && cd libwebp-1.6.0 && \
		python3 $(abspath $(CURDIR))/prebuild/patch-libwebp-cpufeatures.py CMakeLists.txt && \
		mkdir -p build && cd build && \
		cmake .. -DBUILD_SHARED_LIBS=OFF -DWEBP_BUILD_VWEBP=OFF -DWEBP_BUILD_CWEBP=OFF -DWEBP_BUILD_DWEBP=OFF -DCMAKE_INSTALL_PREFIX=$(abspath $(PREBUILD_DIR)) -DCMAKE_BUILD_TYPE=MinSizeRel -DCMAKE_C_FLAGS="-ffunction-sections -fdata-sections" -DCMAKE_EXE_LINKER_FLAGS="-Wl,--gc-sections" && \
		make -j$$(nproc) && make install && \
		strip --strip-unneeded $(abspath $(PREBUILD_DIR))/lib/libwebp.a && \
		true ; \
	fi
