#!/usr/bin/env bash
# Thử khóa ứng dụng bằng hộp thoại thật của Android. Chạy ngay sau release_tests.sh: test
# cuối ở đó đã bật khóa, và cài đè bản phát hành giữ nguyên dữ liệu.
set -euo pipefail
apk=$1
out=${2:-smoke}
package=io.github.huyqta.aio
pin=1234

shot() { adb exec-out screencap -p >"$out/$1.png"; }
fail() {
  shot lock-failed
  adb logcat -d >"$out/logcat.txt" || true
  echo "$*" >&2
  exit 1
}
prompt_visible() { adb shell dumpsys window windows | grep -q 'Window{.*BiometricPrompt'; }
wait_prompt() {
  for _ in $(seq 1 20); do
    prompt_visible && return
    sleep 1
  done
  fail "Không thấy hộp thoại mở khóa: $1"
}
# Nội dung đọc được trên màn hình, qua dịch vụ trợ năng.
screen() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1 || true
  adb shell cat /sdcard/ui.xml 2>/dev/null || true
}
enter_pin() {
  sleep 2
  adb shell input text "$pin"
  adb shell input keyevent KEYCODE_ENTER
  for _ in $(seq 1 15); do
    sleep 1
    prompt_visible || return 0
  done
  fail "Nhập đúng mã mà hộp thoại không đóng: $1"
}

adb shell svc power stayon true
adb shell locksettings set-pin "$pin"
trap 'adb shell locksettings clear --old "$pin" >/dev/null 2>&1 || true' EXIT
"$(dirname "$0")/adb_install.sh" "$apk"
adb shell am start -W -n "$package/.MainActivity"
wait_prompt "khi mở ứng dụng"
shot lock-1-prompt
enter_pin "khi mở ứng dụng"
sleep 3
shot lock-2-open
screen | grep -q 'AIO is locked' && fail "Đã mở khóa mà màn hình khóa vẫn còn"
screen | grep -q 'Electricity tracker' || fail "Đã mở khóa mà không thấy màn hình chính"

# Rời ứng dụng lâu hơn 30 giây thì phải hỏi lại; bấm quay lại không vượt qua được.
adb shell input keyevent KEYCODE_HOME
sleep 35
adb shell am start -W -n "$package/.MainActivity"
wait_prompt "khi quay lại"
# Lần bấm đầu có thể chỉ ẩn bàn phím.
for _ in 1 2 3; do
  prompt_visible || break
  adb shell input keyevent KEYCODE_BACK
  sleep 2
done
prompt_visible && fail "Không đóng được hộp thoại mở khóa"
shot lock-3-cancelled
content=$(screen)
grep -q 'AIO is locked' <<<"$content" || fail "Đóng hộp thoại mà không thấy màn hình khóa"
grep -q 'Electricity tracker' <<<"$content" && fail "Đóng hộp thoại mà vẫn xem được dữ liệu"
echo "Khóa ứng dụng hoạt động đúng"
