#!/bin/zsh
# An isolated, playable phone layout preview with an equipped hangar to explore.
set -e
task_folder="${0:A:h}"
exec "$task_folder/play-godot.command" --script res://tools/preview_phone.gd -- --phone-preview --preview-hangar
