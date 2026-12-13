# Home Assistant add-on: JotDrop

JotDrop is a self-hosted note app with a card-based web interface. This add-on
runs JotDrop's server locally and stores its database and server key in a
configurable directory under Home Assistant's `/media`.

## Installation

1. Add `https://github.com/oischinger/homeassistant_addons` to your Home
   Assistant add-on repositories.
2. Install **JotDrop** from the add-on store and start it.
3. Open the add-on's **Web interface** link, or visit
   `https://<home-assistant-address>:8443`.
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

The add-on maps `/ssl` read-only and serves HTTPS on port `8443`. A readable
certificate and key are required when the add-on starts. If your certificate
uses different filenames, change both paths in the add-on configuration.
Restart the add-on after changing the paths or renewing the certificate.

Ingress is not supported. Use a certificate trusted by your browser for the
address you use to open the add-on.

The add-on is based on
[Diexar-Labs/jotdrop](https://github.com/Diexar-Labs/jotdrop).
