# SPDX-License-Identifier: MIT
# LibreELEC package recipe — experimental, CI source-validated only.

PKG_NAME="emulationstation"
# Batocera's EmulationStation fork; pinned to an immutable commit.
PKG_VERSION="af8667cdcd22f62e54f6144b532b45c0a428ae75"
PKG_SHA256="971ca2586ce72b01f4d1c84bfc35da8766fb22f69057ec6ed0d6fd7da62e3ef0"
PKG_LICENSE="MIT"
PKG_SITE="https://github.com/batocera-linux/batocera-emulationstation"
PKG_URL="https://github.com/batocera-linux/batocera-emulationstation/archive/${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain sdl2 sdl2_mixer ffmpeg freetype curl rapidjson pugixml alsa-lib systemd"
PKG_LONGDESC="EmulationStation frontend using SDL2 KMSDRM and OpenGL ES 2."
PKG_TOOLCHAIN="cmake"

# GLES2 is the supported Lima path on Mali-400. No Kodi menu, desktop GL,
# PulseAudio, CEC or speech synthesis is enabled.
PKG_CMAKE_OPTS_TARGET="-DCMAKE_BUILD_TYPE=Release \
                       -DCMAKE_INSTALL_PREFIX=/usr \
                       -DGLES=OFF \
                       -DGLES2=ON \
                       -DGLES3=OFF \
                       -DGL=OFF \
                       -DCEC=OFF \
                       -DBCM=OFF \
                       -DBATOCERA=OFF \
                       -DRETROBAT=OFF \
                       -DDISABLE_KODI=ON \
                       -DENABLE_PULSE=OFF \
                       -DENABLE_TTS=OFF \
                       -DENABLE_FILEMANAGER=OFF \
                       -DRPI=OFF \
                       -DUSE_SYSTEM_PUGIXML=ON"
