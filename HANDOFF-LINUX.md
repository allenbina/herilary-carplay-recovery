# Handoff to the Linux laptop: continue from FEL detected

This continues [HANDOFF.md](HANDOFF.md). Read that first. Its **safety rules (section 6) and read-only scope still apply in full**.
This file only records what has already happened and what changed.

## State right now

| Item | Status |
|---|---|
| Repo, tools and reference firmware | Done. Run `./scripts/fetch-assets.sh` on this machine to get them (pins and hashes are in the script) |
| Phase 2: FEL recovery SD card | **Already written** from Windows with `fel-sdboot.sunxi` (sha256 `2ccec08a026840571f3804671ba72afae840db27112a43f2b1f122075bc808bc`) at 8 KiB offset. The card is a repurposed 32 GB microSD. Its old content (a Raspberry Pi boot setup) was overwritten and nobody cares about it. **Do not rewrite it**, and **do not format it**. |
| Phase 3: FEL detection | **Done on Windows.** The display, with the card inserted and a USB-A to USB-C cable, enumerated as `USB\VID_1F3A&PID_EFE8` with the screen black. This is the expected FEL ID. Windows had no driver for it. |
| Phase 4 onward | **Not started.** `sunxi-fel` has not been run against the device. Nothing has been read from or written to the display's flash. |

So: **skip Phase 2** and go straight to Phase 3's connection, then Phase 4.

## What to do on the Linux laptop

1. Physical: leave the recovery card in the display. Plug the display into this laptop with the **USB-A to USB-C data cable**. USB-C to USB-C did not power it, because the display likely lacks CC resistors, so it never gets VBUS from a C port. Do not connect a second power source.
2. Confirm it is detected: `lsusb | grep 1f3a` should show `1f3a:efe8`. If it does not, the unit may have left FEL. Unplug it, check that the card is seated, and replug.
3. Clone and fetch: `./scripts/fetch-assets.sh`.
4. Build `sunxi-fel` into the project, not the system:
   ```bash
   sudo apt install build-essential pkg-config libusb-1.0-0-dev zlib1g-dev libfdt-dev
   make -C downloads/references/sunxi-tools sunxi-fel
   ```
   Use `sudo` for the USB access, or add a udev rule for `1f3a:efe8`.
5. Read-only identification:
   ```bash
   sudo downloads/references/sunxi-tools/sunxi-fel version
   sudo downloads/references/sunxi-tools/sunxi-fel spiflash-info
   ```
   Save the complete output in `logs/`. Expected `soc=00001817` (V831) or `00001816` (V536), which is **unverified**. The t86 README says V831 works on mainline and V536 may need the `thunk_addr` fix from sunxi-tools PR #254.
6. Only after the chip, flash vendor, JEDEC ID and capacity are confirmed, run `spiflash-read` for the **full** capacity, **twice**, and compare as described in HANDOFF.md section 12. Do not assume 16 MiB.
7. Follow HANDOFF.md section 13 to return the display to normal use: unplug, remove the card, power on normally, confirm CarPlay and the dashcam still work.

## Cautions

- The display only stays in FEL while it is powered with the card in. Leave it connected.
- If `sunxi-fel` fails, keep the exact error and investigate. See HANDOFF.md section 11.
- Keep the flash dump private. Put it in `backups/` (git-ignored), never in a commit.
- Do not flash anything. The EV Sportline and Carpuride images in `downloads/firmware/` are research-only references.

## Notes carried over

- Our unit is on firmware `20231010`. EV Sportline's page says the `20240123` release fixes an iOS 17.2+ Wi-Fi connection problem, and it is relevant to these symptoms. That image is emailed to the buyer and cannot be fetched automatically. Compare it against our dump offline after the backup is done.
- Check `/etc/udhcpd.conf` in the dump for the two conflicting `option lease` lines, as in HANDOFF.md section 15. That is a renewal defect and may not explain failures to start a session.
