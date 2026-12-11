# Home Assistant add-on: Flatnotes

A self-hosted, database-less note-taking web app that uses a flat folder of
Markdown files for storage. It is based on
[dullage/flatnotes](https://github.com/dullage/flatnotes).

## Installation

1. Add `https://github.com/oischinger/homeassistant_addons` to your Home
   Assistant add-on repositories.
2. Install **Flatnotes** from the add-on store.
3. To use a Home Assistant user's credentials, set **Authentication type** to
   `homeassistant` and set **HA auth username** to that user's Home Assistant
   username. Flatnotes checks the submitted password with Home Assistant and
   does not store it. Flatnotes still issues its own session token, so configure
   **Secret key** as usual.
4. Start the add-on and open its Web UI or ingress.

Flatnotes data is stored in `/config/addons_config/flatnotes`.

The add-on uses Home Assistant's Supervisor authentication API for this mode.
Other authentication modes continue to use Flatnotes' built-in behavior.

This add-on is based on
[jdeath/homeassistant-addons](https://github.com/jdeath/homeassistant-addons).
