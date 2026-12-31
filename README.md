Introduction
============
The code in this repository converts the signals of the original C64 and Sega Megadrive controllers and emulates USB based joysticks for use on unmodded THEC64Mini, A500 Mini, THEA1200 and SEGA Megadrive Mini consoles. 

It is meant to be installed on an Arduino compatible SparkFun Pro Micro with a male DB9 connector attached to the digital inputs.

It will also work under Windows/linux with Vice

See change log for history.

The repository also includes designs for a case to be 3D printed, as well as some Windows based tools used during debugging and development.

![Picture of case with label](https://github.com/rainisto/arcade2usb-converter/blob/new-buttons/IMG_20231115_174526.jpg?raw=true)

THEA1200
========
THEA1200 needs firmware 1.3 or newer. With older firmware, left/right acts as up/down in the carousel, although games work. Set the C64/A500 switch to A500.

Updating the firmware
=====================
See [Updating the adapter on Windows](flash/FLASHING.md). The ready-made 1.3 firmware is only for the 7-button adapter in the picture above, not for the older 4-button one. The firmware for the 4-button adapter is in the [old-firmware](https://github.com/rainisto/arcade2usb-converter/tree/old-firmware) branch.

Documentation
=============
Full documentation can be found on https://www.tsb.space/projects/c64-mini-arcade2usb-converter/ and https://github.com/wbovela/arcade2usb-converter


