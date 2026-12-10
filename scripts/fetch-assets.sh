#!/usr/bin/env bash
# Fetch third-party tools and reference firmware into ./downloads (git-ignored),
# pinned to known commits / verified by SHA-256. Nothing here is flashed.
set -euo pipefail
cd "$(dirname "$0")/.."
D=downloads
mkdir -p $D/references $D/recovery $D/firmware

clone() { # name url commit
  [ -d "$D/references/$1" ] || git clone -q --filter=blob:none "$2" "$D/references/$1"
  git -C "$D/references/$1" fetch -q origin "$3" 2>/dev/null || true
  git -C "$D/references/$1" checkout -q "$3"
  echo "ok  $1 @ $3"
}
fetch() { # path url sha256
  [ -f "$1" ] || curl -fL --retry 3 -o "$1" "$2"
  echo "$3  $1" | sha256sum -c -
}

clone t86-carplay-tools         https://github.com/bvlet/t86-carplay-tools.git          72ee868e3e980aa0cb97a02de74656c258d078a9
clone carpuride-w904-firmware   https://github.com/Subbok/carpuride-w904-firmware.git   d84e86578d2dbf7a633a1b5fe9d4031907be485b
clone sunxi-tools               https://github.com/linux-sunxi/sunxi-tools.git          114b51c9b0a34b8bbe70edbb4fc0791a28639810

# FEL boot helper for the recovery SD card (8 KiB, written at 8 KiB offset)
fetch $D/recovery/fel-sdboot.sunxi \
  https://github.com/linux-sunxi/sunxi-tools/raw/114b51c9b0a34b8bbe70edbb4fc0791a28639810/bin/fel-sdboot.sunxi \
  2ccec08a026840571f3804671ba72afae840db27112a43f2b1f122075bc808bc

# RESEARCH ONLY - reference image with the same CPAPAAMC config string. DO NOT FLASH.
fetch $D/firmware/T86B1_1026_1600X600M61_CPAPAAMC_20260323_V1_LT_DXDZ.img \
  https://github.com/Subbok/carpuride-w904-firmware/releases/download/v1.0/T86B1_1026_1600X600M61_CPAPAAMC_20260323_V1_LT_DXDZ.img \
  60fa4483cd56dbd327802f62a88e7f2b1b6dd77d0fd15b088ed055f361156a3c
