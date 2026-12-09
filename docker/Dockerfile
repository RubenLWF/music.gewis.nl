# The Spotify desktop client on a virtual display, shown through noVNC.
FROM debian:trixie-slim

ARG SPOTIFY_UID=1000

ENV DEBIAN_FRONTEND=noninteractive \
    DISPLAY=:99 \
    TZ=Europe/Amsterdam

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates curl tzdata procps \
        xvfb x11vnc novnc websockify dbus-x11 matchbox-window-manager \
        fonts-noto-core fonts-noto-cjk fonts-noto-color-emoji \
    && install -d /etc/apt/keyrings \
    && curl -fsSL -o /etc/apt/keyrings/spotify.asc \
        https://download.spotify.com/debian/pubkey_5384CE82BA52C83A.asc \
    && echo "deb [signed-by=/etc/apt/keyrings/spotify.asc] https://repository.spotify.com stable non-free" \
        > /etc/apt/sources.list.d/spotify.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends spotify-client \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --uid "${SPOTIFY_UID}" --shell /usr/sbin/nologin spotify \
    && mkdir -p /home/spotify/.config/spotify \
    && chown -R spotify:spotify /home/spotify

COPY docker/entrypoint.sh /opt/music/entrypoint.sh

USER spotify
WORKDIR /home/spotify
EXPOSE 6080

ENTRYPOINT ["sh", "/opt/music/entrypoint.sh"]
