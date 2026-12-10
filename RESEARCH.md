# Research notes: who makes this, and has anyone repurposed it?

Side questions raised during the investigation. Nothing here changes the device. Dated 2026-12-09.

## Who actually makes it (white-label source)

**Not identified yet.** The firmware names no manufacturer. The extracted dump shows:

- **SDK:** Allwinner TinaLinux 3.5.1 (`tina.jenkins.20231009.211451`, target `v533-tccdr`). `/etc/device_info` says only `allwinnertech`.
- **Project:** `img_config.cfg` has `board=tccdr`, `patch=tccdr-1600x600m35_cpapaamc`, branch `public-t86b_1026`. So "T86B" is the ODM's own product name, and one factory codebase serves many brands.
- **Branding is a setting:** `setting.lua` has `bluetooth_sink_base_name = "Herilary-"`, `wifiap_carlink_base_ssid = "CarLink-"`, `cast_hu_name = "SmartScreen"`, and an empty `project_brand_name`. Carpuride, EV Sportline's Team 1EV and Herilary evidently share this code.
- **CarPlay stack:** a closed set called `lylinkapp`, `liblylink*` and `libcarplay.so`, with an MFi config. The maker of that middleware is unknown. A web search for "lylink" found nothing.
- **No company names:** none in the binaries, and the USB gadget strings are SDK defaults (`Allwinner`, `Tina`, `Android`; IDs `1f3a`, `18d1`, `0525`).

**Ways to find it:** the FCC ID on the unit's label or box (the grantee is usually the real manufacturer), the PCB silkscreen, and strings in EV Sportline's `M35` image.

## Has anyone repurposed it (second screen, custom use)?

**Not that we found.** Two web searches turned up no second-screen or repurposing work for the T86, Carpuride W901/W903/W904, Jansite or Herilary screens.

Related prior art:

- [bvlet/t86-carplay-tools](https://github.com/bvlet/t86-carplay-tools): analysis tools, the DHCP-lease fix, and an opt-in `optional-backdoor/` init hook that runs `carplay-custom.sh` from an SD card at boot. This is the closest thing to a custom-use entry point.
- [Subbok/carpuride-w904-firmware](https://github.com/Subbok/carpuride-w904-firmware): variant notes and FEL brick recovery.
- [Medium: root on a $50 CarPlay dongle](https://medium.com/@louis-e/from-wi-fi-access-to-root-reverse-engineering-a-50-carplay-dongle-a3fbeeeb0be9): Allwinner V831 with 16 MB SPI flash. A different, headless product, but the method is similar.
- [Hackaday: reverse engineering an F133D1S device](https://hackaday.io/project/205793-reverse-engineering-f133d1s-device): a related Allwinner head unit with unprotected, easily read SPI flash.

Hints in our firmware (unverified): USB gadget modes `adb`, `rndis`, `mtp` and mass storage, and an `RTSP-` hotspot setting for streaming dashcam video. Whether any of these is reachable on a real unit has not been tested. Any custom-use work means writing to the overlay, so it is a separate project that needs explicit approval after the CarPlay fix.

## Offline comparison: public M35 image vs. our dump (2026-12-09)

Image: `T86B1_1026_1600X600M35_CPAPAAMC_20240605_V1_SH_BLACKBOXMYCAR.img` (22.7 MB, sha256 `b3861ca8…fc8c0`), from the public Google Drive folder linked in the XDA thread "T86B1 Wireless Android Auto / Carplay Display Firmware Flash". It was unpacked read-only. Nothing was flashed.

- **DHCP bug is still there.** `udhcpd.conf` is byte-identical to ours, with `option lease 30` before `option lease 864000`, even though the image was built in May 2024. The newer firmware did not fix it.
- **Different CarPlay stack.** Our firmware uses `lylinkapp`. This image ships `tclink` (`ModuleCarplay`, `ModuleAirplay`, `libAirPlay.so`), and `tc_daemon` can start either stack (`START-TCLINKAPP` and `START-LYLINKAPP`). A stack swap would be consistent with EV Sportline's claim that the 20240123 build fixes iOS 17.2+, but that is not proven, and the 20240123 image itself has not been seen.
- **Different flash layout.** Same `board=tccdr` and `patch=tccdr-1600x600m35_cpapaamc`, but the git branch is `t86b1_1026`, and not `t86b_1026` as ours is. The partition table differs: rootfs 2432 KiB (ours 2624), extend 9216 KiB (ours 9024). Forum posts say T86B1 and T86BA use different layouts, and this agrees. Do not flash this image on our unit.
- **Smaller script change.** `S12app` gains `overcommit_memory=1`, a watchdog switch and a 2024 clock floor.
- **Forum fixes.** Nobody in the thread reports fixing a "CarPlay won't start" problem. Updates are discussed for other issues such as clock bugs and iOS 26 compatibility.

## Changing the boot logo

The boot screen is a 1600x600 JPEG in the 128 KiB `bootlogo` partition. `sdvcam` contains `boot_logo.jpg`, `/dev/by-name/bootlogo` and the message "Logo update completed!", and EV Sportline's instructions describe the same SD-card method: copy `boot_logo.jpg` to the root of a FAT32/exFAT card, insert it with the display off, power on and wait for the completion message. The display rewrites its own logo partition (a small flash write). Keep the file under 128 KiB.

`assets/boot_logo.jpg` is a ready 1600x600 logo (113,530 bytes). The original vendor logo is not committed; it is in the flash backup.

**Result (2026-12-09):** the 113,530-byte `assets/boot_logo.jpg`, copied to the root of an existing FAT32 card without formatting, did **not** take on the first boot with the card inserted. It **took on the second boot**, with no size problem. So the size limit is not an issue at that size, and the update may need a second boot. The original vendor logo is still in the flash backup.
