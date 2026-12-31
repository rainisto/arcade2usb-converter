# Updating the adapter on Windows

Version 1.3 adds THEA1200 support. With older firmware, joystick left/right acts as up/down in the THEA1200 carousel. If you only use THEC64 or THEA500 Mini, you do not need this update.

## Check your adapter first

This firmware is **only for the adapter with 7 buttons and 2 slide switches** (C64/A500 and Autofire). See the [picture](https://github.com/rainisto/arcade2usb-converter/blob/new-buttons/IMG_20231115_174526.jpg).

Do not use it on the older adapter with 4 buttons. Its buttons are wired differently and would stop working correctly. Its firmware is in the [old-firmware](https://github.com/rainisto/arcade2usb-converter/tree/old-firmware) branch and has no THEA1200 support.

## What you need

- A computer with Windows 10 or 11
- The adapter and a USB cable that carries data (not a charge-only cable)

## Steps

1. Download `arcade2usb-7button-v1.3.zip` from the [releases page](https://github.com/rainisto/arcade2usb-converter/releases). Right-click it and choose **Extract All**.
2. Download avrdude, the program that writes the firmware, from its [official releases page](https://github.com/avrdudes/avrdude/releases). For most computers the right file is `avrdude-v8.3-windows-x64.zip`. Extract it and copy `avrdude.exe` and `avrdude.conf` into the folder from step 1.
3. Unplug other Arduino boards. Plug the adapter into the computer.
4. Double-click `flash-windows.bat`. If Windows shows a warning, choose **More info** and **Run anyway**.
5. Answer `y` if your adapter has 7 buttons and 2 slide switches.
6. Wait for the green text **Done**. Do not unplug the adapter before that.

The script saves your old firmware as `backup-<date>.hex` in the same folder before it writes the new one.

## Using it with THEA1200

Set the slide switch to **A500**, plug the adapter into THEA1200 and turn the console on.

## If something goes wrong

| Message | What to do |
|---|---|
| No adapter found | Try another USB cable or port. Avoid USB hubs. |
| More than one adapter or Arduino found | Leave only the adapter you want to update connected. |
| Could not open COM… | Close Arduino IDE and other programs that use the port, reconnect the adapter and try again. |
| The update failed | Reconnect the adapter and run the script again. The update does not touch the bootloader, so a failed update can be repeated. |

## Going back to the old firmware

Open PowerShell in the folder and use the name of your own backup file:

```powershell
powershell -ExecutionPolicy Bypass -File .\flash-windows.ps1 -Hex backup-20261231-120000.hex
```
