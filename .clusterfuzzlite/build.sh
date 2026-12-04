#!/bin/bash -eu
# SPDX-License-Identifier: MPL-2.0
cd "$SRC/conflow"
target_dir="$WORK/conflow-fuzz"
target_triple=x86_64-unknown-linux-gnu
# Use the nightly toolchain installed by the OSS-Fuzz builder image.
cargo fuzz build --target "$target_triple" --target-dir "$target_dir"
targets=$(cargo fuzz list)
for target in $targets; do
    cp "$target_dir/$target_triple/release/$target" "$OUT/"
done
