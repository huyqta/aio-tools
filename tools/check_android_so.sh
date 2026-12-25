#!/usr/bin/env bash
# Kiểm tra libaio_ffi.so trong APK. Dùng: tools/check_android_so.sh app.apk
#  1. Đoạn LOAD căn chỉnh theo trang 16 KB (Google Play bắt buộc với ABI 64-bit).
#  2. Unwinder được liên kết sẵn vào thư viện. Nếu để trống, engine Flutter có thể
#     cung cấp bản không tương thích và panic sẽ làm sập app (xem docs/adr/0002).
set -euo pipefail
apk=$1
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
unzip -q "$apk" 'lib/*/libaio_ffi.so' -d "$dir"

for abi in arm64-v8a armeabi-v7a x86_64; do
  so="$dir/lib/$abi/libaio_ffi.so"
  [ -f "$so" ] || { echo "Thiếu thư viện cho $abi" >&2; exit 1; }
  if [ "$abi" != armeabi-v7a ]; then
    while read -r align; do
      if (( align < 0x4000 )); then
        echo "$abi: đoạn LOAD căn chỉnh $align, cần tối thiểu 0x4000" >&2
        exit 1
      fi
    done < <(readelf -lW "$so" | awk '$1 == "LOAD" { print $NF }')
  fi
  if readelf --dyn-syms -W "$so" | grep -qE 'UND _Unwind_RaiseException'; then
    echo "$abi: _Unwind_RaiseException chưa được liên kết tĩnh" >&2
    exit 1
  fi
  echo "$abi: đạt"
done
