#!/bin/sh
set -e
VER=0.47.4
ARCH=x86_64
URL="https://github.com/kovidgoyal/kitty/releases/download/v${VER}/kitty-${VER}-${ARCH}.txz"
OUT="kitty-${VER}-${ARCH}.ves"
WORK=$(mktemp -d)
trap "rm -rf $WORK" EXIT
echo "downloading kitty ${VER}..."
curl -sL "$URL" | tar -xJf - -C "$WORK"
echo "creating manifest.toml..."
cat > "$WORK/manifest.toml" << 'MANIFEST'
vessel = 1

[name]
id = "net.kovidgoyal.kitty"
version = "VER"
entry = "/bin/kitty"
arch = ["ARCH"]

[deps]
vessels = []
system = []

[expose]
bin = ["kitty", "kitten"]
desktop = ["share/applications/kitty.desktop", "share/applications/kitty-open.desktop"]

[permissions]
network = true
gpu = true
audio = false
devices = ["pts"]
ipc = [
    { from = "$XDG_RUNTIME_DIR/wayland-*", to = "$XDG_RUNTIME_DIR/wayland-*", mode = "rw" },
    { from = "$XDG_RUNTIME_DIR/xauth_*", to = "$XDG_RUNTIME_DIR/xauth_*", mode = "rw" }
    { from = "$XDG_RUNTIME_DIR/bus", to = "$XDG_RUNTIME_DIR/bus", mode = "rw" },
    { from = "/tmp/.X11-unix/X*", to = "/tmp/.X11-unix/X*", mode = "rw" },
]

[fs]
home = { from = "$HOME", to = "/home", mode = "rw" }
var = { from = "", to = "/var", mode = "rw" }
MANIFEST
sed -i "s/VER/$VER/; s/ARCH/$ARCH/" "$WORK/manifest.toml"

echo "packaging ${OUT}..."
tar -C "$WORK" -czf "$OUT" manifest.toml bin lib share
echo "done: $OUT ($(du -h "$OUT" | cut -f1))"
