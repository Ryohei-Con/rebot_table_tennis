# Sourced by the other scripts: loads config.env and builds the arm arguments.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
source config.env

case "$MOTOR_FAMILY" in
  dm) : "${FOLLOWER_PORT:=/dev/ttyACM0}" ;;
  rs) : "${FOLLOWER_PORT:=can0}" ;;
  *) echo "MOTOR_FAMILY must be 'dm' or 'rs' (got '$MOTOR_FAMILY')" >&2; exit 1 ;;
esac

FOLLOWER_ARGS=(
  --robot.type=rebot_b601_follower
  --robot.motor_family="$MOTOR_FAMILY"
  --robot.port="$FOLLOWER_PORT"
  --robot.id="$FOLLOWER_ID"
)
LEADER_ARGS=(
  --teleop.type=rebot_102_leader
  --teleop.port="$LEADER_PORT"
  --teleop.id="$LEADER_ID"
)

# Fail early with a hint instead of a driver traceback.
require_port() {
  if [[ "$1" == /dev/* ]]; then
    [ -e "$1" ] || { echo "Port $1 not found. Check USB/power, 'pixi run find-port', and README (brltty)." >&2; exit 1; }
  elif ! ip link show "$1" up 2>/dev/null | grep -q .; then
    echo "CAN interface $1 is not up. Run:" >&2
    echo "  sudo ip link set $1 up type can bitrate 1000000" >&2
    exit 1
  fi
}
