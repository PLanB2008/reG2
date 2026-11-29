#!/bin/sh
# server_package.sh <reG2-linux-<arch>.tar.gz> <out dir>: reG2-server-linux-<arch>.tar.gz, the dedicated server. The
# game is its own server, so it takes the package's bin/ as it is, and adds server/: a start script, the data files'
# script, a systemd unit and the server's README.
set -eu
PKG=$(readlink -f "$1"); OUT=$2
HERE=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d)
GAME=$(basename "$PKG" .tar.gz)
NAME=reG2-server-${GAME#reG2-}
tar -xzf "$PKG" -C "$T"
D=$T/$NAME
mkdir -p "$D" "$OUT"
mv "$T/$GAME/bin" "$T/$GAME/licenses" "$D/"
cp "$HERE/server/README.md" "$HERE/server/reg2-server" "$HERE/server/get-game-data" "$HERE/server/reg2-server.service" "$D/"
chmod 755 "$D/reg2-server" "$D/get-game-data"
chmod 644 "$D/README.md" "$D/reg2-server.service"
OUT=$(cd "$OUT" && pwd)
tar -C "$T" --owner=0 --group=0 --numeric-owner -czf "$OUT/$NAME.tar.gz" "$NAME"
echo "$OUT/$NAME.tar.gz"
rm -rf "$T"
