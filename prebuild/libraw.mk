prebuild-libraw:
	@mkdir -p $(PREBUILD_TMP) $(PREBUILD_DIR)
	@if [ ! -f $(PREBUILD_DIR)/lib/libraw.a ]; then \
		cd $(PREBUILD_TMP) && wget -q https://www.libraw.org/data/LibRaw-0.21.4.tar.gz && \
		tar -xf LibRaw-0.21.4.tar.gz && cd LibRaw-0.21.4 && CFLAGS='-Os -ffunction-sections -fdata-sections' CXXFLAGS='-Os -ffunction-sections -fdata-sections' ./configure --prefix=$(abspath $(PREBUILD_DIR)) --disable-openmp --disable-examples --disable-shared --enable-static && \
		make -j$$(nproc) && make install && \
		strip --strip-unneeded $(abspath $(PREBUILD_DIR))/lib/libraw.a && \
		true ; \
	fi
