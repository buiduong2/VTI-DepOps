#!/usr/bin/env bash
set -euo pipefail

HOSTNAME="homelab.local"

DOMAINS=(
  "dashboard.lacdau.test"
  "auth.lacdau.test"
  "api.lacdau.test"
)

START_MARKER="# BEGIN LACDAU"
END_MARKER="# END LACDAU"

# Resolve the current Homelab IPv4 address
IP=$(getent ahostsv4 "$HOSTNAME" |
  awk 'NR == 1 {print $1}' || true)

if [[ -z "$IP" ]]; then
  echo "Cannot resolve $HOSTNAME"
  exit 1
fi

echo "Resolved $HOSTNAME -> $IP"

# Back up the existing hosts file
sudo cp /etc/hosts /etc/hosts.bak

TMP_FILE=$(mktemp)
trap 'rm -f "$TMP_FILE"' EXIT

# Remove the previous Lacdau block
awk -v start="$START_MARKER" -v end="$END_MARKER" '
  $0 == start { skip = 1; next }
  $0 == end { skip = 0; next }
  !skip { print }
' /etc/hosts > "$TMP_FILE"

# Generate the updated Lacdau block
{
  echo "$START_MARKER"

  for domain in "${DOMAINS[@]}"; do
    echo "$IP $domain"
  done

  echo "$END_MARKER"
} >> "$TMP_FILE"

sudo cp "$TMP_FILE" /etc/hosts

echo "Updated /etc/hosts successfully"
