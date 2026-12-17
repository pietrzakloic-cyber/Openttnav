#!/usr/bin/env bash
# Builds OpenTTD for the web (WebAssembly) and puts a ready-to-host site in dist/.
#
# Requirements: git, cmake, a native C++20 compiler, and the Emscripten SDK
# (emcc/emcmake on PATH). The GitHub Actions workflow runs this inside the
# official emscripten/emsdk Docker image, which has everything.
#
# Usage: scripts/build.sh            (uses the versions below)
#        OPENTTD_VERSION=15.3 scripts/build.sh
set -euo pipefail

OPENTTD_VERSION="${OPENTTD_VERSION:-15.3}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="${WORK_DIR:-$ROOT/work}"
DIST="$ROOT/dist"
JOBS="$(nproc)"

mkdir -p "$WORK"

# 1. Get the real OpenTTD source code, at a fixed release tag.
if [ ! -d "$WORK/OpenTTD" ]; then
    git clone --depth 1 --branch "$OPENTTD_VERSION" https://github.com/OpenTTD/OpenTTD.git "$WORK/OpenTTD"
fi
SRC="$WORK/OpenTTD"

# 2. Apply our small web changes on top (see web/pre.js and patches/).
cp "$ROOT/web/pre.js" "$SRC/os/emscripten/pre.js"
# Upstream only packs English; also pack French (the default, see web/pre.js).
if ! grep -q "french.lng" "$SRC/CMakeLists.txt"; then
    sed -i 's|^\(.*\)english\.lng@/lang/english\.lng\(.*\)$|&\n\1french.lng@/lang/french.lng\2|' "$SRC/CMakeLists.txt"
fi

# 3. OpenTTD ships an Emscripten port of liblzma (needed for savegames).
EMSCRIPTEN_ROOT="$(dirname "$(command -v emcc)")"
cp "$SRC/os/emscripten/ports/liblzma.py" "$EMSCRIPTEN_ROOT/tools/ports/contrib/"

# 4. Free base sets (graphics, sounds, music). Never the original TTD files.
"$ROOT/scripts/fetch-assets.sh" "$WORK/assets"

# 5. Native helper tools used during the build (string compiler, ...).
cmake -S "$SRC" -B "$WORK/build-host" -DOPTION_TOOLS_ONLY=ON
cmake --build "$WORK/build-host" -j "$JOBS" --target tools

# 6. The game itself, compiled to WebAssembly.
emcmake cmake -S "$SRC" -B "$WORK/build" \
    -DHOST_BINARY_DIR="$WORK/build-host" \
    -DCMAKE_BUILD_TYPE=Release \
    -DOPTION_USE_ASSERTS=OFF
# Everything in build/baseset is packed into openttd.data at link time.
mkdir -p "$WORK/build/baseset"
cp -r "$WORK/assets/." "$WORK/build/baseset/"
rm -f "$WORK/build/openttd.html"   # force a relink so new assets get packed
cmake --build "$WORK/build" -j "$JOBS" --target openttd

# 7. Assemble the website.
rm -rf "$DIST"
mkdir -p "$DIST"
cp "$WORK/build/openttd."{html,js,wasm,data} "$DIST/"
sed -e "s/@OPENTTD_VERSION@/$OPENTTD_VERSION/g" "$ROOT/web/index.html" > "$DIST/index.html"
cp "$ROOT/LICENSE.md" "$DIST/COPYING.md"
echo "Done: open $DIST/index.html through a web server (python3 -m http.server -d dist)."
