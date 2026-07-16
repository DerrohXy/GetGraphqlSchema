#!/usr/bin/env bash

set -e

INSTALL_DIR="$HOME/.local/bin"
VENV_DIR="$INSTALL_DIR/getgraphqlschemavenv"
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
