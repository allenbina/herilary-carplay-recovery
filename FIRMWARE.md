# Firmware and tool sources

**Policy:** this repo links to third-party files and pins them by commit or SHA-256. It does not redistribute them.
Vendor firmware is copyrighted, and the Carpuride mirror's own NOTICE says it is the vendor's property.
`scripts/fetch-assets.sh` downloads everything into `downloads/` (git-ignored) and verifies the hashes.

| Item | Source | Pin | Use |
|---|---|---|---|
| sunxi-tools (`sunxi-fel`, `fel-sdboot.sunxi`) | https://github.com/linux-sunxi/sunxi-tools | `114b51c` | Build `sunxi-fel`; FEL boot image for the SD card |
| t86-carplay-tools | https://github.com/bvlet/t86-carplay-tools | `72ee868` | Read-only Python analysis tools (`imgscan.py`, `imgunpack.py`, `sqfix.py`, ...), DHCP-lease write-up |
| carpuride-w904-firmware | https://github.com/Subbok/carpuride-w904-firmware | `d84e865` | CPAPAAMC/T86B1 hardware notes, FEL recovery guide |
| `fel-sdboot.sunxi` (8192 B) | sunxi-tools `bin/` | sha256 `2ccec08a…c0f55` is in the script | SD card FEL helper |
| `T86B1_…CPAPAAMC_20260323…DXDZ.img` (23.9 MB, IMAGEWTY) | Carpuride-W904 repo release v1.0 | sha256 in the script | **Research only, do not flash.** |

## Not downloadable automatically

- **EV Sportline `…CPAPAAMC_20240123…img`**: https://evsportline.com/pages/team-1ev-smart-dash-screen-firmware-updates
  The page says to register with the purchase email and the file is emailed to you. Fetch it by hand if you want it.
  The page says it fixes a Wi-Fi connection problem on iOS 17.2+ (AirPlay).
  Our unit is on 20231010, so that is worth reading, but it stays research-only until the backup is done.

## Why not commit the firmware

- Licensing: the images belong to the vendor.
- Size: tens of MB each, and git history keeps them forever.
- Privacy: a dump of *your own* device holds keys, a Bluetooth MAC and other identifiers (see the t86 README).
  `backups/` is git-ignored for that reason. Never publish a dump.
