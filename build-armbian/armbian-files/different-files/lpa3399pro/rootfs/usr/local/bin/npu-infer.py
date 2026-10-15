#!/usr/bin/env python3
"""Load an RKNN 1.7 model on RK1808 USB NTB and run one inference.

Usage:
  npu-infer /path/to/model.rknn [H W C]
Default input is zeros of shape 224x224x3 uint8 (ResNet-style).

Picks USB_DEVICE when PCIE + USB both show up. Override with NPU_DEVICE_ID.
"""
import os
import sys
import platform
import subprocess

os.environ.setdefault("LD_LIBRARY_PATH", "/usr/lib:/usr/local/lib")

from rknnlite.api import RKNNLite  # noqa: E402


def usb_device_id():
    env = os.environ.get("NPU_DEVICE_ID")
    if env:
        return env
    try:
        out = subprocess.check_output(
            ["/usr/bin/npu_transfer_proxy", "devices"],
            stderr=subprocess.STDOUT,
            universal_newlines=True,
        )
    except (OSError, subprocess.CalledProcessError):
        return None
    usb = None
    count = 0
    for line in out.splitlines():
        parts = line.split()
        if len(parts) >= 3 and parts[-1] in ("USB_DEVICE", "PCIE"):
            count += 1
            if parts[-1] == "USB_DEVICE":
                usb = parts[0]
    if count > 1:
        return usb
    return None


def main():
    if len(sys.argv) < 2:
        print(__doc__.strip(), file=sys.stderr)
        return 2
    model = sys.argv[1]
    h, w, c = 224, 224, 3
    if len(sys.argv) >= 5:
        h, w, c = int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])

    import numpy as np

    device_id = usb_device_id()
    rknn = RKNNLite()
    ret = rknn.load_rknn(model)
    if ret != 0:
        print("load_rknn failed", ret, file=sys.stderr)
        return ret
    target = None if platform.machine() == "aarch64" else "rk1808"
    kwargs = {}
    if device_id:
        kwargs["device_id"] = device_id
        print("device_id", device_id)
    ret = rknn.init_runtime(target=target, **kwargs)
    if ret != 0:
        print("init_runtime failed", ret, file=sys.stderr)
        return ret
    img = np.zeros((h, w, c), dtype=np.uint8)
    outputs = rknn.inference(inputs=[img])
    print("outputs", len(outputs), [tuple(o.shape) for o in outputs])
    rknn.release()
    return 0


if __name__ == "__main__":
    sys.exit(main())
