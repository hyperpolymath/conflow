# SPDX-License-Identifier: MPL-2.0
# ClusterFuzzLite requires this filename in .clusterfuzzlite/.
FROM gcr.io/oss-fuzz-base/base-builder-rust@sha256:73c1d5648db54100639339d411a5d192cbc8bf413ee91e843a07cf6f0e319dc7

COPY . $SRC/conflow
WORKDIR $SRC/conflow

COPY .clusterfuzzlite/build.sh $SRC/
