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
