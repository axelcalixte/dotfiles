#!/usr/bin/env bash
# Lets games use the GameCube controller adapters. Needs sudo, home only.
set -euo pipefail

rule() {
  echo "SUBSYSTEM==\"usb\", ENV{DEVTYPE}==\"usb_device\", ATTRS{idVendor}==\"$2\", ATTRS{idProduct}==\"$3\", MODE=\"0666\"" |
    sudo tee "/etc/udev/rules.d/$1.rules"
}
rule 51-gcadapter 057e 0337
rule 51-losslessadapter 2e8a 102b

sudo udevadm control --reload-rules
sudo udevadm trigger
