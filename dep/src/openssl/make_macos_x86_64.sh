#!/bin/bash
set -e

pushd "`dirname "$0"`"
tmpdir=/tmp/3dstool_openssl
target=macos_x86_64
prefix=$tmpdir/$target
openssldir=$prefix/ssl
version=`cat version.txt`
JOBS=`getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2`
export MACOSX_DEPLOYMENT_TARGET=10.13
rm -rf "$tmpdir/$version"
mkdir -p "$tmpdir/$version"
cp -rf "../$version/"* "$tmpdir/$version"
pushd "$tmpdir/$version"
./Configure no-shared no-asm --prefix="$prefix" --openssldir="$openssldir" darwin64-x86_64-cc -m64 -fPIC
make -j$JOBS
make install_sw
popd
mkdir -p "../../include/$target"
cp -rf "$prefix/include/"* "../../include/$target"
mkdir -p "../../lib/$target"
cp -f "$prefix/lib/"*.a "../../lib/$target"
popd
rm -rf "$tmpdir"
