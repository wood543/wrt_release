#
# by wood 自用: honk (https://github.com/daeuniverse/honk) 预编译包装
#
# honk-core 是 Rust + eBPF 程序,在 OpenWrt 里从源码编需要 nightly Rust、
# BoringSSL 等整套工具链,这里不编,而是直接用 daeuniverse 官方发布的
# aarch64_cortex-a53 apk(用 OpenWrt 25.12 SDK 编,musl + libstdc++,
# 只依赖架构,不依赖内核版本),取出 honk-core 再按本固件重新打包。
#
# - 下载文件和取出的 honk-core 都用 sha256 锁死,换版本要同时改三个值。
# - init / uci / uci-defaults / config.dae 来自 daeuniverse/openwrt-packages
#   @2feceac(honk 0.1.0_beta7),与 apk 里的文件逐字节相同。
# - 默认不启动:uci-defaults 在新固件首次开机把 honk.config.enabled 设为 0,
#   开机链接保留,以后在 LuCI 打开"开机启动"开关即可。
# - honk 与 dae 不能同时运行;honk 目前是 alpha,不建议当主力。
#
# License: GPL-3.0-only (honk)

PKG_DIR:=$(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))

include $(TOPDIR)/rules.mk

PKG_NAME:=honk
PKG_VERSION:=0.1.0_beta7
PKG_RELEASE:=1

HONK_RELEASE_TAG:=openwrt-25.12.6-6.12.112-20261125
PKG_SOURCE:=25.12.6-honk-$(PKG_VERSION)-aarch64_cortex-a53.apk
PKG_SOURCE_URL:=https://github.com/daeuniverse/openwrt-packages/releases/download/$(HONK_RELEASE_TAG)/
PKG_HASH:=c9efe420f50d23c6a1c8507cca1990089f75f9471840937ab5da41b62f07640d
# apk 里最大的数据块就是 honk-core;取出后再核对一次
HONK_CORE_SHA256:=b0f6296dea0f4516f32f2e430d120bcfd6e6686d67391ccbe6ebbb359f834a7f

PKG_LICENSE:=GPL-3.0-only
PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)-$(PKG_VERSION)

include $(INCLUDE_DIR)/package.mk

define Package/honk
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Web Servers/Proxies
  TITLE:=eBPF transparent proxy engine (honk-core, prebuilt)
  URL:=https://github.com/daeuniverse/honk
  LICENSE:=GPL-3.0-only
  # 预编译二进制只有 aarch64 版
  DEPENDS:=@aarch64 +libstdcpp +kmod-veth +kmod-sched-core +kmod-sched-bpf \
           +kmod-nft-core +kmod-nft-queue +kmod-nfnetlink-queue \
           +kmod-nf-conntrack +vmlinux-btf +v2ray-geoip +v2ray-geosite
endef

define Package/honk/description
 honk is an eBPF transparent proxy engine from the dae team. This package
 repackages the official aarch64_cortex-a53 build of honk-core (Clash API,
 native API and the embedded doona dashboard). Kernel BTF comes from
 vmlinux-btf. Disabled by default.
endef

define Package/honk/conffiles
/etc/config/honk
/etc/honk/config.dae
endef

define Build/Prepare
	rm -rf $(PKG_BUILD_DIR)
	mkdir -p $(PKG_BUILD_DIR)
	$(PYTHON) -I $(PKG_DIR)/extract-apk-payload.py \
		"$(DL_DIR)/$(PKG_SOURCE)" "$(PKG_BUILD_DIR)" "$(HONK_CORE_SHA256)"
endef

define Build/Configure
endef

define Build/Compile
endef

define Package/honk/preinst
#!/bin/sh
[ -z "$${IPKG_INSTROOT}" ] || exit 0
enabled="$$(uci -q get honk.config.enabled)"
[ -z "$$enabled" ] || echo "$$enabled" > /tmp/honk-autostart
exit 0
endef

define Package/honk/postinst
#!/bin/sh
[ -z "$${IPKG_INSTROOT}" ] || exit 0
case "$$(uci -q get honk.config.enabled)" in
1|on|true|yes|enabled) /etc/init.d/honk restart ;;
esac
exit 0
endef

define Package/honk/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/honk-core $(1)/usr/bin/honk-core
	$(INSTALL_DIR) $(1)/usr/share/licenses/honk
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/LICENSE $(1)/usr/share/licenses/honk/LICENSE
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) $(PKG_DIR)/files/honk.init $(1)/etc/init.d/honk
	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_CONF) $(PKG_DIR)/files/honk.config $(1)/etc/config/honk
	$(INSTALL_DIR) $(1)/etc/uci-defaults
	$(INSTALL_BIN) $(PKG_DIR)/files/honk.uci-defaults $(1)/etc/uci-defaults/90-honk-autostart
	$(INSTALL_DIR) $(1)/etc/honk
	$(INSTALL_CONF) $(PKG_DIR)/files/config.dae $(1)/etc/honk/config.dae
	$(INSTALL_DIR) $(1)/lib/upgrade/keep.d
	printf '%s\n' '/etc/honk/data/' > $(1)/lib/upgrade/keep.d/honk
	$(INSTALL_DIR) $(1)/usr/share/honk
	$(LN) ../v2ray/geoip.dat $(1)/usr/share/honk/geoip.dat
	$(LN) ../v2ray/geosite.dat $(1)/usr/share/honk/geosite.dat
endef

$(eval $(call BuildPackage,honk))
