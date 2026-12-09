# Project: Herilary CarPlay Firmware Extraction and Diagnostics

## 1. Objective

I own a relatively inexpensive Herilary standalone wireless CarPlay display with an integrated forward-facing dashcam.

The device works well once connected, but periodically fails to establish a CarPlay session. Sometimes it connects immediately, sometimes it takes several minutes, and sometimes it requires multiple resets or re-pairing attempts.

The immediate objective is to:

1. Identify the actual hardware platform.
2. Prepare a bootable microSD recovery card.
3. Boot the device into Allwinner FEL recovery mode, if supported.
4. Extract a complete backup of its original firmware.
5. Verify the integrity of the backup.
6. Perform an initial analysis of the firmware.
7. Document the hardware and findings for future debugging.

The longer-term objective is to identify and permanently resolve the intermittent wireless CarPlay connection problem.

Do not modify the device's internal firmware during this phase.

## 2. Known device information

| Property | Value |
|---|---|
| Retail brand | Herilary |
| Bluetooth device name | Herilary-XXX (suffix redacted) |
| Firmware version | 20231010 |
| Configuration | M35_CPAPAAMC |
| Device type | Standalone portable wireless CarPlay display |
| Camera | Integrated forward-facing dashcam |
| Storage | Removable microSD card |
| Suspected OEM platform | T86 family |
| Suspected processor | Allwinner V536 or V831 |
| Suspected operating system | TinaLinux / OpenWrt |
| Suspected kernel | Linux 4.9 |
| Suspected camera sensor | GalaxyCore GC2093 |
| Suspected internal storage | SPI-NOR flash |

Everything marked suspected must be independently verified. Do not treat these hardware identifications as established facts.

The firmware version appears to represent October 10, 2023.

## 3. Known symptoms

- The device sometimes connects immediately.
- Sometimes it takes several minutes.
- Sometimes it fails indefinitely.
- Bluetooth and Wi-Fi can both show connected on the iPhone without the CarPlay interface appearing.
- The iPhone sometimes recognizes the receiver as a CarPlay device even when the display does not launch CarPlay.
- Resetting Bluetooth, Wi-Fi, pairing records or the display sometimes restores functionality, but there is no consistent recovery procedure.
- The device may work normally for weeks or months between failures.
- The six-digit Bluetooth pairing request only appears when manually re-pairing. It does not appear spontaneously.
- WireGuard has been ruled out by the owner.
- Repeated generic iPhone troubleshooting has not resolved the problem.

Do not spend time recommending generic Bluetooth resets or VPN troubleshooting.

## 4. Reference repositories

Review these repositories and their current documentation before executing hardware-specific commands.

### T86 firmware extraction and modification

https://github.com/bvlet/t86-carplay-tools

This is the primary reference for the suspected hardware family.

Investigate:

- FEL recovery mode.
- Supported Allwinner processors.
- SPI-NOR extraction.
- Patched sunxi-tools requirements.
- Firmware structure.
- Filesystem extraction.
- SD-card script execution.
- Known DHCP defects.

### Carpuride firmware and recovery

https://github.com/Subbok/carpuride-w904-firmware

Investigate:

- CPAPAAMC configuration.
- T86 hardware variants.
- Integrated camera compatibility.
- Recovery procedures.
- Firmware packaging.
- Hardware identification.

### Allwinner sunxi-tools

https://github.com/linux-sunxi/sunxi-tools

Investigate:

- sunxi-fel.
- FEL SD boot images.
- Supported processor IDs.
- SPI flash access.
- Build requirements.
- Relevant upstream fixes.

### Related manufacturer firmware

https://evsportline.com/pages/team-1ev-smart-dash-screen-firmware-updates

A previously identified firmware image includes the exact M35_CPAPAAMC configuration string:

T86BA_PND_1026_1600X600M35_CPAPAAMC_20240123_V1_MS_GLYHWIFIMC 2.img

This image is a research reference only. Do not flash it.

Matching configuration strings do not establish compatibility.

Verify that all referenced repositories and documentation are available and that their instructions actually support the proposed operations. If a repository has moved or changed, investigate rather than inventing missing commands.

## 5. Agent operating instructions

You are running locally on my Linux computer and have access to its terminal, filesystem and connected USB devices.

Act as a hands-on engineering assistant, not merely a documentation generator.

Perform routine operations yourself wherever possible:

- Inspect the Linux environment.
- Install required dependencies.
- Clone repositories.
- Download recovery images.
- Compile tools when necessary.
- Detect removable storage.
- Prepare the microSD card.
- Monitor USB device events.
- Identify the connected processor.
- Extract firmware.
- Calculate checksums.
- Analyze extracted files.
- Maintain project documentation.

Ask me to perform physical actions only when necessary.

Examples:

