#!/usr/bin/env bash
set -euo pipefail

# Restore sparse/zeroed conda Python extension modules from the original tarball.
# Observed on 50.2: several lib-dynload/*.so were 0-filled (invalid ELF), while
# pkgs/python-*.tar.bz2 still had intact copies.

DST=${DST:-/opt/rknn_py39/lib/python3.7/lib-dynload}
PKG_DIR=${PKG_DIR:-/opt/rknn_py39/pkgs}
TAR=${TAR:-$PKG_DIR/python-3.7.10-he65049a_1.tar.bz2}
PKG_COPY=${PKG_COPY:-$PKG_DIR/python-3.7.10-he65049a_1/lib/python3.7/lib-dynload}

if [ ! -d "$DST" ]; then
  echo "ERROR: missing $DST" >&2
  exit 2
fi
if [ ! -f "$TAR" ]; then
  echo "ERROR: missing $TAR" >&2
  exit 2
fi

TMP=$(mktemp -d /tmp/py37so_restore.XXXXXX)
trap 'rm -rf "$TMP"' EXIT
tar -xjf "$TAR" -C "$TMP" lib/python3.7/lib-dynload
SRC="$TMP/lib/python3.7/lib-dynload"

fixed=0
still=0
for f in "$DST"/*.so; do
  [ -e "$f" ] || continue
  t=$(file -b "$f")
  case "$t" in
    ELF*) continue ;;
  esac
  b=$(basename "$f")
  if [ ! -f "$SRC/$b" ]; then
    echo "NO_SRC $b"
    still=$((still + 1))
    continue
  fi
  cp -f --remove-destination "$SRC/$b" "$f"
  if [ -e "$PKG_COPY/$b" ]; then
    cp -f --remove-destination "$SRC/$b" "$PKG_COPY/$b"
  fi
  nt=$(file -b "$f")
  echo "FIXED $b -> $nt"
  case "$nt" in
    ELF*) fixed=$((fixed + 1)) ;;
    *) still=$((still + 1)); echo "STILL_BAD $b" ;;
  esac
done

echo "fixed=$fixed still=$still"
if [ "$still" -ne 0 ]; then
  exit 1
fi
