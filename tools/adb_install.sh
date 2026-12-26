#!/usr/bin/env bash
# Cài APK, nối lại nếu emulator tạm mất kết nối ("device offline"), chuyện hay gặp trên CI.
set -euo pipefail
for _ in 1 2 3 4 5; do
  timeout 60 adb wait-for-device || true
  adb install -r "$1" && exit 0
  adb reconnect offline || true
  sleep 5
done
echo "Không cài được $1" >&2
exit 1
