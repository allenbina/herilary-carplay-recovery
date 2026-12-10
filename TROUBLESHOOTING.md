# TODO: when CarPlay won't start

Work top to bottom and stop at the first step that fixes it. **Don't power-cycle the display until step 5**, because that wipes the evidence. Each step says what the result means, so a failure teaches us something.

## 0. Capture the state (30 seconds)

- Screenshot **Settings > Wi-Fi** (shows which network is checked).
- Photo of the display screen (is it on the "Apple CarPlay" guide page?).
- Note the time, where the car/display is, and whether a **call, message or notification** arrived while connecting.

## 1. Is the phone on the display's Wi-Fi?

Settings > Wi-Fi: is `CARLINK-xxxxxx` the checked network?

| Result | Meaning | Do |
|---|---|---|
| **A different network is checked** (home, work, anything) | The phone did not switch during the Bluetooth handoff. The display is fine (confirmed 2026-12-09). | Tap `CARLINK-…` to join it. If CarPlay starts, record the competing network. Fix idea: Settings > Wi-Fi > (i) on that network > turn off **Auto-Join**. |
| **No network checked / Wi-Fi off** | Phone Wi-Fi was off, so there was nothing to join. | Turn Wi-Fi on. If it joins `CARLINK` and CarPlay starts, record it. |
| **`CARLINK-…` is checked** | The phone joined. Go to step 3. | |
| **`CARLINK-…` is not in the list at all** | The display's hotspot is not broadcasting. Go to step 2. | |

## 2. Hotspot missing from the list (display-side fault)

1. Wait 60 seconds, pull down on the Wi-Fi list to refresh.
2. On the display, is it on the "Apple CarPlay" guide page with Bluetooth connected? Note which.
3. Still missing: this is a real display fault. Record it, then go to step 5. **This case is the one that justifies turning on logging** (see "When to escalate").

## 3. Joined `CARLINK-…`, but no CarPlay

**iOS does not show an IP address for this network.** Its (i) page for a CarPlay network only shows "Check For Internet Access" and "Manage CarPlay" (confirmed 2026-12-09), and there is no Configure IP option. Read the IP another way:

- **Shortcuts app (built in):** new shortcut > add the action **Get Network Details** (choose Wi-Fi, then IP Address) > add **Show Result** > run it while joined to `CARLINK`. Or use a network-info app such as Fing.
- **Laptop:** join `CARLINK` from a laptop and read its own address with `ipconfig` / `ip a`. This also shows whether the display's DHCP is handing out addresses at all.

| IP | Meaning | Do |
|---|---|---|
| **`169.254.x.x` or none** | DHCP failed. This points at the confirmed 30-second lease bug. | Record it. A static IP is probably **not** settable on a CarPlay network from the phone, so this case needs the display fix. |
| **`192.168.43.x`** | Network is fine; the display's CarPlay software is not starting a session. | Go to step 4. |

## 4. Phone side, cheapest first

1. Settings > Bluetooth > (i) next to the display > **Disconnect**, then **Connect** again.
2. If a call or notification was involved, end it and wait 30 seconds.
3. Settings > General > CarPlay > the display > confirm it is listed. **Do not forget it yet.**

## 5. Reset the display

Unplug its USB-C power for 5 seconds, plug it back in, wait for boot. Note whether CarPlay starts by itself and how long it took.

## 6. Forgetting the car: avoid

The owner wants to avoid **Forget This Car** and re-pairing. Don't suggest it. If steps 1-5 all fail, record that and go to "When to escalate" below, which means looking at the display and not wiping the phone's pairing.

## Record every failure

Add a line to the table below (or to `PLAN-DIAGNOSTICS.md`'s observation log): date, step that fixed it, what was different (known network nearby, call, location), screenshots.

| Date | Where | Competing network? | Call/notification? | Fixed at step | Notes |
|---|---|---|---|---|---|
| 2026-12-09 | Home | Home Wi-Fi was checked | Incoming call | 1 | Manual tap on `CARLINK` joined and CarPlay started |

## When to escalate to the display logging plan

Turn on the display's logging (see `PLAN-DIAGNOSTICS.md`, Step 2, needs explicit approval) only if:

- Step 1 does **not** fix it on **three** separate failures, or
- the hotspot is missing from the Wi-Fi list (step 2), or
- you get `192.168.43.x` and still no CarPlay (step 3/4) more than once.

Before that, if you can, check from a laptop joined to `CARLINK` whether the display advertises its CarPlay Bonjour service during a failure (Step 1 of the plan).
