#!/bin/sh
# Point the calling user's GNOME favourites at the .deb's launcher instead of
# the snap's, keeping its place in the dock. Prints "updated" on a change.
set -eu

command -v gsettings >/dev/null || exit 0

# Use the session's bus if there is one, so that a running dock follows.
bus=/run/user/$(id -u)/bus
if [ -S "$bus" ]; then
    export DBUS_SESSION_BUS_ADDRESS="unix:path=$bus"
    run=
elif command -v dbus-run-session >/dev/null; then
    run='dbus-run-session --'
else
    exit 0
fi

# Without GNOME Shell, there is no such setting.
old=$($run gsettings get org.gnome.shell favorite-apps 2>/dev/null) || exit 0

case $old in
    *"'firefox.desktop'"*) exit 0 ;; # already there: don't add it twice
    *"'firefox_firefox.desktop'"*) ;;
    *) exit 0 ;;
esac

new=$(printf '%s' "$old" | sed "s/'firefox_firefox\.desktop'/'firefox.desktop'/")
$run gsettings set org.gnome.shell favorite-apps "$new"
echo updated
