#!/bin/sh
# SPDX-FileCopyrightText: 2026 ybblab
# SPDX-License-Identifier: Apache-2.0

# Authenticode-sign a Windows binary in place when release signing is configured.
set -eu
[ -n "${JOS_WINDOWS_PFX:-}" ] || exit 0
: "${JOS_WINDOWS_PASSWORD_FILE:?Set the protected signing password file}"
: "${JOS_WINDOWS_CERT_SHA256:?Set the signing certificate SHA-256}"
file=$1
trap 'rm -f "$file.signed"' 0
if [ -n "${JOS_DESKTOP_SELF_SIGNED_CERT:-}" ]; then
  set --
else
  : "${JOS_WINDOWS_TIMESTAMP_URL:?Set the RFC 3161 timestamp service}"
  set -- -ts "$JOS_WINDOWS_TIMESTAMP_URL"
fi
osslsigncode sign -pkcs12 "$JOS_WINDOWS_PFX" -readpass "$JOS_WINDOWS_PASSWORD_FILE" \
  -n "jos" -i "https://m101033.github.io" \
  -h sha256 "$@" -in "$file" -out "$file.signed"
if [ -n "${JOS_DESKTOP_SELF_SIGNED_CERT:-}" ]; then
  set -- -CAfile "$JOS_DESKTOP_SELF_SIGNED_CERT"
else
  set --
fi
osslsigncode verify "$@" -in "$file.signed" -require-leaf-hash "sha256:$JOS_WINDOWS_CERT_SHA256"
mv "$file.signed" "$file"
