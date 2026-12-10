#!/bin/sh
# Run all unit tests. Needs a lua binary on PATH, and lrexlib-pcre2 (Mudlet's `rex`) for the protections
# tests: luarocks install lrexlib-pcre2 (with --local, luarocks' paths are picked up below).
set -eu
cd "$(dirname "$0")/.."
command -v luarocks >/dev/null && eval "$(luarocks --local path 2>/dev/null)" || true
if ! lua -e 'require "rex_pcre2"' 2>/dev/null; then
    echo "lrexlib-pcre2 not found: run 'luarocks --local install lrexlib-pcre2' (it needs libpcre2-8)" >&2
    exit 1
fi
for f in test/*_test.lua; do
    t=$(basename "$f" _test.lua)
    printf "%-18s " "$t"
    lua "$f"
done
