#!/usr/bin/env bash
# Chạy integration_test đã build ở chế độ release. Bản release không có VM service để
# `flutter test` nối vào, nên kết quả được đọc từ logcat.
set -euo pipefail
apk=$1
out=${2:-smoke}
package=io.github.huyqta.aio
mkdir -p "$out"
adb uninstall "$package" >/dev/null 2>&1 || true
"$(dirname "$0")/adb_install.sh" "$apk"
adb logcat -c || true
adb shell am start -W -n "$package/.MainActivity"
for _ in $(seq 1 60); do
  sleep 3
  # adb đôi khi ngắt giữa chừng; đọc lại ở vòng sau, hết giờ vẫn không đạt thì báo lỗi.
  adb logcat -d >"$out/release-tests.txt" || continue
  if grep -q 'All tests passed!' "$out/release-tests.txt"; then
    grep 'flutter *:' "$out/release-tests.txt" | tail -12
    exit 0
  fi
  grep -qE 'Some tests failed|FATAL EXCEPTION' "$out/release-tests.txt" && break
done
echo "Test trên bản release không đạt" >&2
grep -E 'flutter *:|AndroidRuntime' "$out/release-tests.txt" | tail -60 >&2
exit 1
