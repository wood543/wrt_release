#!/bin/sh
# by wood 自用: clear remote feeds for apk and opkg; packages are built into firmware.
# Do not re-add remote feeds; add packages to the build fragment instead.

# opkg output/fallback
: > /etc/opkg/distfeeds.conf 2>/dev/null || true
: > /etc/opkg/customfeeds.conf 2>/dev/null || true
if [ -d /etc/opkg/distfeeds.d ]; then
    for f in /etc/opkg/distfeeds.d/*; do
        [ -f "$f" ] || continue
        grep -qE '^src(/gz|/signed|-alt)?[[:space:]]+[^[:space:]]+[[:space:]]+(https?|ftp)://' "$f" 2>/dev/null && : > "$f" || true
    done
fi

# apk output (new kernel uses apk)
: > /etc/apk/repositories 2>/dev/null || true
if [ -d /etc/apk/repositories.d ]; then
    for f in /etc/apk/repositories.d/*; do
        [ -f "$f" ] || continue
        grep -qE 'https?://|ftp://' "$f" 2>/dev/null && : > "$f" || true
    done
fi

echo 'by wood 自用' > /etc/wood-firmware-label 2>/dev/null || true

exit 0