- Insert the microSD card.
- Remove the microSD card.
- Power off the CarPlay display.
- Insert the recovery card into the display.
- Connect the display to the computer.
- Disconnect the display.

Give me one physical instruction at a time and wait for confirmation or detect the resulting hardware event.

Do not give me a long sequence of commands to execute manually if you can execute them yourself.

Explain unexpected errors and investigate them before asking me to intervene.

## 6. Safety requirements

These requirements are mandatory.

### Computer storage safety

Never assume a removable drive is /dev/sdb or another particular device.

Before writing to any block device:

1. Record the currently connected block devices.
2. Ask me to insert the spare microSD card.
3. Detect the newly attached device.
4. Inspect its size, model, transport, serial number and partition layout.
5. Determine whether any of its partitions are mounted.
6. Verify that it does not contain the running operating system, root filesystem, home directory, boot partition, swap or active LVM volumes.
7. Resolve its stable device identifier where available.
8. Present the identified target device and request explicit confirmation before erasing or writing it.
9. Revalidate the device immediately before writing.

Do not select a target based solely on its removable flag.

If the card cannot be identified unambiguously, stop and ask for assistance.

Once I approve the specific card, perform the preparation yourself.

### CarPlay firmware safety

The initial phase must remain read-only with respect to the display's internal persistent storage.

Do not:

- Erase internal flash.
- Write internal flash.
- Install replacement firmware.
- Modify bootloader settings.
- Execute unknown firmware update scripts.
- Cross-flash firmware from another manufacturer.
- Run automatic recovery scripts that write to internal storage.
- Experiment with undocumented memory addresses or destructive commands.

Loading a verified recovery or diagnostic payload into volatile memory is acceptable when required by the documented extraction procedure.

If an operation might write to persistent storage, stop and explain the risk.

## 7. Project directory

Create a dedicated project directory, preferably:

`~/projects/herilary-carplay`

Suggested structure:

```text
herilary-carplay/
├── README.md
├── HANDOFF.md
├── hardware.md
├── findings.md
├── session-log.md
├── references/
├── tools/
├── recovery/
├── backups/
│   ├── original/
│   └── verification/
├── extracted/
├── analysis/
├── logs/
└── scripts/
```

Initialize a local Git repository if appropriate.

Do not commit firmware dumps, extracted authentication material, device-specific identifiers or other sensitive binary files.

Create an appropriate .gitignore.

Record repository commit hashes and tool versions so the extraction procedure can be reproduced later.

## 8. Phase 1: Inspect and prepare the Linux environment

Determine:

- Linux distribution and version.
- CPU architecture.
- Available package manager.
- Available disk space.
- USB controller availability.
- Existing installed tools.
- Whether sudo access is available.

Potential dependencies include:

```text
git
curl
wget
build-essential
pkg-config
libusb-1.0-0-dev
sunxi-tools
python3
python3-venv
usbutils
util-linux
file
binwalk
device-tree-compiler
squashfs-tools
```

Install only what is necessary.

Package names may vary by distribution.

Clone the relevant repositories into the tools or references directory.

Read their documentation and inspect any scripts before executing them.

Determine whether the distribution's sunxi-fel binary supports the suspected processors and whether a patched version is required.

If compiling a patched version, install it into the project directory rather than replacing system binaries.

## 9. Phase 2: Prepare the microSD card

Ask me to insert a spare microSD card.

Monitor device events using appropriate Linux tools, such as:

```bash
lsblk -o NAME,PATH,SIZE,MODEL,SERIAL,TRAN,RM,TYPE,MOUNTPOINTS
```

```bash
udevadm monitor --kernel --udev --subsystem-match=block
```

Identify the card according to the safety requirements.

Determine the correct FEL boot image and installation procedure from the current repository documentation.

The previously proposed procedure uses:

```text
fel-sdboot.sunxi
```

Potential upstream location:

https://github.com/linux-sunxi/sunxi-tools/raw/master/bin/fel-sdboot.sunxi

Verify that this file exists, is appropriate for the intended hardware, and has the expected format.

The previously proposed write operation was:

```bash
sudo dd if=fel-sdboot.sunxi of=/dev/DEVICE bs=1024 seek=8
sync
```

This is a reference command, not authorization to execute it blindly.

Verify the required offset, block size, image format and any necessary partition preparation against the actual documentation.

After identifying the card and receiving my approval:

1. Unmount its partitions.
2. Prepare it according to the verified instructions.
3. Write the FEL boot image.
4. Flush pending writes.
5. Read back the written region.
6. Verify that it matches the source image.
7. Record the image checksum.
8. Safely release the card.

Do not install any replacement CarPlay firmware on the card.

The card's purpose is to enter recovery mode, not update the device.

Tell me when it is ready to remove.

## 10. Phase 3: Enter FEL recovery mode

