#!/usr/bin/env bash

set -e

INSTALL_DIR="$HOME/.local/bin"
TARGET="$INSTALL_DIR/getgraphqlschema"

echo "Uninstalling getgraphqlschema..."

if [[ -f "$TARGET" ]]; then
  rm "$TARGET"
  echo "Getgraphqlschema uninstalled."
else
  echo "Getgraphqlschema installation not found."
fi
