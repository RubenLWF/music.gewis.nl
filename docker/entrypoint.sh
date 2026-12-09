#!/bin/sh
# Starts the virtual display, the noVNC view of it, and Spotify. Spotify runs in
# the foreground: when it exits, so does the container.
set -eu

display_number="${DISPLAY#:}"
display_socket="/tmp/.X11-unix/X${display_number}"

# A container restart keeps /tmp, and Xvfb refuses to start over an old lock.
rm -f "/tmp/.X${display_number}-lock" "$display_socket"

# Xvfb only creates its socket directory when it runs as root.
mkdir -p /tmp/.X11-unix
chmod 1777 /tmp/.X11-unix

Xvfb "$DISPLAY" -screen 0 1280x800x24 -nolisten tcp &

for _ in $(seq 1 50); do
    [ -S "$display_socket" ] && break
    sleep 0.1
done
if [ ! -S "$display_socket" ]; then
    echo "Xvfb did not start on display $DISPLAY" >&2
    exit 1
fi

# Keeps the Spotify window maximised to the whole display.
matchbox-window-manager -use_titlebar no &

# No VNC password: the Keycloak login in front of port 6080 is the only lock.
x11vnc -display "$DISPLAY" -localhost -rfbport 5900 -forever -shared -nopw -quiet &
websockify --web /usr/share/novnc 6080 localhost:5900 &

# Chromium's sandbox needs user namespaces, which the default seccomp profile
# does not grant. The container is the isolation boundary instead.
exec dbus-run-session -- spotify --no-sandbox --password-store=basic
