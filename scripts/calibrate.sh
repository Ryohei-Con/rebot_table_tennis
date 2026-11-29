#!/usr/bin/env bash
# Usage: pixi run calibrate-follower | calibrate-leader
source "$(dirname "$0")/common.sh"
role="${1:?usage: calibrate.sh follower|leader}"; shift
case "$role" in
  follower) require_port "$FOLLOWER_PORT"; exec lerobot-calibrate "${FOLLOWER_ARGS[@]}" "$@" ;;
  leader) require_port "$LEADER_PORT"; exec lerobot-calibrate "${LEADER_ARGS[@]}" "$@" ;;
  *) echo "usage: calibrate.sh follower|leader" >&2; exit 1 ;;
esac
