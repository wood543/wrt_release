#!/bin/sh
# /etc/uci-defaults/992_set-wifi-uci.sh
# by wood 自用: 不内置任何 WiFi 密码;全新安装时 WiFi 默认关闭。
# - 只在"全新安装"时动手(LAN 还是固件默认地址、也没跑过 wood-ap-setup.sh);
#   保留配置刷机 / 从别的固件带配置刷过来时什么都不改(2026-12-04 .231 事故)。
# - .231/.232(jdcloud,re-ss-01):默认 SSID 5G = AX1800-5G,2.4G = AX1800;
#   加密 psk2、没有密码、禁用。启用前在 LuCI 或 wood-ap-setup.sh 里填密码。
# - .233(jdcloud,re-cs-02):保留 HomeAG-OPN(不能停);其余生成的 AP 关闭。

# 和 wrt_core/update.sh 的 LAN_ADDR 保持一致(tests/runtime_files.sh 会检查)
WOOD_DEFAULT_LAN='192.168.7.1'

wood_fresh_install() {
    [ -f /etc/wood-setup.done ] && return 1
    lan_ip=$(uci -q get network.lan.ipaddr)
    [ "${lan_ip%%/*}" = "$WOOD_DEFAULT_LAN" ]
}
wood_fresh_install || exit 0

board_name=$(cat /tmp/sysinfo/board_name 2>/dev/null || echo unknown)

# 射频:关闭、CN
for radio in $(uci -q show wireless | sed -n 's/^wireless\.\([^.=]*\)=wifi-device$/\1/p'); do
    # .233 HomeAG-OPN 用 radio2,不能停
    if [ "$board_name" = "jdcloud,re-cs-02" ] && [ "$radio" = "radio2" ]; then
        uci -q set wireless.$radio.country='CN'
        uci -q set wireless.$radio.cell_density='0'
        continue
    fi
    uci -q set wireless.$radio.disabled='1'
    uci -q set wireless.$radio.country='CN'
    uci -q set wireless.$radio.cell_density='0'
done

# AP:关闭、删掉生成的密码;re-ss-01 改成默认名称
for iface in $(uci -q show wireless | sed -n 's/^wireless\.\([^.=]*\)=wifi-iface$/\1/p'); do
    [ "$(uci -q get wireless.$iface.mode)" = "ap" ] || continue
    if [ "$board_name" = "jdcloud,re-cs-02" ] && [ "$iface" = "HomeAG-OPN" ]; then
        continue
    fi
    if [ "$board_name" = "jdcloud,re-ss-01" ]; then
        band=$(uci -q get wireless."$(uci -q get wireless.$iface.device)".band)
        case "$band" in
            5g) uci -q set wireless.$iface.ssid='AX1800-5G' ;;
            2g) uci -q set wireless.$iface.ssid='AX1800' ;;
        esac
        uci -q set wireless.$iface.encryption='psk2'
    fi
    uci -q set wireless.$iface.disabled='1'
    uci -q delete wireless.$iface.key
done

uci commit wireless

# 不执行 wifi reload;刷后用 wood-ap-setup.sh 或 LuCI 填密码再启用
exit 0
