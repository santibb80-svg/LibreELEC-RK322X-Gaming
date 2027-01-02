#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 /path/to/LibreELEC.tv checkout" >&2
  exit 2
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM_ROOT="$(cd "$1" && pwd)"
EXPECTED_UPSTREAM="2625dcb2dd16af742c351d1c2d36e32e9e3bcd66"
ACTUAL_UPSTREAM="$(git -C "$UPSTREAM_ROOT" rev-parse HEAD)"

if [[ "$ACTUAL_UPSTREAM" != "$EXPECTED_UPSTREAM" ]]; then
  echo "Unexpected LibreELEC source revision: $ACTUAL_UPSTREAM" >&2
  echo "Expected: $EXPECTED_UPSTREAM" >&2
  exit 1
fi

install -d \
  "$UPSTREAM_ROOT/packages/graphics" \
  "$UPSTREAM_ROOT/packages/audio" \
  "$UPSTREAM_ROOT/packages/emulation"

cp -a "$ROOT/packages/graphics/sdl2" "$UPSTREAM_ROOT/packages/graphics/"
cp -a "$ROOT/packages/audio/sdl2_mixer" "$UPSTREAM_ROOT/packages/audio/"
cp -a "$ROOT/packages/emulation/retroarch" "$UPSTREAM_ROOT/packages/emulation/"
cp -a "$ROOT/packages/emulation/emulationstation" "$UPSTREAM_ROOT/packages/emulation/"

git -C "$UPSTREAM_ROOT" apply --check "$ROOT/patches/0001-rk322x-emulationstation-mediacenter.patch"
git -C "$UPSTREAM_ROOT" apply "$ROOT/patches/0001-rk322x-emulationstation-mediacenter.patch"

python3 - "$UPSTREAM_ROOT/packages/devel/gettext/package.mk" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
content = path.read_text()
old = 'PKG_URL="https://ftp.gnu.org/pub/gnu/gettext/${PKG_NAME}-${PKG_VERSION}.tar.xz"'
new = 'PKG_URL="https://mirror.freedif.org/GNU/gettext/${PKG_NAME}-${PKG_VERSION}.tar.xz"'
if content.count(old) != 1:
    raise SystemExit("Expected exactly one original gettext source URL")
path.write_text(content.replace(old, new))
PY

python3 - "$UPSTREAM_ROOT/packages/x11/util/util-macros/package.mk" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
content = path.read_text()
old = 'PKG_URL="https://xorg.freedesktop.org/archive/individual/util/${PKG_NAME}-${PKG_VERSION}.tar.xz"'
new = 'PKG_URL="https://mirror.transip.net/xorg/individual/util/${PKG_NAME}-${PKG_VERSION}.tar.xz"'
if content.count(old) != 1:
    raise SystemExit("Expected exactly one original util-macros source URL")
path.write_text(content.replace(old, new))
PY

python3 - "$UPSTREAM_ROOT/packages/sysutils/keyutils/package.mk" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
content = path.read_text()
old = 'PKG_URL="https://git.kernel.org/pub/scm/linux/kernel/git/dhowells/keyutils.git/snapshot/${PKG_NAME}-${PKG_VERSION}.tar.gz"'
new = 'PKG_URL="https://archive.ubuntu.com/ubuntu/pool/main/k/keyutils/keyutils_1.6.3.orig.tar.gz"'
if content.count(old) != 1:
    raise SystemExit("Expected exactly one original keyutils source URL")
path.write_text(content.replace(old, new))
PY

python3 - "$UPSTREAM_ROOT/packages/compress/zlib/package.mk" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
content = path.read_text()
old = 'PKG_URL="https://zlib.net/fossils/${PKG_NAME}-${PKG_VERSION}.tar.gz"'
new = 'PKG_URL="https://gstreamer.freedesktop.org/src/mirror/zlib/${PKG_NAME}-${PKG_VERSION}.tar.gz"'
if content.count(old) != 1:
    raise SystemExit("Expected exactly one original zlib source URL")
path.write_text(content.replace(old, new))
PY


