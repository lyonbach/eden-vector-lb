#!/bin/zsh
set -e
task_folder="${0:A:h}"
exec "$task_folder/play-godot.command" --script res://tools/expedition_session.gd "$@"
