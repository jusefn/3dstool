#!/bin/bash
set -e

pushd "`dirname "$0"`"
rootdir=`pwd`
tmpdir=/tmp/libsundaowen_curl_with_openssl
target=macos_x86_64
prefix=$tmpdir/$target
version=`cat version.txt`
JOBS=`getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2`
export MACOSX_DEPLOYMENT_TARGET=10.13
rm -rf "$tmpdir/$version"
mkdir -p "$tmpdir/$version"
cp -rf "../$version/"* "$tmpdir/$version"
pushd "$tmpdir/$version"
rm -rf build
mkdir build
cd build
cmake -DBUILD64=ON -C "$rootdir/CMakeLists.txt" -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_ARCHITECTURES=x86_64 -DBUILD_CURL_EXE=OFF -DBUILD_SHARED_LIBS=OFF -DOPENSSL_INCLUDE_DIR="$rootdir/../../include/$target" -DOPENSSL_CRYPTO_LIBRARY="$rootdir/../../lib/$target/libcrypto.a" -DOPENSSL_SSL_LIBRARY="$rootdir/../../lib/$target/libssl.a" -DCURL_ZLIB=OFF -DCMAKE_USE_LIBSSH2=OFF -DHAVE_LIBIDN2=OFF -DHAVE_IDN2_H=OFF -DBUILD_TESTING=OFF -DCMAKE_INSTALL_PREFIX="$prefix" ..
cmake --build . --target install --config Release --clean-first -- -j$JOBS
popd
mkdir -p "../../include/$target"
cp -rf "$prefix/include/"* "../../include/$target"
mkdir -p "../../lib/$target"
cp -f "$prefix/lib/"*.a "../../lib/$target"
popd
rm -rf "$tmpdir"
