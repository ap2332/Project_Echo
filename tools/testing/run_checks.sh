#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
for case_name in resource_scan camera_response player_checks player_routes equipment_scenario integration fire; do
  godot --headless --fixed-fps 60 --script "tests/$case_name.gd" -- "--report=res://reports/$case_name.json"
done
