prebuild-giflib:
	@mkdir -p $(PREBUILD_TMP) $(PREBUILD_DIR)
	@if [ ! -f $(PREBUILD_DIR)/lib/libgif.a ]; then \
		cd $(PREBUILD_TMP) && wget -q https://downloads.sourceforge.net/project/giflib/giflib-5.x/giflib-5.2.2.tar.gz && \
		tar -xf giflib-5.2.2.tar.gz && cd giflib-5.2.2 && \
		cc -Os -fPIC -ffunction-sections -fdata-sections -I. -c dgif_lib.c egif_lib.c gifalloc.c gif_err.c gif_font.c gif_hash.c openbsd-reallocarray.c && \
		ar rcs libgif.a dgif_lib.o egif_lib.o gifalloc.o gif_err.o gif_font.o gif_hash.o openbsd-reallocarray.o && \
		strip --strip-unneeded libgif.a && \
		true ; \
	fi
