#!/usr/bin/env bash
# Cài bản release lên emulator, mở app và màn hình quét QR, rồi kiểm tra app không sập.
# Bản release bị rút gọn mã, nên có thể hỏng ở chỗ mà test bản debug không thấy.
set -euo pipefail
apk=$1
out=${2:-smoke}
package=io.github.huyqta.aio
mkdir -p "$out"

shot() { adb exec-out screencap -p >"$out/$1.png"; }
alive() {
  adb shell pidof "$package" >/dev/null && return
  adb logcat -d -t 400 >"$out/logcat.txt"
  echo "App đã sập ở bước: $1" >&2
  grep -A 30 'FATAL EXCEPTION' "$out/logcat.txt" >&2 || true
  exit 1
}

adb uninstall "$package" >/dev/null 2>&1 || true
"$(dirname "$0")/adb_install.sh" "$apk"
adb shell pm grant "$package" android.permission.CAMERA
adb logcat -c
adb shell am start -W -n "$package/.MainActivity"
sleep 8
alive "khởi động"
shot 1-home

read -r width height < <(adb shell wm size | awk -F'[ x]' '{ print $(NF-1), $NF }' | tr -d '\r')
# Ô tìm kiếm nằm ngay dưới thanh tiêu đề; kết quả đầu tiên nằm ngay dưới ô đó.
adb shell input tap $((width / 2)) $((height * 15 / 100))
sleep 2
adb shell input text qr
sleep 3
alive "tìm kiếm"
shot 2-search
adb shell input tap $((width / 2)) $((height * 27 / 100))
sleep 10
alive "quét QR"
shot 3-scan
# Chạm trượt thì app vẫn "sống", nên phải hỏi hệ điều hành xem camera có được mở thật không.
if ! adb shell dumpsys media.camera | grep -q "CONNECT device .*$package"; then
  echo "Màn hình quét QR không mở camera" >&2
  exit 1
fi

# Tắt hẳn rồi mở lại: file dữ liệu phải mở được lần hai.
adb shell am force-stop "$package"
adb shell am start -W -n "$package/.MainActivity"
sleep 6
alive "mở lại"
shot 4-reopen
if adb logcat -d | grep -q "FATAL EXCEPTION"; then
  adb logcat -d >"$out/logcat.txt"
  echo "Có lỗi nghiêm trọng trong logcat" >&2
  exit 1
fi
echo "Bản release chạy ổn"
