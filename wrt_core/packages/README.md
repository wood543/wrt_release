# wrt_core/packages — by wood 自用

构建时 `install_custom_feed` 会把这里每个带 Makefile 的目录原样拷进 `custom_feed`;
只有 `.config` 选中(见 `deconfig/fragments/honk.config`)才会编译。

| 目录 | 来源 | 许可证 | 说明 |
|---|---|---|---|
| `honk/` | 自写包装;`files/` 取自 [daeuniverse/openwrt-packages](https://github.com/daeuniverse/openwrt-packages) `honk/files` @`2feceac` | GPL-3.0-only(honk) | 下载官方 `25.12.6-honk-0.1.0_beta7-aarch64_cortex-a53.apk`(sha256 锁定),用 `extract-apk-payload.py` 取出 `honk-core` 和 LICENSE(sha256 锁定)后重新打包 |
| `vmlinux-btf/` | [QiuSimons/vmlinux-btf](https://github.com/QiuSimons/vmlinux-btf) @`b417705`,`src/` 原样拷贝,Makefile 有改动(见文件头) | GPL-3.0-or-later(包),BTF 本身 GPL-2.0-only | 构建时用本内核头文件 + host pahole 生成分离式 BTF |
| `luci-app-honk/` | daeuniverse/openwrt-packages @`2feceac`,原样拷贝 | GPL-3.0-or-later | honk 的 LuCI 页面 |
| `luci-lib-daeuniverse/` | daeuniverse/openwrt-packages @`2feceac`,原样拷贝 | GPL-3.0-or-later | luci-app-honk / luci-app-dae 共用的页面库 |

## 升级 honk

1. 在 daeuniverse/openwrt-packages 的 Releases 找新版本的 `aarch64_cortex-a53` honk apk;
2. 改 `honk/Makefile` 的 `PKG_VERSION`、`HONK_RELEASE_TAG`、`PKG_SOURCE`、`PKG_HASH`、`HONK_CORE_SHA256`;
3. 用同一提交的 `honk/files/*`、`luci-app-honk/`、`luci-lib-daeuniverse/` 覆盖这里的文件;
4. 本地先跑 `python3 -I honk/extract-apk-payload.py <apk> /tmp/x <sha256>` 确认能取出。
