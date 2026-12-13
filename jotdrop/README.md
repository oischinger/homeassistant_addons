# Home Assistant add-on: JotDrop

JotDrop is a self-hosted note app with a card-based web interface. This add-on
runs JotDrop's server locally and stores its database and server key in a
configurable directory under Home Assistant's `/media`.

## Installation

1. Add `https://github.com/oischinger/homeassistant_addons` to your Home
   Assistant add-on repositories.
2. Install **JotDrop** from the add-on store and start it.
3. Open JotDrop from the Home Assistant sidebar panel.
4. On first startup, use the one-time enrollment token printed in the add-on
   logs. Email verification codes are also written to the add-on logs.

## Configuration

### Storage

Set **MEDIA_SUBDIR** to the directory name to use under `/media`. It defaults
to `jotdrop`, so JotDrop data is stored in `/media/jotdrop`. Use a single
directory name containing only letters, numbers, dots, underscores, or
hyphens; do not include `/`.

JotDrop stores notes and image/file chunks encrypted in its SQLite database
(`cloud.db`) in that directory. The generated server key is stored beside it.
If an existing installation has data in `/data` and the selected media
directory does not yet contain a database, the add-on copies the database,
SQLite write-ahead log, and server key there on startup.

Back up the selected directory before removing the add-on.

### Direct HTTPS access

The defaults use Home Assistant's common certificate paths:

- **SSL_CERTFILE**: `/ssl/fullchain.pem`
- **SSL_KEYFILE**: `/ssl/privkey.pem`

The add-on maps `/ssl` read-only and serves HTTPS on port `8443`. If your
certificate uses different filenames, change both paths in the add-on
configuration. The certificate and key must exist and be readable when the
add-on starts. To disable direct HTTPS, clear both options; Home Assistant
ingress remains available and continues to use Home Assistant's own HTTPS
certificate. Restart the add-on after changing the paths or renewing the
certificate.

The add-on is based on
[Diexar-Labs/jotdrop](https://github.com/Diexar-Labs/jotdrop).
