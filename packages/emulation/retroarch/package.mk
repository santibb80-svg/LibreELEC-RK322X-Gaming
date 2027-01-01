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
PKG_DEPENDS_TARGET="toolchain libdrm mesa freetype fontconfig alsa-lib systemd libretro-fceumm libretro-gambatte libretro-mgba libretro-pcsx-rearmed libretro-beetle-pce-fast libretro-blastem libretro-stella"
PKG_LONGDESC="Libretro frontend with native DRM/KMS and OpenGL ES video output."
PKG_TOOLCHAIN="configure"
PKG_PATCH_DIRS="patches"

# GitHub's source archive omits RetroArch's tracked qb helper directory.
# LibreELEC's default configure_target runs configure directly, so override
# that phase to restore the helpers immediately before invoking configure.
configure_target() {
  mkdir -p ${PKG_BUILD}/qb
  cp -a ${PKG_DIR}/sources/qb/. ${PKG_BUILD}/qb/
  test -s ${PKG_BUILD}/qb/qb.init.sh
  test -s ${PKG_BUILD}/qb/config.params.sh
  cd ${PKG_BUILD}
  # RetroArch qb configure does not accept LibreELEC's generic --sbindir option.
  retroarch_configure_opts="$(printf '%s\\n' "${TARGET_CONFIGURE_OPTS}" | sed -E 's/(^|[[:space:]])--sbindir=[^[:space:]]+//g')"
  ${PKG_CONFIGURE_SCRIPT} ${retroarch_configure_opts} ${PKG_CONFIGURE_OPTS_TARGET}
}

# Lima on Mali-400 is used through GLES2. Keep the native KMS/GBM/EGL path;
# do not pull in a desktop display server or SDL video backend.
PKG_CONFIGURE_OPTS_TARGET="--prefix=/usr \
                           --sysconfdir=/etc \
                           --enable-kms \
                           --enable-opengles \
                           --enable-alsa \
                           --enable-udev \
                           --enable-freetype \
                           --enable-neon \
                           --enable-floathard \
                           --disable-opengl \
                           --disable-opengl1 \
                           --disable-opengl_core \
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
                           --disable-online_updater \
                           --disable-update_cores \
                           --disable-update_core_info \
                           --disable-update_assets"

post_makeinstall_target() {
  mkdir -p ${INSTALL}/usr/share/retroarch ${INSTALL}/usr/lib/libretro
  cp ${PKG_DIR}/config/retroarch.cfg ${INSTALL}/usr/share/retroarch/retroarch.cfg

  # LibreELEC's standalone Libretro recipes populate SYSROOT_PREFIX for
  # Kodi game add-ons. Copy the selected shared cores into the final image
  # so the independent RetroArch frontend can load them.
  for core in \
    fceumm_libretro.so \
    gambatte_libretro.so \
    mgba_libretro.so \
    pcsx_rearmed_libretro.so \
    mednafen_pce_fast_libretro.so \
    blastem_libretro.so \
    stella_libretro.so
  do
    cp -P ${SYSROOT_PREFIX}/usr/lib/${core} ${INSTALL}/usr/lib/libretro/
  done
}
