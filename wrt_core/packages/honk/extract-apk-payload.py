#!/usr/bin/env python3
# by wood 自用: 从 apk v3 包里取出 honk-core 和 LICENSE(只用标准库)
#
# 用法: extract-apk-payload.py <honk.apk> <输出目录> <honk-core 的 sha256>
#
# apk v3 = "ADBd" + raw deflate 压缩的 ADB 数据,解压后以 "ADB." + 4 字节
# schema 开头,后面是 8 字节对齐的块:uint32 头(高 2 位类型,低 30 位
# 含头的长度;类型 3 为扩展头,真实类型在低 30 位,64 位长度在 +8)。
# 类型 2 是 DATA 块:8 字节(路径号/文件号)之后就是文件内容。
# honk 包里最大的 DATA 块是 honk-core,以 "GNU GENERAL PUBLIC LICENSE"
# 开头的块是 LICENSE。结果用 sha256 核对,不对就失败。

import hashlib
import os
import struct
import sys
import zlib


def die(msg):
    sys.stderr.write("extract-apk-payload: %s\n" % msg)
    sys.exit(1)


def data_blocks(path):
    raw = open(path, "rb").read()
    if raw[:4] == b"ADBd":
        d = zlib.decompressobj(-15).decompress(raw[4:])
    elif raw[:4] == b"ADB.":
        d = raw
    else:
        die("%s is not an apk v3 package" % path)
    if d[:4] != b"ADB.":
        die("unexpected ADB header %r" % d[:4])
    off = 8
    out = []
    while off + 4 <= len(d):
        (ts,) = struct.unpack_from("<I", d, off)
        btype, size, hlen = ts >> 30, ts & 0x3FFFFFFF, 4
        if btype == 3:
            btype = ts & 0x3FFFFFFF
            (size,) = struct.unpack_from("<Q", d, off + 8)
            hlen = 16
        if size < hlen or off + size > len(d):
            die("broken block at offset %d" % off)
        if btype == 2:
            out.append(d[off + hlen + 8: off + size])
        off += (size + 7) & ~7
    return out


def main():
    if len(sys.argv) != 4:
        die("usage: extract-apk-payload.py <apk> <outdir> <sha256>")
    apk, outdir, want = sys.argv[1], sys.argv[2], sys.argv[3].lower()
    blocks = data_blocks(apk)
    if not blocks:
        die("no data blocks in %s" % apk)

    core = max(blocks, key=len)
    if core[:4] != b"\x7fELF":
        die("largest payload is not an ELF file")
    got = hashlib.sha256(core).hexdigest()
    if got != want:
        die("honk-core sha256 %s, expected %s" % (got, want))

    lic = [b for b in blocks if b.lstrip().startswith(b"GNU GENERAL PUBLIC LICENSE")]
    if len(lic) != 1:
        die("expected one GPL license text, found %d" % len(lic))

    os.makedirs(outdir, exist_ok=True)
    with open(os.path.join(outdir, "honk-core"), "wb") as f:
        f.write(core)
    os.chmod(os.path.join(outdir, "honk-core"), 0o755)
    with open(os.path.join(outdir, "LICENSE"), "wb") as f:
        f.write(lic[0])
    print("honk-core %d bytes, sha256 ok; LICENSE %d bytes" % (len(core), len(lic[0])))


if __name__ == "__main__":
    main()
