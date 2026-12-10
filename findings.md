# Findings (initial firmware analysis, 2026-12-09)

All analysis was done offline on a working copy of the verified dump. Nothing was written to the display.

## 1. DHCP lease defect: CONFIRMED

`/etc/udhcpd.conf` in the read-only rootfs:

```
8:  option  lease 30
...
12: option  lease   864000
```

busybox udhcpd keeps the first `option lease`, so phones get a 30-second lease and renew constantly. The overlay has no `udhcpd.conf` override. This is the defect documented in bvlet/t86-carplay-tools.

**What it explains:** drops and reconnects during a running session (lost IP at renewal).
**What it does not obviously explain:** failure to *start* a session while Wi-Fi and Bluetooth both show connected. That needs logs (see section 4).

Also noted: `opt router 0.0.0.0` is handed to clients. Probably harmless (the AP has no internet, and hostapd advertises `internet=0`), but it is unusual.

## 2. CarPlay process chain

```
S12app -> tc_daemon -> /usr/bin/lylink.sh -> mdnsd + lylinkapp
                    \-> sdvcam (dashcam/UI)
```

- `tc_daemon` starts and stops CarPlay with `START-LYLINKAPP` / `STOP-LYLINKAPP` commands and kills it with `killall -9 lylinkapp mdnsd bts_daemon lylink_daemon`. It also feeds the hardware watchdog.
- `lylink.sh` starts a fresh `mdnsd` every time it runs. If `tc_daemon` restarts the chain without killing mdnsd first, a stale or duplicate mDNS responder could break Bonjour discovery. This is unverified and worth checking in logs.
- The AP runs `hostapd` on wlan0 (5 GHz, channel 36, WPA2-CCMP, max 8 stations), with `udhcpd` on `192.168.43.1`.

## 3. Built-in diagnostic switches (no firmware change needed to *use*, but each needs a file in /etc)

| Flag file | Effect |
|---|---|
| `/etc/flag_system_log` | Runs logcat to `/tmp/log`, wraps sdvcam with `logwrapper`, and copies system logs to the SD card when sdvcam exits |
| `/etc/flag_lylink_daemon_log` | Enables CarPlay daemon logging (checked by tc_daemon) |
| `/etc/tc_hook` | If present, S12app **disables the watchdog** and sources this file *instead of* starting sdvcam |
| `/etc/flag_link_stop` | Makes lylink.sh exit without starting CarPlay |
| `/etc/disable_watchdog` | Disables the tc_daemon watchdog |

`extend/bin/tc_debug_entry.sh` streams logcat, the kernel log, meminfo, top, thermal and interrupts to `/mnt/extsd/log/` on the dashcam SD card. Its trigger has not been found yet.

These files live in `/etc`, which is the jffs2 overlay. Creating any of them is a **persistent change to internal flash** and is out of scope for this read-only phase.

## 4. Recommended next steps (ranked, least invasive first)

1. **Phone-side static IP** on the CarPlay Wi-Fi (`192.168.43.x`/24, gateway `192.168.43.1`). This sidesteps the 30 s lease with no change to the display. It's a cheap test of whether DHCP is part of the problem.
2. **Find the trigger for `tc_debug_entry.sh`** (search sdvcam/tc_daemon/tca and the lua settings for an SD-card marker file). If it is triggered from the SD card, logging can be enabled without touching internal flash.
3. **Capture logs** of a good and a failed CarPlay start, and compare the mDNS, lylinkapp and hostapd association events.
4. **Later, a reversible overlay patch** (backup in hand): remove `option lease 30` and add `flag_system_log`, using the t86 repo's overlay-only method, then verify with jffs2check and compare_trees. **Not done; needs explicit approval.**
5. Compare against the EV Sportline `20240123` image (claimed iOS 17.2+ Wi-Fi fix) once obtained, by diffing the `lylinkapp`, `hostapd.conf` and `udhcpd.conf`.

## Sensitive data in the dump (never commit)

The overlay contains `etc/lylink/carplay.key`, `etc/lylink/bt.mac`, Bluetooth pairing lists, and hostapd's SSID/passphrase. All analysis output stays under git-ignored `analysis/work/`.
