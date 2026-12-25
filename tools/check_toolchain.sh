#!/usr/bin/env bash
# Hai file rust-toolchain.toml phải ghim cùng một phiên bản Rust.
set -euo pipefail
cd "$(dirname "$0")/.."
channel() { grep '^channel' "$1"; }
if [ "$(channel rust-toolchain.toml)" != "$(channel crates/aio-ffi/rust-toolchain.toml)" ]; then
  echo "rust-toolchain.toml ở gốc và trong crates/aio-ffi đang khác channel" >&2
  exit 1
fi
