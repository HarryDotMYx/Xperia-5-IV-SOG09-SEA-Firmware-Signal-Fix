# Xperia 5 IV (SOG09) backup, 7 December 2026

This phone is a **Sony Xperia 5 IV SOG09** (Japanese au/KDDI model). Its current working setup is:

| Part | Version | Purpose |
|---|---|---|
| Android system | SEA XQ-CQ72 `64.2.A.2.272` | Global firmware, no au/KDDI bloatware |
| `oem` partition | KDDI SOG09 `64.2.D.2.261` | K4 radio profile and SOG09 antenna table |
| Modem | SEA | |

> **Important:** the SEA `oem` partition does not work with SOG09 hardware. With the SEA `oem`, the modem refuses to turn the radio on (`RF_HARDWARE_ISSUE`) and the phone has no signal at all. Never flash the SEA `oem`. The package in this folder already uses the KDDI `oem`.

Expected side effects of the KDDI `oem`:

- *About phone* shows model **SOG09** and build **64.2.D.2.261**. The labels come from the `oem` partition. The system underneath is still SEA `64.2.A.2.272`.
- A fresh setup starts in Japanese. Switch to English during setup.

## Download the flash package

The flash-ready package (SEA `64.2.A.2.272` with the KDDI `oem`, about 4.8 GB) is on the [**Releases**](../../releases) page. It is split into 3 parts because GitHub allows at most 2 GB per file.

1. From the latest release, download **all** of these into one empty folder:
   - `FIRMWARE_SIAP_FLASH_SEA-272_oemK4.zip.001`
   - `FIRMWARE_SIAP_FLASH_SEA-272_oemK4.zip.002`
   - `FIRMWARE_SIAP_FLASH_SEA-272_oemK4.zip.003`
   - `SHA256SUMS-release.txt`
   - `join-and-verify.ps1`
2. Right-click `join-and-verify.ps1` and choose **Run with PowerShell**, or run:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\join-and-verify.ps1
   ```

3. The script checks every part, joins them, extracts the folder `FIRMWARE_SIAP_FLASH_SEA-272_oemK4`, and verifies all 44 firmware files against `SHA256SUMS.txt`. It stops with `HASH MISMATCH` if anything is corrupted; download that part again.

The package leaves out `persist` on purpose, so the phone's own fingerprint and sensor calibration are not overwritten.

> Firmware files are © Sony. This package is only for owners of an Xperia 5 IV SOG09. Use it at your own risk.

## Repository and backup contents

| Item | In GitHub | Description |
|---|---|---|
| `README.md`, `BACA_SAYA.txt` | Yes | This guide in English and Malay |
| `bloatware_dibuang_20261207.txt` | Yes | The apps that were removed, and how to restore them |
| `join-and-verify.ps1`, `SHA256SUMS-release.txt` | Yes | Joins and verifies the release parts |
| `FIRMWARE_SIAP_FLASH_SEA-272_oemK4/` | Release only | The flash-ready package (see above) |
| `backup_partition_unik/` | **Never** | Raw partitions unique to the owner's phone (TA, fsg, modemst1/2, persist, keystore), taken with root on 7 Dec 2026 |
| `ta_dump_newflasher/` | **Never** | Trim area (TA) backups made by newflasher |

> **Device-unique backups stay offline.** They hold DRM keys, the IMEI and calibration data for one specific phone. They are useless on any other phone, and only worth restoring with help from someone who knows what they are doing: writing the wrong TA or fsg image can permanently damage a phone.

## How to reflash (if the phone has problems)

> **This erases all data on the phone.** Back up photos and files first.

1. Make sure the Sony flash driver is installed on the PC. If it is not, run `newflasher.exe` once and answer `y` to the `GordonGate flash driver` question: it creates `Sony_Mobile_Software_Update_Drivers_x64_Setup.msi`. Install that, then start again.
2. Power the phone off completely.
3. Hold **Volume Down**, then plug in the USB cable (already connected to the PC). Release the button when the LED turns **green**. The screen stays black, which is normal.
4. Open `FIRMWARE_SIAP_FLASH_SEA-272_oemK4` and double-click `newflasher.exe`.
5. Answer newflasher's questions. Type each answer, then press Enter:

   | Question | Answer |
   |---|---|
   | `GordonGate flash driver` | `n` |
   | `dump trim area` | `y` |
   | `keep userdata?` | `n` (clean flash) |
   | `understand the risk` (if asked) | `y` |

6. Wait for `End.` Do not unplug the cable before then.
7. Close newflasher, unplug the cable, and power the phone on.
8. **On the first boot there may be no signal** while the modem rebuilds its settings. **Restart the phone once** and the signal should come back.
9. After setup, remove the bloatware again using the list in `bloatware_dibuang_20261207.txt`:

   ```
   adb shell pm uninstall --user 0 <package.name>
   ```

## Don't

- **Don't accept Sony/KDDI system updates.** An update may try to install KDDI firmware or bring back the SEA `oem`, and the signal can disappear.
- **Don't flash a `persist` file** from any firmware.
- **Don't flash the full SEA firmware** with its own `oem`. The radio will stop working.

## If everything fails

Flash the full original KDDI firmware (SOG09 `64.2.D.2.261`). This is certain to bring the signal back, but the au/KDDI apps return too.

Download it with [XperiFirm](https://xdaforums.com/t/tool-xperifirm-xperia-firmware-downloader-v5-6-5.2834142/) (Xperia 5 IV → SOG09). Copy `newflasher.exe` into the downloaded folder, move `persist_*.sin` out of it, then flash as described above.

## Tools

- [newflasher](https://github.com/munjeni/newflasher) by munjeni: command-line flasher for Sony flash mode
- [XperiFirm](https://xdaforums.com/t/tool-xperifirm-xperia-firmware-downloader-v5-6-5.2834142/) by Igor Eisberg: downloads official Sony firmware

## Recommendation

Keep the local backup folder (including the device-unique backups and the original KDDI firmware) on an external drive or private cloud storage as well. If the PC's disk fails, that copy is lost with it.
