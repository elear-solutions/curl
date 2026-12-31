#!/bin/sh
# Assert that --with-ssl fails when the given OpenSSL prefix cannot link libcrypto.
# A prefix with ssl.h but no usable libcrypto is the wrong-platform case: the
# header check accepts the path, then the crypto link probe fails.
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$root"

if [ ! -f ./configure ]; then
  ./buildconf
fi

tmpdir=$(mktemp -d "${TMPDIR:-/tmp}/curl-with-ssl-XXXXXX")
trap 'rm -rf "$tmpdir"' EXIT

prefix="$tmpdir/openssl"
mkdir -p "$prefix/include/openssl" "$prefix/lib"
# Present so configure does not reject the prefix as missing ssl.h.
: > "$prefix/include/openssl/ssl.h"

build="$tmpdir/build"
mkdir "$build"
log="$tmpdir/configure.log"

cd "$build"
if "$root/configure" --with-ssl="$prefix" >"$log" 2>&1; then
  echo "configure succeeded with --with-ssl=$prefix, but libcrypto could not link" >&2
  cat "$log" >&2
  exit 1
fi

if ! grep -q "OpenSSL libs and/or directories were not found where specified!" "$log"; then
  echo "configure failed, but not with the --with-ssl OpenSSL error" >&2
  cat "$log" >&2
  exit 1
fi

echo "configure refused --with-ssl when libcrypto did not link"
exit 0
