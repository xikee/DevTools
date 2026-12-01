#!/bin/bash
# 从 Swift 矢量稿生成 PNG 和 ICNS，仅使用 macOS 自带绘图与打包工具。
set -euo pipefail
cd "$(dirname "$0")"

WORK="$(mktemp -d "${TMPDIR:-/tmp}/devtools-icon.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
SQUARE="$WORK/icon-1024-square.png"
MASTER="$WORK/icon-1024.png"
ICONSET="$WORK/AppIcon.iconset"
mkdir "$ICONSET"

xcrun swift "draw-square.swift" "$SQUARE"
xcrun swift "round-icon.swift" "$SQUARE" "$MASTER"

# 生成 16 → 1024 全尺寸 iconset。

sips -z 16   16   "$MASTER" --out "$ICONSET/icon_16x16.png"      >/dev/null
sips -z 32   32   "$MASTER" --out "$ICONSET/icon_16x16@2x.png"   >/dev/null
sips -z 32   32   "$MASTER" --out "$ICONSET/icon_32x32.png"      >/dev/null
sips -z 64   64   "$MASTER" --out "$ICONSET/icon_32x32@2x.png"   >/dev/null
sips -z 128  128  "$MASTER" --out "$ICONSET/icon_128x128.png"    >/dev/null
sips -z 256  256  "$MASTER" --out "$ICONSET/icon_128x128@2x.png" >/dev/null
sips -z 256  256  "$MASTER" --out "$ICONSET/icon_256x256.png"    >/dev/null
sips -z 512  512  "$MASTER" --out "$ICONSET/icon_256x256@2x.png" >/dev/null
sips -z 512  512  "$MASTER" --out "$ICONSET/icon_512x512.png"    >/dev/null
cp "$MASTER" "$ICONSET/icon_512x512@2x.png"

# 全部生成成功后再更新仓库中的预览图和打包资源。
iconutil -c icns "$ICONSET" -o "$WORK/AppIcon.icns"
cp "$SQUARE" "$MASTER" "$WORK/AppIcon.icns" .
printf '已生成 icon-1024-square.png、icon-1024.png 和 AppIcon.icns\n'
