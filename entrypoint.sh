#!/bin/sh
set -eu

DATA_DIR="${TENEO_BEACON_HOME:-/data}"
CONFIG_DIR="${TENEO_BEACON_CONFIG_DIR:-$DATA_DIR/.teneo-beacon}"
MACHINE_ID_FILE="${TENEO_MACHINE_ID_FILE:-$DATA_DIR/machine-id}"

mkdir -p "$DATA_DIR" "$CONFIG_DIR"

# Debian slim images have no /etc/machine-id. Persist one so device identity
# stays stable if the Beacon prefers machine-id over the on-disk device_id.
if [ ! -s "$MACHINE_ID_FILE" ]; then
  if [ -r /proc/sys/kernel/random/uuid ]; then
    tr -d '-' < /proc/sys/kernel/random/uuid > "$MACHINE_ID_FILE"
  else
    dd if=/dev/urandom bs=16 count=1 2>/dev/null | od -An -tx1 | tr -d ' \n' > "$MACHINE_ID_FILE"
    echo >> "$MACHINE_ID_FILE"
  fi
fi

export HOME="$DATA_DIR"
export TENEO_BEACON_CONFIG_DIR="$CONFIG_DIR"
export TENEO_MACHINE_ID_FILE="$MACHINE_ID_FILE"

if [ -n "${TENEO_COUNTRY:-}" ]; then
  set -- --country "$TENEO_COUNTRY" "$@"
fi

exec /usr/local/bin/teneo-beacon "$@"
