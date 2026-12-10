# Hardware: confirmed vs. unverified

Source: FEL session 2026-12-09 (logs/fel-*.txt) and the flash dump (backups/MANIFEST.txt).

## Confirmed

| Item | Value | Evidence |
|---|---|---|
| SoC | Allwinner **V831** (`soc=00001817`) | `sunxi-fel version` |
| BootROM FEL USB ID | `1f3a:efe8` | lsusb |
| FEL scratchpad | `0x27e00` | `sunxi-fel version` |
| Flash | SPI-NOR, Eon (`1Ch`), model `70h`, **16 MiB** (16777216 bytes) | `sunxi-fel spiflash-info` |
| FEL connection | USB-A to USB-C data cable, bus-powered, FEL SD card inserted | Windows + Linux sessions |
| Read time | ~1m54s per full 16 MiB read | logs/spiflash-read-*.txt |
| OS | TinaLinux 3.5.1 (`tina.jenkins.20231009.211451`, target `v533-tccdr`) | /etc/openwrt_release |
| Kernel | Linux 4.9.118 | /lib/modules/4.9.118 |
| Wi-Fi / BT module | AMPAK **AP6334** (Broadcom BCM4334), `bcmdhd` driver, 5 GHz AP on channel 36 | extrootfs/etc/firmware/ap6334, hostapd.conf |
| Camera sensor driver | `gc2093_mipi.ko` present (GalaxyCore GC2093) | rootfs modules |
| Other drivers | `tp9950.ko` (analog camera decoder), `da380.ko` (accelerometer/G-sensor), `ltr303als.ko` (light sensor) | rootfs modules |
| Main app | `sdvcam` (dashcam/UI), CarPlay via `lylinkapp` + `mdnsd`, supervised by `tc_daemon` | S12app, tc_daemon strings |

## Flash layout (from the DTB at 0x19c00; offsets in 512-byte sectors + 0x4C000 base)

| Partition | Start | Size | Content |
|---|---|---|---|
| boot0 | 0x0000000 | | `eGON.BT0` |
| boot_package | 0x0010000 | | `sunxi-package` (U-Boot, DTB at 0x19c00) |
| boot | 0x0050000 | 2624 KiB | Android boot image (kernel) |
| rootfs | 0x02E0000 | 2624 KiB | squashfs (vendor-obfuscated superblock) |
| extrootfs | 0x0570000 | 1024 KiB | squashfs: Wi-Fi/BT firmware + driver |
| extend | 0x0670000 | 9024 KiB | squashfs: /usr apps and libs |
| overlay | 0x0F40000 | 512 KiB | jffs2 (writable; holds settings, BT pairings, CarPlay key) |
| bootlogo | 0x0FC0000 | 128 KiB | JPEG |
| misc | 0x0FE0000 | 64 KiB | |
| UDISK | 0x0FF0000 | 64 KiB | |

## Still unverified

- Board revision name (the t86 reference unit is `T86_V213`; not yet found in this dump).
- Whether the "M35" panel/variant string appears anywhere in the dump.
- Serial console (UART) pins.
