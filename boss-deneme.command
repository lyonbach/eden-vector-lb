#!/bin/zsh
# A galaxy-final boss and ship-reward test, isolated from the real campaign save.
set -e
task_folder="${0:A:h}"
exec "$task_folder/play-godot.command" --script res://tools/preview_campaign.gd -- --preview-final-boss
