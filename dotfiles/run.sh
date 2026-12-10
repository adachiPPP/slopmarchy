#!/usr/bin/env sh
# convenience wrapper — install.sh asks for confirmation and does the work.
set -eu
SRC=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
exec sh "$SRC/install.sh" "$@"
