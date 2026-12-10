# Herilary / T86 wireless CarPlay display: backup, recovery and diagnosis

Notes and a worked plan for backing up, then investigating, an inexpensive standalone wireless CarPlay display with a built-in dashcam.
It is branded Herilary and part of the **T86** family, probably on an Allwinner V536 or V831 running TinaLinux with SPI-NOR flash.
The symptom is that CarPlay intermittently fails to start, even though Bluetooth and Wi-Fi both show connected on the iPhone.

> **Status:** recovery card written and the display enumerates in FEL mode (`1f3a:efe8`). Next step: `sunxi-fel` from Linux, see HANDOFF-LINUX.md. Everything marked "suspected" in [HANDOFF.md](HANDOFF.md) is unverified.
> Work from a backup of **your own** unit. Different variants are not interchangeable, and a bad flash can brick the display.

## Contents

| File | What it is |
|---|---|
| [HANDOFF.md](HANDOFF.md) | Full task brief: goals, safety rules, phases 1-9 (a brief written for an AI/engineering assistant, readable by humans) |
| [FIRMWARE.md](FIRMWARE.md) | Where to get tools and reference firmware, and why they are linked, not committed |
| [HANDOFF-LINUX.md](HANDOFF-LINUX.md) | Where we stopped: FEL mode confirmed, ready to run `sunxi-fel` from Linux |
| [TROUBLESHOOTING.md](TROUBLESHOOTING.md) | Step-by-step checklist for when CarPlay will not start, with a failure log |
| [RESEARCH.md](RESEARCH.md) | Side questions: who makes the white-label unit, and has anyone repurposed it |
| `scripts/fetch-assets.sh` | Downloads the pinned tools and reference images into `downloads/` and verifies SHA-256 |

## Quick start

```bash
git clone https://github.com/allenbina/herilary-carplay-recovery && cd herilary-carplay-recovery
./scripts/fetch-assets.sh
```

Then follow HANDOFF.md from Phase 1. In short:

1. **Build `sunxi-fel`** from `downloads/references/sunxi-tools` into a local prefix. V831 works on mainline. V536 may need the `thunk_addr` fix from PR #254.
2. **Make the FEL SD card.** Write `fel-sdboot.sunxi` at an 8 KiB offset (`dd bs=1024 seek=8`) to a spare card. Identify the card carefully first, because a wrong `/dev/sdX` destroys data.
3. **Enter FEL.** Power the display off, insert the card, and connect a **USB-A to USB-C** cable to the PC. USB-C to USB-C reportedly does not enumerate. Look for USB ID `1f3a:efe8`.
4. **Identify and read.** `sunxi-fel version`, `sunxi-fel spiflash-info`, then `spiflash-read` the whole flash **twice** and compare. This is read-only.
5. **Analyze offline** with the t86 tools. Check `/etc/udhcpd.conf` for the conflicting `option lease 30` and `option lease 864000` lines. That is a *renewal* bug, so it may not explain a failure to start CarPlay at all.

## Safety rules

- Do not erase or write the display's internal flash during the backup phase.
- Do not flash another vendor's image. Matching config strings do not prove compatibility.
- Do not publish flash dumps, since they contain device identifiers and keys.
- A board in FEL mode is very hard to brick, because FEL lives in the SoC's BootROM.

## Credits

[linux-sunxi/sunxi-tools](https://github.com/linux-sunxi/sunxi-tools),
[bvlet/t86-carplay-tools](https://github.com/bvlet/t86-carplay-tools),
[Subbok/carpuride-w904-firmware](https://github.com/Subbok/carpuride-w904-firmware).

No affiliation with Herilary or any vendor. Provided as-is, at your own risk.
