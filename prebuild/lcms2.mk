prebuild-lcms2:
	@mkdir -p $(PREBUILD_TMP) $(PREBUILD_DIR)
	@if [ ! -f $(PREBUILD_DIR)/lib/liblcms2.a ]; then \
		cd $(PREBUILD_TMP) && wget -q https://github.com/mm2/Little-CMS/releases/download/lcms2.16/lcms2-2.16.tar.gz && \
		tar -xf lcms2-2.16.tar.gz && cd lcms2-2.16 && ./configure --prefix=$(abspath $(PREBUILD_DIR)) --disable-shared --enable-static CFLAGS='-Os -ffunction-sections -fdata-sections' && \
		make -j$$(nproc) && make install && \
		strip --strip-unneeded $(abspath $(PREBUILD_DIR))/lib/liblcms2.a && \
		true ; \
	fi
