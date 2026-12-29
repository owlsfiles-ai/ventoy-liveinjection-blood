#!/bin/sh
# usage: tests/smoke.sh /path/to/ventoy-live-injection
set -eu
BIN=$1
TMP=$(mktemp -d)
mkdir -p "$TMP/sysroot/home/ubuntu/Desktop"
echo hello > "$TMP/sysroot/home/ubuntu/Desktop/test.txt"
"$BIN" pack "$TMP/sysroot" -o "$TMP/live_injection.tar.gz"
"$BIN" verify "$TMP/live_injection.tar.gz"
tar -tzf "$TMP/live_injection.tar.gz" | grep -q 'sysroot.tar.gz'
echo SMOKE-OK
