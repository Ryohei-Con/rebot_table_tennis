#!/usr/bin/env bash
# Extra arguments are passed to lerobot-record and override the defaults.
# Add episodes to an existing dataset with: pixi run record --resume=true
source "$(dirname "$0")/common.sh"
require_port "$FOLLOWER_PORT"
require_port "$LEADER_PORT"
# lerobot-record refuses to overwrite an existing dataset, even an empty one
# left behind by a run that failed while connecting.
if [ -e "data/$REPO_ID" ] && [[ " $* " != *" --resume=true "* ]]; then
  echo "data/$REPO_ID already exists. Use another REPO_ID, add --resume=true," >&2
  echo "or delete the directory if nothing was recorded in it." >&2
  exit 1
fi
exec lerobot-record \
  "${FOLLOWER_ARGS[@]}" \
  --robot.cameras="$CAMERAS" \
  "${LEADER_ARGS[@]}" \
  --dataset.repo_id="$REPO_ID" \
  --dataset.root="data/$REPO_ID" \
  --dataset.no_stamp=true \
  --dataset.single_task="$TASK" \
  --dataset.num_episodes="$NUM_EPISODES" \
  --dataset.episode_time_s="$EPISODE_TIME_S" \
  --dataset.reset_time_s="$RESET_TIME_S" \
  --dataset.push_to_hub="$PUSH_TO_HUB" \
  --display_data="$DISPLAY_DATA" \
  --display_compressed_images="$DISPLAY_COMPRESSED" \
  "$@"
