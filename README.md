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

## Folder contents

| Item | Description |
|---|---|
| `FIRMWARE_SIAP_FLASH_SEA-272_oemK4/` | Flash-ready package for newflasher. `persist` is left out on purpose, so the phone's own fingerprint and sensor calibration are not overwritten. `SHA256SUMS.txt` lists a hash for every file so you can check nothing is corrupted. |
| `backup_partition_unik/` | Raw copies of the partitions that are unique to **this** phone (TA, fsg, modemst1/2, persist, keystore and others), taken with root on 7 Dec 2026. See the warning below. |
| `ta_dump_newflasher/` | Trim area (TA) backups that newflasher made while flashing. |
| `bloatware_dibuang_20261207.txt` | The apps that were removed, and how to restore them. |
| `Sony_Mobile_Software_Update_Drivers_x64_Setup.msi` | Sony USB flash driver for Windows. |
| `BACA_SAYA.txt` | The same guide in Malay. |

> **Warning about `backup_partition_unik/`:** only restore these if it is really necessary, and only with help from someone who knows what they are doing. Writing the wrong TA or fsg image can permanently damage the phone.

## How to reflash (if the phone has problems)

> **This erases all data on the phone.** Back up photos and files first.

1. Make sure the Sony driver is installed on the PC. On a new PC, run `Sony_Mobile_Software_Update_Drivers_x64_Setup.msi` from this folder.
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

Flash the full original KDDI firmware (SOG09 `64.2.D.2.261`). This is certain to bring the signal back, but the au/KDDI apps return too. The firmware is in:

```
D:\xPERIA\SOG09_KDDI_JP_64.2.D.2.261
```

Copy `newflasher.exe` into that folder, move `persist_*.sin` out of it, then flash as described above.

## Recommendation

Copy this **whole folder**, together with `SOG09_KDDI_JP_64.2.D.2.261`, to an external drive or cloud storage. If the PC's disk fails, this backup is lost with it.
