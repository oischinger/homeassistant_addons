# Home Assistant add-on: Dumb Drop

A simple file upload application with a drag-and-drop interface, powered by
the [DumbDrop Docker image](https://github.com/DumbWareio/DumbDrop).

## Installation

1. Add `https://github.com/oischinger/homeassistant_addons` to your Home
   Assistant add-on repositories.
2. Install **Dumb Drop** from the add-on store and start it.
3. Open the add-on's Web UI. The upstream app's default credentials are
   `admin:admin`.

The Home Assistant ingress panel is proxied to support its URL prefix. Direct
Web UI access remains available on port 3000.

Uploaded files are stored in `/media/dumbdrop/`.

## Configuration

On the add-on's **Configuration** tab:

- **SHOW_FILE_LIST** enables listing, downloading, and deleting uploaded files.
  It is disabled by default.
- **DUMBDROP_PIN** sets optional PIN protection. Leave it empty to disable PIN
  protection. DumbDrop requires PINs to contain 4–10 digits.

Restart the add-on after changing its configuration.

This add-on is based on
[jdeath/homeassistant-addons](https://github.com/jdeath/homeassistant-addons).
