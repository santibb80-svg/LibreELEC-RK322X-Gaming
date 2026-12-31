# SPDX-License-Identifier: Zlib
# LibreELEC package recipe — minimal SDL2_mixer for EmulationStation.

PKG_NAME="sdl2_mixer"
PKG_VERSION="2.8.0"
PKG_SHA256="1146f00815c8ad22c3d48fbe31ae23dc5997936ebf30b4b3aeab6eab7ea1db3e"
PKG_LICENSE="Zlib"
PKG_SITE="https://www.libsdl.org/projects/SDL_mixer/"
PKG_URL="https://github.com/libsdl-org/SDL_mixer/archive/refs/tags/release-${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain sdl2"
PKG_LONGDESC="SDL2 audio mixer library with basic WAVE support."
PKG_TOOLCHAIN="cmake"

# Keep the library API available while avoiding extra codec dependencies.
# Background music codecs can be enabled later if the final UI requires them.
PKG_CMAKE_OPTS_TARGET="-DBUILD_SHARED_LIBS=ON \
                       -DSDL2MIXER_INSTALL=ON \
                       -DSDL2MIXER_SAMPLES=OFF \
                       -DSDL2MIXER_CMD=OFF \
                       -DSDL2MIXER_VENDORED=OFF \
                       -DSDL2MIXER_FLAC=OFF \
                       -DSDL2MIXER_GME=OFF \
                       -DSDL2MIXER_MOD=OFF \
                       -DSDL2MIXER_MP3=OFF \
                       -DSDL2MIXER_MIDI=OFF \
                       -DSDL2MIXER_OPUS=OFF \
                       -DSDL2MIXER_VORBIS=OFF \
                       -DSDL2MIXER_WAVE=ON \
                       -DSDL2MIXER_WAVPACK=OFF"
