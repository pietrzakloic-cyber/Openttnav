#!/usr/bin/env bash
# Downloads the free OpenTTD base sets into the given folder:
#   OpenGFX (graphics, GPL v2), OpenSFX (sounds, CC-BY-SA 3.0),
#   OpenMSX (music, GPL v2).
# They come from Ubuntu's official packages, which mirror the releases
# published at https://www.openttd.org/downloads.
set -euo pipefail

OUT="${1:?usage: fetch-assets.sh <output-dir>}"
if [ -f "$OUT/opengfx/opengfx.obg" ]; then exit 0; fi

UBUNTU="http://archive.ubuntu.com/ubuntu/pool"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fetch() {
    curl -fsSL -o "$TMP/pkg.deb" "$UBUNTU/$1"
    dpkg-deb -x "$TMP/pkg.deb" "$TMP"
    rm -f "$TMP/pkg.deb"
}
fetch universe/o/openttd-opengfx/openttd-opengfx_7.1-1_all.deb
fetch multiverse/o/openttd-opensfx/openttd-opensfx_1.0.3-3_all.deb
fetch universe/o/openttd-openmsx/openttd-openmsx_0.4.2-1_all.deb

BASESET="$TMP/usr/share/games/openttd/baseset"
# Debian replaces some doc files (readme, changelog, license) with links to
# /usr/share/doc; drop every link, the game only needs the real data files.
find "$BASESET" -type l -delete
mkdir -p "$OUT"
cp -r "$TMP/usr/share/games/openttd/baseset/." "$OUT/"
ls "$OUT"
