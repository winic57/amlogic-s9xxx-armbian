#!/usr/bin/env bash
set -euo pipefail

# systemd npu_transfer_proxy.service used to exec npu_mainline_usb_ntb_boot.sh
# with FW_DIR=/usr/share/npu_fw (missing on USB-NTB images) and FW_PROFILE=factory.
# Boot path is USB NTB noep + golden129. Do not persist-write NPU flash or run
# the ResNet smoke test on every boot; use npu_usb_ntb_noep_rknn.sh for that.

export NPU_POWERCTRL="${NPU_POWERCTRL:-/usr/local/bin/npu_powerctrl-gpiod}"
export START_PROXY="${START_PROXY:-1}"
export RS_TIMEOUT="${RS_TIMEOUT:-180}"
export POWER_INIT_FIRST="${POWER_INIT_FIRST:-1}"
export RUN_RKNN="${RUN_RKNN:-0}"
export WRITE_IMAGES_BEFORE_RS="${WRITE_IMAGES_BEFORE_RS:-0}"

BOOT_SCRIPT="${NPU_BOOT_SCRIPT:-/usr/local/bin/npu_usb_ntb_noep_rknn.sh}"

echo '=== RK3399Pro NPU USB ramboot startup ==='
echo "NPU_POWERCTRL=${NPU_POWERCTRL}"
echo "BOOT_SCRIPT=${BOOT_SCRIPT}"
echo "POWER_INIT_FIRST=${POWER_INIT_FIRST}"
echo "RUN_RKNN=${RUN_RKNN}"
echo "WRITE_IMAGES_BEFORE_RS=${WRITE_IMAGES_BEFORE_RS}"

exec "${BOOT_SCRIPT}"
