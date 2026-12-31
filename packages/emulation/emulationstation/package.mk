# SPDX-License-Identifier: MIT
# LibreELEC package recipe — experimental, CI source-validated only.

PKG_NAME="emulationstation"
# Batocera's EmulationStation fork; pinned to an immutable commit.
PKG_VERSION="af8667cdcd22f62e54f6144b532b45c0a428ae75"
PKG_SHA256="971ca2586ce72b01f4d1c84bfc35da8766fb22f69057ec6ed0d6fd7da62e3ef0"
PKG_LICENSE="MIT"
PKG_SITE="https://github.com/batocera-linux/batocera-emulationstation"
PKG_URL="https://github.com/batocera-linux/batocera-emulationstation/archive/${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain sdl2 sdl2_mixer ffmpeg freetype curl rapidjson pugixml alsa-lib systemd retroarch"
PKG_LONGDESC="EmulationStation frontend using SDL2 KMSDRM and OpenGL ES 2."
PKG_TOOLCHAIN="cmake"
PKG_PATCH_DIRS="patches"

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

post_makeinstall_target() {
  mkdir -p ${INSTALL}/usr/share/emulationstation ${INSTALL}/etc/emulationstation ${INSTALL}/usr/lib/systemd/system
  cp -PR ${PKG_BUILD}/resources ${INSTALL}/usr/share/emulationstation/
  cp ${PKG_DIR}/config/es_settings.cfg ${INSTALL}/usr/share/emulationstation/es_settings.cfg
  cp ${PKG_DIR}/config/es_systems.cfg ${INSTALL}/etc/emulationstation/es_systems.cfg
  cp ${PKG_DIR}/system.d/emulationstation.service ${INSTALL}/usr/lib/systemd/system/emulationstation.service
}

post_install() {
  enable_service emulationstation.service
}
