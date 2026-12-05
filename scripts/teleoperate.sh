#!/usr/bin/env bash
# Extra arguments are passed to lerobot-teleoperate and override the defaults.
source "$(dirname "$0")/common.sh"
require_port "$FOLLOWER_PORT"
require_port "$LEADER_PORT"
exec lerobot-teleoperate \
  "${FOLLOWER_ARGS[@]}" \
  --robot.cameras="$CAMERAS" \
  "${LEADER_ARGS[@]}" \
  --fps="$TELEOP_FPS" \
  --display_data="$DISPLAY_DATA" \
  --display_compressed_images="$DISPLAY_COMPRESSED" \
  "$@"
