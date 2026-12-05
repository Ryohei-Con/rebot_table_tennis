"""Open the cameras from config.env together and measure fps. Usage: pixi run check-cameras"""
import re, subprocess, sys, time
from lerobot.cameras.configs import ColorMode  # noqa: F401
from lerobot.cameras.realsense import RealSenseCamera, RealSenseCameraConfig

serials = sys.argv[1:] or ["138422075876", "825312073024"]
cams = {s: RealSenseCamera(RealSenseCameraConfig(serial_number_or_name=s, width=640, height=480, fps=30)) for s in serials}
try:
    for c in cams.values():
        c.connect()
    t = time.time(); n = 90
    for _ in range(n):
        for s, c in cams.items():
            c.async_read(timeout_ms=1000)
    print(f"RESULT {len(cams)} cameras, {n / (time.time() - t):.1f} Hz per camera")
finally:
    for c in cams.values():
        if c.is_connected:
            c.disconnect()