Before asking me to connect the display, start monitoring USB events.

Useful tools include:

```bash
lsusb
```

```bash
udevadm monitor --kernel --udev --subsystem-match=usb
```

```bash
sudo dmesg -w
```

Record the baseline USB devices.

Guide me through the documented physical connection sequence.

The anticipated sequence is:

1. Disconnect the display from vehicle power.
2. Ensure the display is fully powered off.
3. Insert the prepared recovery microSD card.
4. Connect the display to the computer using a suitable USB data cable.
5. Apply external power only if the documented procedure requires it.

A USB-A to USB-C data cable has been recommended by previous researchers. Verify this requirement.

Do not assume the USB-C connector supports data or that the computer can supply sufficient power.

Do not instruct me to connect multiple power sources unless the hardware documentation establishes that it is safe.

Monitor for the expected Allwinner FEL USB identifier:

```text
1f3a:efe8
```

The screen may remain black in recovery mode.

If FEL is not detected:

- Inspect USB enumeration events.
- Check whether the device appears under another USB identifier.
- Check permissions.
- Investigate cable and power requirements.
- Verify the SD card image and placement.
- Review the hardware-specific boot procedure.
- Determine whether the device is booting normally instead.

Do not repeatedly perform the same unsuccessful operation without investigating why it failed.

If necessary, stop and document the blocker.

## 11. Phase 4: Identify the hardware

Once FEL mode is detected, run the appropriate verified version of:

```bash
sudo sunxi-fel version
```

Capture the complete output.

Previously identified candidate processor IDs:

| ID | Candidate processor |
|---|---|
| 0x1816 | Allwinner V536 |
| 0x1817 | Allwinner V831 |

Verify these mappings against the current source code or documentation.

Next, determine the storage type and capacity.

If SPI-NOR is supported, the anticipated command is:

```bash
sudo sunxi-fel spiflash-info
```

If the command fails:

- Preserve the exact error.
- Check processor support.
- Check whether a patched tool is required.
- Review the relevant source code.
- Determine whether the device uses another storage type.
- Do not assume the flash capacity.

Record:

- Processor identification.
- BootROM information.
- Flash manufacturer.
- JEDEC identifier.
- Flash capacity.
- Storage type.
- Tool version.
- Any relevant USB identifiers.

Update hardware.md with confirmed information and distinguish it from remaining hypotheses.

## 12. Phase 5: Extract the original firmware

Only proceed once the storage type, capacity and supported read operation are established.

Use the documented read-only extraction method.

For example, if the device is confirmed to have 16 MiB of SPI-NOR flash:

```bash
sudo sunxi-fel spiflash-read \
  0 16777216 \
  backups/original/herilary-full-flash.bin
```

Do not assume that the device has 16 MiB.

Calculate the correct read length from the confirmed storage capacity.

Monitor the extraction process and capture errors.

After extraction:

1. Verify the file exists.
2. Verify its size matches the expected flash capacity.
3. Calculate SHA-256.
4. Inspect its initial bytes.
5. Check for obvious all-zero or all-0xFF extraction failures.
6. Perform a second independent full read.

Example verification:

```bash
sha256sum \
  backups/original/herilary-full-flash.bin \
  backups/verification/herilary-full-flash-second-read.bin
```

```bash
cmp \
  backups/original/herilary-full-flash.bin \
  backups/verification/herilary-full-flash-second-read.bin
```

The two independent reads should be identical.

If they are not, investigate the discrepancy before treating the backup as reliable.

Preserve the original backup unchanged.

Create a separate working copy for analysis.

Make the original backup read-only and record its checksum in a manifest.

Do not upload the firmware to external services without my explicit permission.

## 13. Phase 6: Return the display to normal operation

After obtaining and verifying the firmware backup:

1. Tell me to disconnect the display.
2. Tell me to remove the recovery microSD card.
3. Guide me through powering the display on normally.
4. Ask me to confirm that its original interface appears.
5. Ask me to verify that the dashcam and CarPlay still operate.

Do not proceed with additional hardware experiments if the display fails to boot normally.

Record the outcome.

## 14. Phase 7: Initial firmware analysis

Perform this phase offline using the extracted working copy.

Start with non-destructive identification:

- File signatures.
- Partition tables.
- Bootloader structures.
- Kernel images.
- Device trees.
- Filesystem types.
- Compression formats.
- Firmware metadata.
- Build information.

Review the extraction utilities included in the T86 repository.

A previously mentioned utility is:

```text
tools/imgscan.py
```

Verify its actual path, arguments and behavior before using it.

Use additional tools such as binwalk, strings, file and filesystem-specific extractors when appropriate.

Do not execute binaries extracted from the firmware.

Do not mount untrusted filesystems with unnecessary privileges. Prefer userspace extraction tools or read-only isolated environments.

