#!/usr/bin/env bash
# 系统默认设置与初始 distfeeds。

fix_default_set() {
    # 替换默认主题依赖，并注入系统设置和目标平台通用补丁。
    if [ -d "$BUILD_DIR/feeds/luci/collections/" ]; then
        find "$BUILD_DIR/feeds/luci/collections/" -type f -name "Makefile" -exec sed -i "s/luci-theme-bootstrap/luci-theme-$THEME_SET/g" {} \;
    fi

    install -Dm544 "$BASE_PATH/files/uci-defaults/991_custom_settings" "$BUILD_DIR/package/base-files/files/etc/uci-defaults/991_custom_settings"
    local wifi_defaults_path="$BUILD_DIR/package/base-files/files/etc/uci-defaults/992_set-wifi-uci.sh"
    if is_vikingyfy_owrt_build; then
    # VIKINGYFY owrt uses /sbin/wifi config --hotplug and may not have
    # ubus call network.wireless retry. Do not require the old 10-wifi-detect form.
    # Install 992 as a normal uci-defaults script after first-boot wireless generation;
    # our 992 disables radios/APs and removes generated keys.
    install -Dm544 "$BASE_PATH/files/uci-defaults/992_set-wifi-uci.sh" "$wifi_defaults_path"
else
    install -Dm544 "$BASE_PATH/files/uci-defaults/992_set-wifi-uci.sh" "$wifi_defaults_path"
fi

# by wood 自用: 993 remote feeds + label; 994 plugins disabled
install -Dm544 "$BASE_PATH/files/uci-defaults/993_clear_remote_feeds.sh" "$BUILD_DIR/package/base-files/files/etc/uci-defaults/993_clear_remote_feeds.sh"
install -Dm544 "$BASE_PATH/files/uci-defaults/994_disable_plugin_services.sh" "$BUILD_DIR/package/base-files/files/etc/uci-defaults/994_disable_plugin_services.sh"
# by wood 自用 2026-12-04: root 无密码时交互登录强制改密;USB/IP 通用热插拔绑定(列表为空/usbipd 未启用时不动作)
install -Dm644 "$BASE_PATH/files/profile.d/99-wood-force-passwd.sh" "$BUILD_DIR/package/base-files/files/etc/profile.d/99-wood-force-passwd.sh"
install -Dm644 "$BASE_PATH/files/hotplug/90-usbip-autobind" "$BUILD_DIR/package/base-files/files/etc/hotplug.d/usb/90-usbip-autobind"

    if [ -f "$BUILD_DIR/package/emortal/autocore/files/tempinfo" ]; then
        if [ -f "$BASE_PATH/files/misc/tempinfo" ]; then
            \cp -f "$BASE_PATH/files/misc/tempinfo" "$BUILD_DIR/package/emortal/autocore/files/tempinfo"
        fi
    fi
}

install_opkg_distfeeds() {
    local emortal_def_dir="$BUILD_DIR/package/emortal/default-settings"
    local distfeeds_conf="$emortal_def_dir/files/99-distfeeds.conf"

    if [ -d "$emortal_def_dir" ] && [ ! -f "$distfeeds_conf" ]; then
        cat <<'EOF' >"$distfeeds_conf"
src/gz openwrt_base https://downloads.immortalwrt.org/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/base/
src/gz openwrt_luci https://downloads.immortalwrt.org/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/luci/
src/gz openwrt_packages https://downloads.immortalwrt.org/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/packages/
src/gz openwrt_routing https://downloads.immortalwrt.org/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/routing/
src/gz openwrt_telephony https://downloads.immortalwrt.org/releases/24.10-SNAPSHOT/packages/aarch64_cortex-a53/telephony/
EOF

        sed -i "/define Package\/default-settings\/install/a\\
\\t\$(INSTALL_DIR) \$(1)/etc\\n\
\t\$(INSTALL_DATA) ./files/99-distfeeds.conf \$(1)/etc/99-distfeeds.conf\n" $emortal_def_dir/Makefile

        sed -i "/exit 0/i\\
[ -f \'/etc/99-distfeeds.conf\' ] && mv \'/etc/99-distfeeds.conf\' \'/etc/opkg/distfeeds.conf\'\n\
sed -ri \'/check_signature/s@^[^#]@#&@\' /etc/opkg.conf\n" $emortal_def_dir/files/99-default-settings
    fi
}
