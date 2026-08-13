#!/usr/bin/env bash
#
# Patches shopify.app.toml's client_id and name fields in place, from
# CLIENT_ID/APP_NAME env vars. One shopify.app.toml is maintained in this
# repo (not a separate file per environment) — the deploy/validate
# pipeline renders it with the deploying environment's values before
# every run, sourced from that GitHub Environment's variables (dev/
# staging/production each set their own CLIENT_ID/APP_NAME under the
# same names, same pattern as the SHOPIFY_APP_AUTOMATION_TOKEN secret).
#
# Usage:
#   CLIENT_ID=... APP_NAME=... ./scripts/render-app-config.sh [path/to/shopify.app.toml]

set -euo pipefail

: "${CLIENT_ID:?CLIENT_ID env var is required}"
: "${APP_NAME:?APP_NAME env var is required}"

CONFIG_FILE="${1:-shopify.app.toml}"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "error: config file not found: $CONFIG_FILE" >&2
  exit 1
fi

# Escape backslash, ampersand, and the sed delimiter so values containing
# them (e.g. an app name like "Smith & Co App" or "Client/App") substitute
# as literal text instead of corrupting or breaking the sed expression.
escape_for_sed_replacement() {
  printf '%s' "$1" | sed -e 's/[\&/]/\\&/g'
}

CLIENT_ID_ESCAPED="$(escape_for_sed_replacement "$CLIENT_ID")"
APP_NAME_ESCAPED="$(escape_for_sed_replacement "$APP_NAME")"

sed \
  -e "s/^client_id = .*/client_id = \"$CLIENT_ID_ESCAPED\"/" \
  -e "s/^name = .*/name = \"$APP_NAME_ESCAPED\"/" \
  "$CONFIG_FILE" > "$CONFIG_FILE.tmp"
mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
