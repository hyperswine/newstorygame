#!/bin/sh
set -eu

cd "$(dirname "$0")/.."
root=$PWD
qos_source=$(cd "${QOS_SRC:-../qos}" && pwd)
coscad_bin=${COSCAD:-coscad}
sol_bin=${SOL:-sol}
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

cp models/art/*.coscad "$scratch/"
cd "$scratch"
set -- art.fpr
for name in courier-coat courier-cap ram-armor ram-horn ember-leaf wind-cloud blade-trail effect-spark bellroot-trunk iona-helmet cloud-tower cloud-stream cutaway-vein cutaway-chip pipe-section thorncap-crown thorncap-pod; do
    "$coscad_bin" stl "$name.coscad" -o "$name.stl"
    mesh=$(printf '%s' "$name" | tr - _)
    set -- "$@" "$mesh=$name.stl"
done
"$sol_bin" "$qos_source/tools/mkmesh.sol" "$@"
install -m 644 art.fpr "$root/models/art/art.fpr"
