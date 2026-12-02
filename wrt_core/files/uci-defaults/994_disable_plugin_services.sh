#!/bin/sh
# by wood 自用: all plugin services default disabled; no hardcoded network.
# Core roaming/network services are NOT disabled: dawn umdns wpad network firewall dnsmasq dropbear rpcd uhttpd cron sysntpd urngd log.

for svc in lucky appfilter oaf vlmcsd p910nd cupsd samba4 wsdd2 passwall nikki dae honk usbmuxd xl2tpd iperf3 collectd usbipd; do
    if [ -x "/etc/init.d/$svc" ]; then
        /etc/init.d/$svc disable 2>/dev/null || true
        /etc/init.d/$svc stop 2>/dev/null || true
    fi
done

# Printing/USB/IP exclusivity is manual; do not leave CUPS/p910nd/usbipd running.
exit 0
