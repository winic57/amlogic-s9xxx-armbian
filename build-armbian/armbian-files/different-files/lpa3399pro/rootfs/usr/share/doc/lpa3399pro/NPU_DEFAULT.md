# LPA3399Pro NPU default path (image)

## Default

- Host kernel: mainline 6.18.33 with LPA NPU/PCIe patches (prefer injected 0031+ package).
- NPU runtime path: **USB NTB noep** (`/usr/share/npu_fw_usb_ntb_noep`).
- Power sequence: `NPU_PRECISE_POWERUP_PROFILE=golden129` via `/usr/local/bin/npu_powerctrl-gpiod`.
- systemd: `npu_transfer_proxy.service` → `/usr/local/bin/npu_startup.sh` → USB NTB noep. Boot does **not** `wl` flash or run ResNet.
- System wrappers: `npu-start`, `npu-status`, `npu-python`, `npu-infer`.
- Full smoke (writes NPU flash + ResNet): `/usr/local/bin/npu_usb_ntb_noep_rknn.sh`

## First boot checklist

1. Confirm scripts exist:
   ```bash
   ls -l /usr/local/bin/npu_usb_ntb_noep_rknn.sh /usr/local/bin/npu_powerctrl-gpiod
   cat /etc/default/npu-usb-workflow
   ```
2. Install noep firmware profile if missing:
   ```bash
   # needs source PCIe fw in /usr/share/npu_fw_pcie or NOEP_BOOT_IMG=
   /usr/local/bin/install_npu_usb_ntb_noep_profile.sh
   ```
3. Ensure board tools exist: `/usr/bin/upgrade_tool`, `/usr/bin/npu_transfer_proxy` (from vendor rootfs/SDK).
4. Run:
   ```bash
   npu-start                 # bring up USB NTB, no flash write, no RKNN
   npu-status                # 2207:0019 + USB_DEVICE
   npu-python -c 'from rknnlite.api import RKNNLite; print(RKNNLite)'
   npu-infer /root/npu_deep_test/resnet_18.rknn
   # full smoke (wl+rs + ResNet):
   /usr/local/bin/npu_usb_ntb_noep_rknn.sh
   ```

## Do not

- Do not make PCIe EP deferred/nonblock the default boot profile for eMMC images.
- Do not run `lspci` after forced EP unlink when `hw_started=0`.
- Do not replace the noep golden profile during eMMC flashing experiments.

## Related

- `docs/AMLOGIC_ROOTFS_SYNC_LIST_20260712.md`
- `docs/LPA_AMLOGIC_ALIGNMENT_AUDIT_20260712.md`

## RKNN userspace (optional)

Min NPU runtime (noep fw + proxy + scripts) is in the image. Full RKNN inference needs:

- `/opt/rknn_py39` (Python 3.7 + rknn_toolkit_lite)
- `/root/npu_deep_test/resnet_18.rknn` (+ zeros test script)

Install on a live board from host stage (do not bloat default img):

```bash
# on build host
tools/install_rknn_env_from_stage.sh   # LPA3399Pro repo
# then on board
/usr/local/bin/npu_usb_ntb_noep_rknn.sh
# expect SUMMARY … rknn_rc=0
```

Rootfs default size for lpa3399pro is 12GiB; first-boot resize is enabled for larger SD cards.
