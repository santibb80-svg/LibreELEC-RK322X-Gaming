# SPDX-License-Identifier: GPL-2.0-or-later
# LibreELEC package recipe — experimental, CI source-validated only.

PKG_NAME="sdl2"
PKG_VERSION="2.30.12"
PKG_SHA256="560da2e54dd8af933e35bd08fb1b6cf80d4f6938c67710fecf13b7e9bdd6c47e"
PKG_LICENSE="Zlib"
PKG_SITE="https://www.libsdl.org/"
PKG_URL="https://github.com/libsdl-org/SDL/archive/refs/tags/release-${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain libdrm mesa alsa-lib systemd"
PKG_LONGDESC="Simple DirectMedia Layer 2 with native DRM/KMS and OpenGL ES support."
PKG_TOOLCHAIN="cmake"

# EmulationStation needs SDL's GLES2 renderer and KMS/GBM backend.
# Disable desktop display servers and unused audio backends for this appliance.
PKG_CMAKE_OPTS_TARGET="-DSDL_SHARED=ON \
                       -DSDL_STATIC=OFF \
                       -DSDL_KMSDRM=ON \
                       -DSDL_KMSDRM_SHARED=OFF \
                       -DSDL_OPENGLES=ON \
                       -DSDL_OPENGL=OFF \
                       -DSDL_ALSA=ON \
                       -DSDL_LIBUDEV=ON \
                       -DSDL_HIDAPI=ON \
                       -DSDL_X11=OFF \
                       -DSDL_WAYLAND=OFF \
                       -DSDL_RPI=OFF \
                       -DSDL_VIVANTE=OFF \
                       -DSDL_PULSEAUDIO=OFF \
                       -DSDL_PIPEWIRE=OFF \
                       -DSDL_JACK=OFF \
                       -DSDL_ESD=OFF \
                       -DSDL_ARTS=OFF \
                       -DSDL_NAS=OFF \
                       -DSDL_SNDIO=OFF \
                       -DSDL_FUSIONSOUND=OFF \
                       -DSDL_LIBSAMPLERATE=OFF \
                       -DSDL_TEST=OFF \
                       -DSDL_INSTALL_TESTS=OFF"
