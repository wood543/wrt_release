#!/bin/sh
# by wood 自用: clear remote opkg feeds; packages are built into firmware.
# Do not re-add remote src/gz feeds; add packages to the build fragment instead.

: > /etc/opkg/distfeeds.conf 2>/dev/null || true
: > /etc/opkg/customfeeds.conf 2>/dev/null || true

# Keep local custom feeds if any, but not remote URLs.
if [ -d /etc/opkg/distfeeds.d ]; then
    for f in /etc/opkg/distfeeds.d/*; do
        [ -f "$f" ] || continue
        grep -qE '^src(/gz|/signed|-alt)?[[:space:]]+[^[:space:]]+[[:space:]]+(https?|ftp)://' "$f" 2>/dev/null && : > "$f" || true
    done
fi

echo 'by wood 自用' > /etc/wood-firmware-label 2>/dev/null || true

exit 0
