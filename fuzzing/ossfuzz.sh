#!/bin/sh
#
# this is the entry point for build.sh on oss fuzz, so that changes in how to
# build the fuzzers does not require changes in oss fuzz but instead can
# be done in the glaze repository.

set -ux

$CXX --version

BUILT=0
for SRCFILE in $(ls fuzzing/*.cpp |grep -v -E '(exhaustive|main\.cpp)'); do
    NAME=$(basename $SRCFILE .cpp)
    if $CXX $CXXFLAGS -std=c++23 -g -Iinclude \
         $SRCFILE -o $OUT/$NAME \
         $LIB_FUZZING_ENGINE; then
        BUILT=$((BUILT + 1))
    else
        echo "WARNING: failed to build $NAME, skipping" >&2
    fi
done

if [ "$BUILT" -eq 0 ]; then
    echo "ERROR: no fuzzers built" >&2
    exit 1
fi
