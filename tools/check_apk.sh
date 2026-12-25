#!/usr/bin/env bash
# Kiểm tra các APK trước khi phát hành. Dùng: tools/check_apk.sh a.apk [b.apk...]
#  1. Mọi thư viện 64-bit căn chỉnh theo trang 16 KB (Google Play bắt buộc).
#  2. Rust có sẵn unwinder. Nếu để trống, engine Flutter có thể cung cấp bản không tương
#     thích và panic sẽ làm sập app (xem docs/adr/0002).
#  3. Ứng dụng không có quyền dùng mạng, đúng như lời hứa trong phần Giới thiệu.
set -euo pipefail
aapt=$(ls "${ANDROID_HOME:?Cần đặt ANDROID_HOME}"/build-tools/*/aapt2 | sort -V | tail -1)
failed=0
fail() { echo "LỖI: $*" >&2; failed=1; }

for apk in "$@"; do
  name=$(basename "$apk")
  dir=$(mktemp -d)
  unzip -q "$apk" 'lib/*' -d "$dir"
  [ -n "$(find "$dir" -name libaio_ffi.so)" ] || fail "$name: thiếu libaio_ffi.so"

  while read -r so; do
    abi=$(basename "$(dirname "$so")")
    case $abi in arm64-v8a | x86_64) ;; *) continue ;; esac
    while read -r align; do
      if ((align < 0x4000)); then
        fail "$name: $abi/$(basename "$so") căn chỉnh $align, cần tối thiểu 0x4000"
        break
      fi
    done < <(readelf -lW "$so" | awk '$1 == "LOAD" { print $NF }')
  done < <(find "$dir" -name '*.so')

  while read -r so; do
    if readelf --dyn-syms -W "$so" | grep -qE 'UND _Unwind_RaiseException'; then
      fail "$name: _Unwind_RaiseException chưa được liên kết tĩnh trong $so"
    fi
  done < <(find "$dir" -name libaio_ffi.so)

  permissions=$("$aapt" dump permissions "$apk")
  echo "$permissions" | sed "s/^/$name: /"
  if grep -qE 'android.permission.(INTERNET|ACCESS_NETWORK_STATE)' <<<"$permissions"; then
    fail "$name: có quyền dùng mạng"
  fi
  rm -rf "$dir"
done
[ "$failed" = 0 ] && echo "Mọi APK đều đạt"
exit "$failed"
