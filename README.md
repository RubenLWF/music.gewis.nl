# music.gewis.nl

The Spotify desktop client at <https://music.gewis.nl>, so anyone in the GEWIS
room can pick the music from a browser. It is signed in to the same account as
the bar's Spotify Connect speaker on pcgewisb, so whatever it plays comes out of
the room's speakers.

| Path | What it is |
| --- | --- |
| `docker/` | The image: Spotify on a virtual display, shown through noVNC on port 6080, without noVNC's control bar and with the tab titled "GEWIS Spotify" |
| `deploy/prod/deployment.yaml` | One Spotify pod |
| `deploy/prod/pvc.yaml` | The Longhorn volume holding the Spotify sign-in session |
| `deploy/prod/novnc.yaml` | noVNC at `music.gewis.nl`, behind a Keycloak login |

`GEWIS/k8s-apps` lists this repository under `CBC/music/`, and Flux deploys
`deploy/prod/` into the namespace `music-prod`.

Without the control bar there is no on-screen keyboard button, so typing (for
example in Spotify's search) needs a physical keyboard.

## Image

`.github/workflows/image.yml` builds `docker/Dockerfile` and pushes it to
`ghcr.io/rubenlwf/music.gewis.nl`. A tag `vX.Y.Z` publishes `X.Y.Z`, which is
the tag `deploy/prod/deployment.yaml` pins. The package is public, so the
cluster pulls it without a pull secret.

## Access

The Keycloak login is the only lock: noVNC has no password of its own, and the
NetworkPolicy in `novnc.yaml` admits only Traefik to port 6080. Any GEWIS
account may log in. `music.gewis.nl` points at router02, which only answers
from inside TU/e. The Keycloak client `music-prod` is declared in
`terraform/50_keycloak-config` in GEWIS/infra.

## Spotify sign-in

The session lives on the `spotify-session` volume and survives pod restarts and
new image versions. When Spotify shows its login screen at `music.gewis.nl`,
sign in with the bar's account by scanning the QR code with a phone that is
signed in to it.
