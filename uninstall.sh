#!/usr/bin/env bash

set -euo pipefail

INSTALL_DIR="$HOME/.local/bin"
DATA_DIR="$HOME/.local/share/getgraphqlschema"
VENV_DIR="$DATA_DIR/venv"
TARGET="$INSTALL_DIR/getgraphqlschema"

echo "Uninstalling getgraphqlschema..."

if [[ -f "$TARGET" ]]; then
  rm "$TARGET"
  echo "getgraphqlschema uninstalled."
else
  echo "getgraphqlschema installation not found."
fi

if [[ -d "$VENV_DIR" ]]; then
  rm -rf "$VENV_DIR"
fi

if [[ -d "$DATA_DIR" ]] && [ -z "$(ls -A "$DATA_DIR" 2>/dev/null)" ]; then
  rmdir "$DATA_DIR"
fi

echo "Done."
