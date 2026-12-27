#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
godot --headless --resolution 1280x720 --fixed-fps 24 --script tests/window_meter.gd
godot --headless --resolution 1280x720 --fixed-fps 24 --script tests/bridge_walk.gd
godot --headless --resolution 1280x720 --fixed-fps 24 --script tests/mount_walk.gd
for case_name in resource_scan camera_response player_checks player_routes equipment_scenario integration fire; do
  godot --headless --fixed-fps 60 --script "tests/$case_name.gd" -- "--report=res://reports/$case_name.json"
done
