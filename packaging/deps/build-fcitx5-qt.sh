#!/usr/bin/env bash
# Builds fcitx5-qt's Qt 6 input method plugin against the Qt the Linux packages bundle
# (packaging/README.md). Qt itself only ships the IBus and Compose plugins, so without
# it fcitx5 users cannot type Chinese (issue #11). A distribution's plugin cannot be used:
# it is built against its own Qt and uses Qt's private API.
#
#   packaging/deps/build-fcitx5-qt.sh <prefix> <qt prefix>
#
# Installs <prefix>/plugins/platforminputcontexts/libfcitx5platforminputcontextplugin.so,
# with its D-Bus helper library linked in (BUILD_ONLY_PLUGIN). Needs extra-cmake-modules,
# libxkbcommon-dev, libxcb1-dev, libx11-dev and patchelf. Versions and checksums:
# versions.sh.
set -euo pipefail

source "$(dirname "$0")/versions.sh"
VERSION=$FCITX5_QT_VERSION

prefix=${1:?usage: build-fcitx5-qt.sh <prefix> <qt prefix>}
qt=${2:?usage: build-fcitx5-qt.sh <prefix> <qt prefix>}
mkdir -p "$prefix"
prefix=$(cd "$prefix" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

fetch "$FCITX5_QT_URL" "$FCITX5_QT_SHA256" "$work/fcitx5-qt.tar.gz"
tar -xzf "$work/fcitx5-qt.tar.gz" -C "$work"

cmake -S "$work/fcitx5-qt-$VERSION" -B "$work/build" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_PREFIX_PATH="$qt" \
    -DCMAKE_INSTALL_PREFIX="$prefix" \
    -DCMAKE_INSTALL_QT6PLUGINDIR="$prefix/plugins" \
    -DBUILD_ONLY_PLUGIN=ON \
    -DENABLE_QT4=OFF \
    -DENABLE_QT5=OFF \
    -DENABLE_QT6=ON
cmake --build "$work/build" --parallel "${JOBS:-4}"
cmake --install "$work/build"

# Qt sits in the bundle's lib/, two levels up, as for Qt's own plugins.
plugin=$prefix/plugins/platforminputcontexts/libfcitx5platforminputcontextplugin.so
patchelf --set-rpath '$ORIGIN/../../lib' "$plugin"

mkdir -p "$prefix/share/licenses/fcitx5-qt"
cp "$work/fcitx5-qt-$VERSION/LICENSES/"* "$prefix/share/licenses/fcitx5-qt/"
echo "fcitx5-qt $VERSION installed in $prefix"
