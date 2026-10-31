#!/bin/zsh
# Launch the native game using the user's installed Godot, without a browser/server.
set -e
task_project="${0:A:h}/godot"
task_engine=""
for task_candidate in "/Applications/Godot.app/Contents/MacOS/Godot" "$HOME/Desktop/Godot.app/Contents/MacOS/Godot" "$HOME/Downloads/Godot.app/Contents/MacOS/Godot"; do
  if [[ -x "$task_candidate" ]]; then
    task_engine="$task_candidate"
    break
  fi
done
if [[ -z "$task_engine" ]]; then
  print 'Godot bulunamadı. Godot.app uygulamasını Applications, Desktop veya Downloads klasörüne koy.'
  read 'task_reply?Kapatmak için Enter: '
  exit 1
fi
"$task_engine" --headless --editor --path "$task_project" --import --quit
exec "$task_engine" --path "$task_project" "$@"
