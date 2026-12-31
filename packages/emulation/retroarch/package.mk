# SPDX-License-Identifier: GPL-2.0-or-later
# LibreELEC package recipe — experimental, not yet build-validated.

PKG_NAME="retroarch"
# Pin the exact source revision used by rk322x-retrobox's KMS/Lima patch.
# This is NOT the v1.22.2 release tag.
PKG_VERSION="787226644cca71125301c9d2154505720ffe530c"
PKG_SHA256="faac8d73ad203e1e3c1dacccc3503e90da76e8e5c06127869469dab70cf9516a"
PKG_LICENSE="GPLv3"
PKG_SITE="https://github.com/libretro/RetroArch"
PKG_URL="https://github.com/libretro/RetroArch/archive/${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain libdrm mesa freetype fontconfig alsa-lib systemd"
PKG_LONGDESC="Libretro frontend with native DRM/KMS and OpenGL ES video output."
PKG_TOOLCHAIN="configure"
PKG_PATCH_DIRS="patches"

# Lima on Mali-400 is used through GLES2. Keep the native KMS/GBM/EGL path;
# do not pull in a desktop display server or SDL video backend.
PKG_CONFIGURE_OPTS_TARGET="--prefix=/usr \
                           --sysconfdir=/etc \
                           --enable-kms \
                           --enable-opengles \
                           --enable-alsa \
                           --enable-udev \
                           --enable-freetype \
                           --enable-fontconfig \
                           --enable-neon \
                           --enable-floathard \
                           --disable-opengl \
                           --disable-opengl1 \
                           --disable-opengl-core \
                           --disable-vulkan \
                           --disable-x11 \
                           --disable-wayland \
                           --disable-sdl \
                           --disable-sdl2 \
                           --disable-sdl3 \
                           --disable-pulse \
                           --disable-pipewire \
                           --disable-jack \
                           --disable-oss \
                           --disable-audioio \
                           --disable-ffmpeg \
                           --disable-v4l2 \
                           --disable-discord \
                           --disable-qt \
                           --disable-mcp \
                           --disable-online-updater \
                           --disable-update-cores \
                           --disable-update-core-info \
                           --disable-update-assets"
