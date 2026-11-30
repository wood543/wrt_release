#!/bin/sh
# /etc/uci-defaults/992_set-wifi-uci.sh
# by wood 自用: first boot no WiFi, no default key, no hardcoded SSID/IP.
# 所有射频默认 disabled; radio0/radio1/radio2(如存在)都处理;支持 --hotplug。
# 若自动生成的 AP 存在,disabled=1 且删除 key;用户之后自行配置 WiFi。

. /lib/functions.sh

# disable every radio that exists
for radio in radio0 radio1 radio2; do
    if uci -q get wireless.$radio.type >/dev/null 2>&1; then
        uci -q set wireless.$radio.disabled='1' || true
        uci -q set wireless.$radio.country='CN' || true
        uci -q set wireless.$radio.cell_density='0' || true
    fi
done

# disable generated/default AP interfaces and remove any generated key
for iface in $(uci show wireless 2>/dev/null | sed -n 's/^wireless\.\([a-zA-Z0-9_]*\)\.mode=.*/\1/p' | sort -u); do
    mode=$(uci -q get wireless.$iface.mode 2>/dev/null || echo "")
    if [ "$mode" = "ap" ]; then
        uci -q set wireless.$iface.disabled='1' || true
        uci -q delete wireless.$iface.key 2>/dev/null || true
    fi
done

# no default AP interface; user config only
uci commit wireless

# 不执行 wifi reload,保持射频关闭,刷后手工配置再启用
exit 0
