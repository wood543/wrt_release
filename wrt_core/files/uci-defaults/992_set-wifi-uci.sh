#!/bin/sh
# /etc/uci-defaults/992_set-wifi-uci.sh
# by wood 自用: no generated default key/SSID/IP; no hardcoded WiFi key.
# .231/.232: disable generated WiFi first boot; user configures later.
# .233 jdcloud,re-cs-02: preserve HomeAG-OPN (cannot stop); disable generated JDC APs; radio2 not disabled; phy2-ap0 remains.

. /lib/functions.sh

board_name=$(cat /tmp/sysinfo/board_name 2>/dev/null || echo unknown)

# disable generated/default radios first boot
for radio in radio0 radio1 radio2; do
    if uci -q get wireless.$radio.type >/dev/null 2>&1; then
        # .233 HomeAG-OPN uses radio2; cannot stop it
        if [ "$board_name" = "jdcloud,re-cs-02" ] && [ "$radio" = "radio2" ]; then
            uci -q set wireless.$radio.country='CN' || true
            uci -q set wireless.$radio.cell_density='0' || true
            continue
        fi
        uci -q set wireless.$radio.disabled='1' || true
        uci -q set wireless.$radio.country='CN' || true
        uci -q set wireless.$radio.cell_density='0' || true
    fi
done

# disable generated AP interfaces and remove generated keys, except .233 HomeAG-OPN
for iface in $(uci show wireless 2>/dev/null | sed -n 's/^wireless\.\([a-zA-Z0-9_]*\)\.mode=.*/\1/p' | sort -u); do
    mode=$(uci -q get wireless.$iface.mode 2>/dev/null || echo "")
    if [ "$mode" = "ap" ]; then
        # .233 HomeAG-OPN cannot stop; do not disable/delete its key
        if [ "$board_name" = "jdcloud,re-cs-02" ] && [ "$iface" = "HomeAG-OPN" ]; then
            continue
        fi
        uci -q set wireless.$iface.disabled='1' || true
        uci -q delete wireless.$iface.key 2>/dev/null || true
    fi
done

# no generated default key/SSID; .233 HomeAG-OPN untouched
uci commit wireless

# 不执行 wifi reload;.233 保留 HomeAG-OPN;.231/.232 保持禁用,刷后手工配置
exit 0
