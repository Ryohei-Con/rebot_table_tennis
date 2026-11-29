"""Read-only check of the B601-DM follower motors (no enable, no writes).

Usage: pixi run check-follower [port]
"""

import sys
import time

from motorbridge import Controller

from lerobot.robots.rebot_b601_follower.motor_family import MOTOR_PROFILES, MotorFamily

profile = MOTOR_PROFILES[MotorFamily.DM]
port = sys.argv[1] if len(sys.argv) > 1 else "/dev/ttyACM0"
bus = Controller.from_dm_serial(serial_port=port, baud=921600)
motors = {
    name: bus.add_damiao_motor(send_id, recv_id, profile.motor_models[name])
    for name, (send_id, recv_id) in profile.motor_can_ids.items()
}
try:
    for name, motor in motors.items():
        send_id, recv_id = profile.motor_can_ids[name]
        label = f"{name:<14} id=0x{send_id:02X} fb=0x{recv_id:02X}"
        try:
            mode = motor.damiao_get_param_u32(10, 300)  # register 10: control mode
            print(f"{label}  OK  mode={mode}")
        except Exception as e:
            print(f"{label}  register read NG: {e}")
        try:
            for _ in range(5):
                motor.request_feedback()
                time.sleep(0.02)
                bus.poll_feedback_once()
            state = motor.get_state()
            print(f"{'':<14} feedback: {state if state else 'none'}")
        except Exception as e:
            print(f"{'':<14} feedback NG: {e}")
finally:
    bus.close_bus()
    bus.close()
