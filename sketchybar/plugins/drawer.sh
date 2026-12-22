#!/bin/bash
STATE=$(sketchybar --query drawer | jq -r '.icon.value')
DRAWER_FLAG="/tmp/sketchybar_drawer_open"

if [ "$STATE" = "" ]; then
  # Open drawer: show right utilities, collapse music to icon-only, and collapse AeroSpace
  touch "$DRAWER_FLAG"
  sketchybar --animate tanh 15 \
             --set drawer icon= \
             --set volume_icon drawing=on \
             --set bluetooth drawing=on \
             --set control_center drawing=on \
             --set warp drawing=on \
             --set sysmon drawing=on \
             --set mic drawing=on \
             --set trash drawing=on \
             --set github drawing=on \
             --set utilities drawing=on \
             --set audio_toggle drawing=on \
             --set theme_picker drawing=on \
             --set music position=left popup.align=left label.drawing=off \
             --set music.badge.spotify drawing=off \
             --set music.badge.vlc drawing=off \
             --set music.badge.mpd drawing=off \
             --set music.mpv_window drawing=off \
             --set '/space\..*/' drawing=off \
             --set spaces.pill drawing=off \
             --set app_switcher_sep drawing=off \
             --set aero_root_layout drawing=off \
             --set aero_toggle drawing=off \
             --set aero.pill drawing=off
  sketchybar --remove '/app\.switcher\..*/' 2>/dev/null
else
  # Close drawer: hide right utilities and restore music + AeroSpace
  rm -f "$DRAWER_FLAG"
  sketchybar --animate tanh 15 \
             --set drawer icon= \
             --set volume_icon drawing=off \
             --set bluetooth drawing=off \
             --set control_center drawing=off \
             --set warp drawing=off \
             --set sysmon drawing=off \
             --set mic drawing=off \
             --set trash drawing=off \
             --set github drawing=off \
             --set utilities drawing=off \
             --set audio_toggle drawing=off \
             --set theme_picker drawing=off popup.drawing=off \
             --set music position=center popup.align=center label.drawing=on \
             --set aero_toggle drawing=on \
             --set aero.pill drawing=on

  if [ ! -f /tmp/aerospace_disabled ]; then
    sketchybar --set spaces.pill drawing=on \
               --set app_switcher_sep drawing=on \
               --set aero_root_layout drawing=on \
               --set '/space\..*/' drawing=on
    sketchybar --trigger aerospace_workspace_change --trigger app_switcher_update --trigger space_windows_change
  fi
  sketchybar --trigger media_change
fi
