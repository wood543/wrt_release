#
# by wood 自用: 本固件内核的分离式 BTF(给 honk 这类 CO-RE eBPF 程序用)
#
# 来源: QiuSimons/vmlinux-btf @b417705 (GPL-3.0-or-later),src/ 原样拷贝。
# 改动:
# - DEPENDS 选中 DWARVES,让 OpenWrt 自己编 host 版 pahole(tools/dwarves),
#   不依赖编译机有没有装 dwarves;
# - 只用 staging_dir/host 里的 pahole;
# - 变量改成用到时才求值(=),make defconfig 扫描时工具链还不存在也不报错。
#
# 原理:用目标交叉 gcc 带 -g 把 src/shadow_btf_*.c 按本内核的头文件和 .config
# 编出来(只为了得到 DWARF 类型信息),ld -r 合并后用 pahole 转成 BTF。
# 不改内核、不占内核分区(RE-SS-01 的 KERNEL_SIZE 只剩约 320KB)。
#
# 装到 /usr/lib/debug/boot/vmlinux 和 vmlinux-<uname -r>,libbpf 默认会找这里。

PKG_DIR:=$(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))

include $(TOPDIR)/rules.mk
include $(INCLUDE_DIR)/kernel.mk

PKG_NAME:=vmlinux-btf
PKG_VERSION:=$(LINUX_VERSION)
PKG_RELEASE:=1
PKG_LICENSE:=GPL-2.0-only

include $(INCLUDE_DIR)/package.mk

define Package/vmlinux-btf
  SECTION:=kernel
  CATEGORY:=Kernel
  TITLE:=Detached kernel BTF for CO-RE eBPF programs
  URL:=https://github.com/QiuSimons/vmlinux-btf
  DEPENDS:=+@DWARVES
endef

define Package/vmlinux-btf/description
 Detached BTF of this firmware's kernel, generated from the kernel headers and
 .config with pahole. Lets CO-RE eBPF programs (honk, dae) run on a kernel
 built without CONFIG_DEBUG_INFO_BTF.
endef

BTF_CC = $(if $(TARGET_CC_NOCACHE),$(TARGET_CC_NOCACHE),$(TARGET_CROSS)gcc)
BTF_PAHOLE = $(STAGING_DIR_HOST)/bin/pahole
KERNEL_RELEASE = $(if $(wildcard $(LINUX_DIR)/include/config/kernel.release),$(shell cat $(LINUX_DIR)/include/config/kernel.release),$(LINUX_VERSION))

BTF_CFLAGS = \
	-nostdinc \
	-isystem $(shell $(BTF_CC) -print-file-name=include) \
	-D__KERNEL__ \
	-include $(LINUX_DIR)/include/linux/kconfig.h \
	$(if $(wildcard $(LINUX_DIR)/include/linux/compiler-version.h),-include $(LINUX_DIR)/include/linux/compiler-version.h) \
	$(if $(wildcard $(LINUX_DIR)/include/linux/compiler_types.h),-include $(LINUX_DIR)/include/linux/compiler_types.h) \
	-I$(LINUX_DIR)/arch/$(LINUX_KARCH)/include \
	-I$(LINUX_DIR)/arch/$(LINUX_KARCH)/include/generated \
	-I$(LINUX_DIR)/include \
	-I$(LINUX_DIR)/include/generated \
	-I$(LINUX_DIR)/arch/$(LINUX_KARCH)/include/uapi \
	-I$(LINUX_DIR)/arch/$(LINUX_KARCH)/include/generated/uapi \
	-I$(LINUX_DIR)/include/uapi \
	-I$(LINUX_DIR)/include/generated/uapi \
	-I$(LINUX_DIR) \
	$(filter -m% -march=% -mcpu=% -mtune=% -EB -EL,$(TARGET_CFLAGS)) \
	-std=gnu11 -funsigned-char -fshort-wchar -fno-common -fno-PIE \
	-O2 -g -gdwarf-4 -fno-eliminate-unused-debug-types \
	-Wno-error -Wno-unused-function -Wno-unused-variable

define Build/Prepare
	rm -rf $(PKG_BUILD_DIR)
	mkdir -p $(PKG_BUILD_DIR)
	$(CP) $(PKG_DIR)/src/* $(PKG_BUILD_DIR)/
endef

define Build/Configure
endef

define Build/Compile
	@if [ ! -f "$(LINUX_DIR)/include/generated/autoconf.h" ]; then \
		echo "vmlinux-btf: kernel headers not found in $(LINUX_DIR)"; \
		exit 1; \
	fi
	@if ! $(BTF_PAHOLE) --version >/dev/null 2>&1; then \
		echo "vmlinux-btf: $(BTF_PAHOLE) missing (CONFIG_DWARVES / tools/dwarves)"; \
		exit 1; \
	fi
	$(BTF_CC) $(BTF_CFLAGS) -c $(PKG_BUILD_DIR)/shadow_btf_core.c -o $(PKG_BUILD_DIR)/shadow_btf_core.o
	-$(BTF_CC) $(BTF_CFLAGS) -c $(PKG_BUILD_DIR)/shadow_btf_modules.c -o $(PKG_BUILD_DIR)/shadow_btf_modules.o 2>/dev/null
	-$(BTF_CC) $(BTF_CFLAGS) -c $(PKG_BUILD_DIR)/shadow_btf_private.c -o $(PKG_BUILD_DIR)/shadow_btf_private.o 2>/dev/null
	$(TARGET_CROSS)ld -r -o $(PKG_BUILD_DIR)/shadow_btf.o $(PKG_BUILD_DIR)/shadow_btf_*.o
	$(BTF_PAHOLE) --btf_encode_detached=$(PKG_BUILD_DIR)/vmlinux-btf $(PKG_BUILD_DIR)/shadow_btf.o
	test -s $(PKG_BUILD_DIR)/vmlinux-btf
	test "$$$$(od -An -tx1 -N2 $(PKG_BUILD_DIR)/vmlinux-btf | tr -d ' \n')" = "9feb"
	$(BTF_PAHOLE) -C sk_buff $(PKG_BUILD_DIR)/shadow_btf.o >/dev/null
	echo "$(KERNEL_RELEASE)" > $(PKG_BUILD_DIR)/kernel.release
endef

define Package/vmlinux-btf/install
	$(INSTALL_DIR) $(1)/usr/lib/debug/boot
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/vmlinux-btf $(1)/usr/lib/debug/boot/vmlinux
	$(LN) vmlinux $(1)/usr/lib/debug/boot/vmlinux-$$$$(cat $(PKG_BUILD_DIR)/kernel.release)
endef

$(eval $(call BuildPackage,vmlinux-btf))
