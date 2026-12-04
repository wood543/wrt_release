#!/bin/sh
# by wood 自用: clear remote feeds for apk and opkg; packages are built into firmware.
# Do not re-add remote feeds; add packages to the build fragment instead.

# opkg output/fallback
# 注意:ash 里冒号命令是特殊内建命令,用它重定向到不存在的目录会让整个脚本直接退出(|| true 拦不住)。
# 所以先判断目录,再用 true 重定向(2026-12-04 .231:没有 /etc/opkg,本脚本第一行就退出了)
if [ -d /etc/opkg ]; then
    { true > /etc/opkg/distfeeds.conf; } 2>/dev/null || true
    { true > /etc/opkg/customfeeds.conf; } 2>/dev/null || true
fi
if [ -d /etc/opkg/distfeeds.d ]; then
    for f in /etc/opkg/distfeeds.d/*; do
        [ -f "$f" ] || continue
        grep -qE '^src(/gz|/signed|-alt)?[[:space:]]+[^[:space:]]+[[:space:]]+(https?|ftp)://' "$f" 2>/dev/null && { true > "$f"; } 2>/dev/null || true
    done
fi

# apk output (new kernel uses apk)
[ -d /etc/apk ] && { true > /etc/apk/repositories; } 2>/dev/null
if [ -d /etc/apk/repositories.d ]; then
    for f in /etc/apk/repositories.d/*; do
        [ -f "$f" ] || continue
        grep -qE 'https?://|ftp://' "$f" 2>/dev/null && { true > "$f"; } 2>/dev/null || true
    done
fi

echo 'by wood 自用' > /etc/wood-firmware-label 2>/dev/null || true

exit 0