Attempt to identify:

- Actual SoC.
- Board revision.
- Camera sensor.
- Wi-Fi chipset.
- Bluetooth chipset.
- Display resolution.
- Linux kernel version.
- Operating system distribution.
- Main application.
- Startup scripts.
- Service supervision.
- Firmware update mechanism.
- Recovery mechanism.
- Persistent configuration storage.

## 15. Phase 8: Investigate the CarPlay failure

Focus on understanding the connection lifecycle.

Investigate the following areas:

### Networking

- DHCP server configuration.
- DHCP lease duration.
- Duplicate configuration entries.
- Wi-Fi interface initialization.
- Access point configuration.
- IP address assignment.
- Routing.
- Bonjour and mDNS.
- Service discovery.
- Connection timeouts.
- Retry mechanisms.

A known defect reported on related T86 hardware involves conflicting DHCP lease values:

```ini
option lease 30
...
option lease 864000
```

Check whether this exact issue exists in my firmware.

Do not assume it does.

Even if present, distinguish a DHCP renewal problem from an initial CarPlay session establishment problem.

### Bluetooth

- Pairing state storage.
- Automatic reconnection logic.
- Bluetooth service startup.
- Bluetooth-to-Wi-Fi handoff.
- Persistent connection records.
- Recovery after interrupted connections.

### CarPlay application

- Application startup sequence.
- Connection state machine.
- Session initialization.
- Error handling.
- Retry intervals.
- Session teardown.
- Logging options.
- Debugging interfaces.
- Watchdog integration.
- Service restart mechanisms.

The main application on related hardware may be called sdvcam. Verify whether that applies here.

### Dashcam integration

- Camera service startup.
- Recording processes.
- SD card handling.
- Wi-Fi video playback.
- Shared network interfaces.
- Resource contention.
- Dependencies between recording and CarPlay services.

### Power and shutdown

- Startup initialization.
- Shutdown behavior.
- Persistent state writes.
- Recovery after unexpected power loss.
- Handling of stale connection state.

## 16. Phase 9: Propose diagnostic and recovery strategies

After reviewing the firmware, produce a ranked set of recommendations.

Potential approaches include:

- Enable existing diagnostic logging.
- Capture logs during successful and unsuccessful connections.
- Access a documented serial console.
- Execute temporary diagnostic scripts from microSD.
- Identify the CarPlay service process.
- Observe connection state without modifying firmware.
- Determine whether restarting an individual service restores connectivity.
- Implement a watchdog in a future firmware modification.
- Correct verified configuration defects.
- Investigate newer compatible manufacturer firmware.

Prefer reversible and minimally invasive changes.

Do not implement persistent modifications during this session.

If a future modification is recommended, document:

- What would change.
- Why it might fix the issue.
- Evidence supporting the change.
- How to test it.
- How to revert it.
- Potential impact on the dashcam.
- Risk of rendering the device unbootable.

## 17. Required deliverables

At the end of the session, provide:

### Firmware backup

- Complete original flash dump.
- Independent verification dump.
- SHA-256 checksum manifest.
- Confirmed storage capacity.
- Extraction command and tool version.

### Hardware report

- Confirmed hardware identifiers.
- Suspected identifiers that remain unverified.
- Board and firmware information.
- Camera and networking hardware information where available.

### Reproducible recovery procedure

Document the exact steps that worked on my device, including:

- SD card preparation.
- Recovery image source.
- USB connection sequence.
- Required power configuration.
- FEL detection.
- Firmware extraction.
- Return to normal operation.

### Initial firmware analysis

- Partition and filesystem layout.
- Relevant services.
- Configuration files.
- Potential defects.
- Recommended next steps.

### Session log

Maintain a chronological log of:

- Commands executed.
- Relevant command output.
- Hardware events.
- Errors.
- Decisions.
- Physical actions requested.
- Successful and unsuccessful experiments.

## 18. Interaction style

Be proactive and perform the work yourself.

Do not ask me to manually execute commands that you can execute locally.

When waiting for hardware, monitor the system and detect it automatically where possible.

When a physical action is necessary, give me a short, specific instruction.

Do not claim success until the relevant operation has been verified.

Do not invent hardware details, repository contents or command output.

If the available evidence contradicts this handoff, follow the verified evidence and document the discrepancy.

Prioritize preserving the original device and firmware over completing the extraction.

## 19. Begin now

Start by:

1. Inspecting the Linux environment.
2. Creating the project directory.
3. Retrieving and reviewing the reference repositories.
4. Verifying the documented FEL extraction procedure.
5. Installing the necessary tools.
6. Recording the existing block devices.

Then tell me to insert a spare microSD card.

From that point onward, guide me interactively through the process while performing the computer-side operations yourself.