#!/bin/sh
# by wood 自用: 插件全部编进固件,首次开机默认关闭;不写死任何网络参数。
# 路由/漫游核心服务不在这里关: dawn umdns wpad network firewall dnsmasq odhcpd
# dropbear rpcd uhttpd cron sysntpd urngd log。
# 2026-12-04: 固件改为通用用途(AP 角色由刷后脚本 wood-ap-setup.sh 设置)。
# 2026-12-04: 只在"全新安装"时关服务;保留配置刷机时不动(和 992 同样的判断)。

# 和 wrt_core/update.sh 的 LAN_ADDR 保持一致(tests/runtime_files.sh 会检查)
WOOD_DEFAULT_LAN='192.168.7.1'

wood_fresh_install() {
    [ -f /etc/wood-setup.done ] && return 1
    lan_ip=$(uci -q get network.lan.ipaddr)
    [ "${lan_ip%%/*}" = "$WOOD_DEFAULT_LAN" ]
}
wood_fresh_install || exit 0

svc_off() {
    if [ -x "/etc/init.d/$1" ]; then
        "/etc/init.d/$1" disable 2>/dev/null || true
        "/etc/init.d/$1" stop 2>/dev/null || true
    fi
}

# 1) 自带 uci "enabled" 开关的服务:只把开关设为 0,保留开机链接,
#    以后在 LuCI 里打开开关、重启后也会自启。找不到开关时退回 svc_off。
#    honk 的开关由它自己的 uci-defaults(90-honk-autostart)设为 0,这里不碰。
uci_off() {
    # $1 = 服务名  $2 = config.section
    if uci -q get "$2" >/dev/null 2>&1; then
        uci -q set "$2.enabled=0"
        uci -q commit "${2%%.*}"
    else
        svc_off "$1"
    fi
}
uci_off miniupnpd upnpd.config
uci_off pbr pbr.config
uci_off nikki nikki.config

# 2) 没有 uci 开关的服务:去掉开机链接并停止。
#    xl2tpd:要用 L2TP 拨号时再打开;statistics = collectd + luci_statistics。
for svc in lucky appfilter oaf vlmcsd p910nd cupsd samba4 wsdd2 usbmuxd xl2tpd \
           iperf3 collectd luci_statistics usbipd avahi-daemon dbus; do
    svc_off "$svc"
done

# 打印 / USB/IP 由刷后脚本决定;默认 CUPS / p910nd / usbipd 都不运行。
exit 0
