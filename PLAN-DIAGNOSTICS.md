# Plan: finding out why CarPlay sometimes fails to start

Status: **plan only, nothing executed.** Written 2026-12-09 from the offline analysis (see `findings.md`, `RESEARCH.md`).
The DHCP lease bug is confirmed in our firmware, but it explains drops *during* a session and does not obviously explain a session that never starts.
So the aim is to catch a failure in the act. Steps are ordered from zero-risk to flash-writing, and each gate needs explicit approval.

## What the firmware offers (from the dump)

- Start chain: `S12app` -> `tc_daemon` -> `lylink.sh` -> `mdnsd` + `lylinkapp`. `tc_daemon` starts and stops it with `START-LYLINKAPP` / `STOP-LYLINKAPP` and feeds the watchdog.
- Logging switches are files in `/etc` (the flash overlay): `flag_system_log` (logcat, copied to the SD card when `sdvcam` exits), `flag_lylink_daemon_log`, `flag_lylink_log`. Logs land on the dashcam card under `/mnt/extsd/log/` (or `/mnt/udisk/log/`).
- `sdvcam` contains the strings `touch /etc/flag_system_log`, `touch /etc/flag_lylink_log` and `rm ...`, so the app itself can create these files. **What triggers that code is unknown.** `sdvcam` also checks for `/mnt/extsd/flag_capture` on the SD card, with unknown effect.
- `tc_debug_entry.sh` streams logcat, kernel log, meminfo and top to the SD card. Nothing in the scripts calls it, so its trigger is still unknown.

## Step 0: unknowns to settle offline (read-only, no risk)

1. Find what code path in `sdvcam`, `tc_daemon` and `tca` creates the flag files and calls `tc_debug_entry.sh`, and what `flag_capture` does. Disassembly or string cross-references only. Never run extracted binaries.
2. Read `lylinkapp`'s strings for the state names and error messages around session start, to know what to look for in logs.

**Gate:** none. Result decides whether Step 2 can avoid a flash write.

## Step 1: observe a failure from the outside (no change to the display)

When it next fails to start CarPlay, **before** power-cycling:

1. On the phone: note whether it shows the display's Wi-Fi (`CarLink-xxxx`) as joined and what IP it holds (Settings > Wi-Fi > the network). Note whether Bluetooth shows connected.
2. From a laptop: join the display's Wi-Fi (the passphrase is in the dump or on the phone) and check whether `192.168.43.1` answers ping and whether the display advertises its Bonjour services (`dns-sd -B _carplay-ctrl._tcp` or `avahi-browse -a`). If Wi-Fi is fine but **nothing is advertised**, the CarPlay service or its `mdnsd` is stuck, and that points at the app, not DHCP.
3. Record the time, what the screen shows, and what finally fixed it.

Do the same once when it works, as a baseline. Cost: nothing. Needs the laptop to be able to join the display's AP while the phone is also on it (max 8 stations).

## Step 2: turn on the display's own logging

Preferred, in order:

1. **If Step 0 finds a UI or SD-card trigger**, use it. The display then writes its own flag files through its normal mechanism, so we write nothing ourselves.
2. **Otherwise, a minimal overlay patch over FEL** (needs approval): add only the empty files `/etc/flag_system_log` and `/etc/flag_lylink_daemon_log` to the overlay partition (512 KiB jffs2 at `0xF40000`), and write back just that partition. Method and checkers are in `t86-carplay-tools` (`jffs2extract.py`, `jffs2check.py`, `compare_trees.py`). The overlay holds the CarPlay key and pairing data, so we repack from our **own** dump and keep everything private.
   - **Risk:** a corrupt overlay could stop settings or pairings loading. The unit is recoverable, because FEL works while the recovery SD card is intact, and the full backup is verified.
   - **Revert:** write back the original overlay partition from `backups/original/` (checksum on file), or delete the two files.
   - **Dashcam impact:** `flag_system_log` wraps `sdvcam` with `logwrapper` and copies logs on exit. Expect a little extra SD writing and slower exits.
3. Not recommended yet: the `optional-backdoor` SD-script hook, because it adds a persistent init script.

**Gate:** explicit approval before any write to the display. Re-read the overlay back and compare after writing, as with the backup.

## Step 3: capture and compare

1. Use the display normally with a spare card in the dashcam slot until a failure happens. Note the time.
2. Copy `/log/` off the card. Compare a good start with a bad one: `hostapd` association, `udhcpd` leases, `mdnsd` startup, `lylinkapp` state transitions, watchdog and restart events.
3. Update `findings.md` with what the logs show.

## Hypotheses being tested (ranked)

| # | Hypothesis | How it is tested | Evidence so far |
|---|---|---|---|
| 1 | `lylink.sh` starts a new `mdnsd` on every run, so a restart can leave a stale or duplicate responder and Bonjour discovery fails | Step 1: is anything advertised during a failure? Step 3: `mdnsd` start lines | Code reading only, unverified |
| 2 | The 30 s lease interferes with the initial handshake (the phone renews or re-requests mid-setup) | Static IP on the phone for a few weeks; DHCP lines in logs | Bug confirmed, link to start failure not shown |
| 3 | The app hangs in a Bluetooth-to-Wi-Fi handoff state that the watchdog does not cover | State transitions in `lylinkapp`/`tc_daemon` logs | Unknown |
| 4 | Dashcam SD or recording load starves the CarPlay service at boot | Memory, CPU and SD errors in logs near failures | Unknown |

## What would change the plan

- Step 1 shows CarPlay services advertised and the phone failing anyway: the problem is on the iPhone side (pairing or wireless-CarPlay state), and device logging may not be needed.
- The EV Sportline M35 image arrives: diff `lylinkapp` against ours before spending effort on logs. See `RESEARCH.md` for why a stack change is plausible.

## Observation log

### 2026-12-09 evening: a live failure, resolved from the phone side

- **Symptom:** display on its "Apple CarPlay" guide page, Bluetooth connected, call audio playing through the display (a call arrived while connecting), no CarPlay session.
- **Phone Wi-Fi list:** the phone was **joined to the home network**. The display's hotspot (`CARLINK-xxxxxx`) was listed in range under "Known Network", and iOS describes it as the network used to connect CarPlay wirelessly.
- **Action:** tapping the display's hotspot in Settings > Wi-Fi joined it with no password prompt, and **CarPlay started immediately**.
- **Conclusion so far:** the display's hotspot, DHCP and CarPlay software all worked. The phone had not switched from the home network to the display's hotspot during the Bluetooth handoff. This failure is on the phone/handoff side, not a stuck display service, so the `mdnsd`/app-hang hypotheses were not needed here.
- **Not yet known:** whether in-car failures (no home Wi-Fi in range) have the same cause. A known network near where the car is parked (home, work, a garage) would produce the same behavior and would explain failures that come and go. The incoming call during connection is a second possible factor.
- **Consequence:** no change to the display is warranted from this evidence. Do not enable logging or flash anything yet.

Next time it fails, before doing anything else, take a screenshot of Settings > Wi-Fi and note which network is checked, whether a call or notification arrived, and where the car was.
