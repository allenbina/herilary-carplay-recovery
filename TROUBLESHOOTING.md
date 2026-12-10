# When CarPlay won't start: diagnose first, fix later

The goal is to find out **why** it fails, not to make it work again. A fix hides the evidence, so collect everything in Part 1 first.
Part 2 are probes: one change at a time, each answering a specific question. Nothing here asks you to reset or re-pair anything.
"Forget This Car" is deliberately not used.

## Two different failures. Part 1 tells them apart.

- **Failure A: the phone is on another network** (home Wi-Fi checked, `CARLINK-…` not joined). Seen 2026-12-09. Tapping `CARLINK-…` fixed it, so the display is healthy in this case.
- **Failure B: Bluetooth connected AND the phone is on `CARLINK-…`, but no CarPlay appears.** This is the failure in the original handoff and the usual one. Joining `CARLINK` does nothing, because the phone is already on it, so the display's CarPlay service or the session setup is suspect. **This is the case that justifies the display logging plan.** Part 1 items 2, 3, 4 and 5 are what separate B from A, and probes 4 and 5 below are the ones that matter for B.

## Part 1: record the failing state (no changes)

Do all of these before touching anything. Screenshots and photos are best; the timestamps matter.

| # | Capture | Why it matters |
|---|---|---|
| 1 | **Time**, and how long since the display powered on and since you got in or started connecting | Separates a cold-boot problem from a resumed-session problem |
| 2 | **Photo of the display screen.** Which page is shown (guide page, call, music)? Any status text? What audio is coming out? | Shows how far the display's software got |
| 3 | **Screenshot of Settings > Wi-Fi.** Which network has the checkmark? Is `CARLINK-…` listed, and under which heading? | Shows whether the display's hotspot exists and where the phone is connected |
| 4 | **Screenshot of Settings > Bluetooth.** Is the display listed as Connected? | Shows whether the Bluetooth half worked |
| 5 | **Screenshot of Settings > General > CarPlay.** Is the display listed? | Shows whether the phone still has the CarPlay pairing |
| 6 | **Other known networks in range** (visible in the Wi-Fi list, or note the location: home, work, driveway) | Tests the "phone prefers another network" theory |
| 7 | **Phone events in the last minute:** call, message, notification, screen lock or unlock, Low Power Mode, Airplane Mode toggled | Tests the "something interrupted the handoff" theory |
| 8 | **Is it the first drive after a long gap, or after a recent one?** | Weeks-between-failures suggests state going stale |

## Part 2: probes (one change at a time, record each result)

Wait between probes and don't power-cycle the display until the end. Write what happened after each.

1. **Wait 3 minutes without touching anything.** Does it connect by itself? How long did it take? (Earlier reports: sometimes minutes.)
2. **Tap `CARLINK-…` in the Wi-Fi list.** If CarPlay starts, the display's hotspot and CarPlay software are proven good, and the problem is the phone not switching networks. (Result on 2026-12-09: this worked.)
3. **If `CARLINK-…` was missing in Part 1:** pull down to refresh the list twice, 30 seconds apart. Still missing means the display's hotspot is down, which points at the display. Record it.
4. **If you're joined to `CARLINK` and no CarPlay:** read the phone's IP with the Shortcuts "Get Network Details" action (iOS hides it on the network's (i) page). `169.254.x.x` or none means the display never answered DHCP. `192.168.43.x` means the network is fine.
5. **Optional, laptop:** join `CARLINK-…` from a laptop and check whether the display advertises Bonjour services (`dns-sd -B _carplay-ctrl._tcp` or `avahi-browse -a`). Nothing advertised during a failure suggests the CarPlay service is stuck.
6. **Last: unplug the display's USB-C power for 5 seconds and plug it back in.** Record whether CarPlay starts and how long it took.

## Record every failure

| Date | Where | Competing network? | Event before it? | Part 1 notes | Probe that changed it | Notes |
|---|---|---|---|---|---|---|
| 2026-12-09 | Home | Home Wi-Fi was checked | Incoming call while connecting | Display on guide page, Bluetooth connected, call audio playing, `CARLINK-…` listed as Known Network | Probe 2 (tap `CARLINK`) | Display side proven good |

## When to look at the display itself

Turn on the display's logging (see `PLAN-DIAGNOSTICS.md`, Step 2, needs explicit approval) only if:

- `CARLINK-…` is missing from the Wi-Fi list at a failure (probe 3), or
- the phone joins `CARLINK` with a good address and CarPlay still doesn't start, more than once, or
- the failures stop matching the "phone didn't switch networks" pattern.
