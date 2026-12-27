#!/bin/sh
set -eu
cd "$(dirname "$0")"
if [ ! -f Project_Echo.pck ]; then
    cat pack.00 pack.01 pack.02 > Project_Echo.pck.tmp
    mv Project_Echo.pck.tmp Project_Echo.pck
fi
chmod +x Project_Echo.x86_64
exec ./Project_Echo.x86_64 "$@"
