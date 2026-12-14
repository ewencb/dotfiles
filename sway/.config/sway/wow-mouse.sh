#!/bin/sh
# Remap the mouse's side wheel and forward button to keys, only while WoW is focused.
# Needs ydotoold running with its socket at /run/ydotoold/socket.

MATCH="World of Warcraft"
YDO="env YDOTOOL_SOCKET=/run/ydotoold/socket ydotool key"

# Kernel keycodes: 107 End, 102 Home, 110 Insert
BIND="bindsym --whole-window button6 exec $YDO 107:1 107:0; \
bindsym --whole-window button7 exec $YDO 102:1 102:0; \
bindsym --whole-window BTN_FORWARD exec $YDO 110:1 110:0"

UNBIND="unbindsym --whole-window button6; \
unbindsym --whole-window button7; \
unbindsym --whole-window BTN_FORWARD"

state=off

swaymsg -t subscribe -m '["window"]' |
    jq --unbuffered -r 'select(.change == "focus" or (.change == "title" and .container.focused)) | .container.name' |
    while read -r name; do
        if [ "$name" = "$MATCH" ]; then
            [ "$state" = off ] && swaymsg "$BIND" >/dev/null && state=on
        else
            [ "$state" = on ] && swaymsg "$UNBIND" >/dev/null && state=off
        fi
    done
