#!/bin/sh
# Copy the calling user's Firefox profiles out of the snap. Deletes nothing.
# Prints "migrated" when it copied something.
set -eu
umask 077
cd "$HOME"

# Newer Firefox versions use ~/.config/mozilla, unless ~/.mozilla exists.
for dir in .mozilla/firefox .config/mozilla/firefox; do
    if [ -e "$dir/profiles.ini" ]; then
        exit 0
    fi
done

src=
for dir in .mozilla/firefox .config/mozilla/firefox; do
    if [ -e "snap/firefox/common/$dir/profiles.ini" ]; then
        src=snap/firefox/common/$dir
        break
    fi
done
[ -n "$src" ] || exit 0

if pgrep -u "$(id -u)" -f '^/snap/firefox/' >/dev/null; then
    echo "Firefox is running for $(id -un): close it, then run this again" >&2
    exit 1
fi

for dir in .mozilla/firefox .mozilla/firefox.migrating; do
    if [ -e "$dir" ]; then
        echo "$HOME/$dir is in the way (interrupted copy?): check it by hand" >&2
        exit 1
    fi
done

mkdir -p .mozilla
cp -a "$src" .mozilla/firefox.migrating

# A profile records the path of the Firefox that last used it. With the snap's
# path still there, the .deb ignores the profile and starts with an empty one.
for ini in .mozilla/firefox.migrating/*/compatibility.ini; do
    [ -e "$ini" ] || continue
    sed -i -E 's,^(LastPlatformDir|LastAppDir)=/snap/firefox/[^/]+/usr/,\1=/usr/,' "$ini"
done

mv -T .mozilla/firefox.migrating .mozilla/firefox
echo migrated