python3 - "$UPSTREAM_ROOT/packages/compress/pigz/package.mk" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
content = path.read_text()
old = 'PKG_URL="https://zlib.net/pigz/pigz-${PKG_VERSION}.tar.gz"'
new = 'PKG_URL="https://fossies.org/linux/privat/pigz-${PKG_VERSION}.tar.gz"'
if content.count(old) != 1:
    raise SystemExit("Expected exactly one original pigz source URL")
path.write_text(content.replace(old, new))
PY

python3 - "$UPSTREAM_ROOT/packages/devel/ncurses/package.mk" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
content = path.read_text()
old = 'PKG_URL="http://invisible-mirror.net/archives/ncurses/ncurses-${PKG_VERSION}.tar.gz"'
new = 'PKG_URL="https://deb.debian.org/debian/pool/main/n/ncurses/ncurses_6.4.orig.tar.gz"'
if content.count(old) != 1:
    raise SystemExit("Expected exactly one original ncurses source URL")
path.write_text(content.replace(old, new))
PY

python3 - "$UPSTREAM_ROOT/packages/tools/u-boot/package.mk" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
content = path.read_text()
old = 'PKG_URL="https://ftp.denx.de/pub/u-boot/${PKG_NAME}-${PKG_VERSION}.tar.bz2"'
new = 'PKG_URL="https://ftp-osl.osuosl.org/pub/u-boot/${PKG_NAME}-${PKG_VERSION}.tar.bz2"'
if content.count(old) != 1:
    raise SystemExit("Expected exactly one original U-Boot source URL")
path.write_text(content.replace(old, new))
PY

python3 - "$UPSTREAM_ROOT/packages/tools/nano/package.mk" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
content = path.read_text()
old = 'PKG_URL="https://www.nano-editor.org/dist/v${PKG_VERSION%%.*}/${PKG_NAME}-${PKG_VERSION}.tar.xz"'
new = 'PKG_URL="https://deb.debian.org/debian/pool/main/n/nano/nano_${PKG_VERSION}.orig.tar.xz"'
if content.count(old) != 1:
    raise SystemExit("Expected exactly one original Nano source URL")
path.write_text(content.replace(old, new))
PY

curl --fail --location --retry 3 --retry-all-errors \
  https://deb.debian.org/debian/pool/main/n/nano/nano_7.2.orig.tar.xz \
  --output /tmp/nano-7.2.tar.xz
echo "86f3442768bd2873cec693f83cdf80b4b444ad3cc14760b74361474fc87a4526  /tmp/nano-7.2.tar.xz" | sha256sum --check
xz -t /tmp/nano-7.2.tar.xz
grep -Fq 'https://deb.debian.org/debian/pool/main/n/nano/nano_${PKG_VERSION}.orig.tar.xz' "$UPSTREAM_ROOT/packages/tools/nano/package.mk"

grep -Fq -- '--(sbindir|libdir|libexecdir)=' "$ROOT/packages/emulation/retroarch/package.mk"
grep -Fq 'MEDIACENTER="emulationstation"' "$UPSTREAM_ROOT/projects/Rockchip/devices/RK322X/options"
test -f "$UPSTREAM_ROOT/packages/graphics/sdl2/package.mk"
test -f "$UPSTREAM_ROOT/packages/audio/sdl2_mixer/package.mk"
test -f "$UPSTREAM_ROOT/packages/emulation/retroarch/package.mk"
test -f "$UPSTREAM_ROOT/packages/emulation/emulationstation/package.mk"

for core in \
  libretro-fceumm \
  libretro-gambatte \
  libretro-mgba \
  libretro-pcsx-rearmed \
  libretro-beetle-pce-fast \
  libretro-blastem \
  libretro-stella
do
  test -f "$UPSTREAM_ROOT/packages/emulation/$core/package.mk"
done

grep -Fq 'https://ftp-osl.osuosl.org/pub/u-boot/${PKG_NAME}-${PKG_VERSION}.tar.bz2' "$UPSTREAM_ROOT/packages/tools/u-boot/package.mk"
echo "Gaming stack overlay and verified U-Boot mirror applied to LibreELEC $ACTUAL_UPSTREAM"
