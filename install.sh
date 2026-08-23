#!/usr/bin/env bash

set -euo pipefail

INSTALL_DIR="$HOME/.local/bin"
DATA_DIR="$HOME/.local/share/getgraphqlschema"
VENV_DIR="$DATA_DIR/venv"
TARGET="$INSTALL_DIR/getgraphqlschema"
SOURCE="./getgraphqlschema.py"

echo "Installing getgraphqlschema..."

if [ ! -f "$SOURCE" ]; then
  echo "Error: $SOURCE not found in current directory"
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required but was not found on PATH"
  exit 1
fi

mkdir -p "$INSTALL_DIR"
mkdir -p "$DATA_DIR"
cp "$SOURCE" "$TARGET"
chmod +x "$TARGET"

echo "Setting up python virtual environment..."

python3 -m venv "$VENV_DIR"

echo "Installing python dependencies..."

"$VENV_DIR/bin/python3" -m pip install --upgrade pip
"$VENV_DIR/bin/python3" -m pip install graphql-core

sed -i.bak "1s|.*|#!$VENV_DIR/bin/python3|" "$TARGET"
rm -f "$TARGET.bak"

echo "Installed to $TARGET"

case "$(basename "${SHELL:-}")" in
  zsh)
    SHELL_RC="$HOME/.zshrc"
    ;;
  bash)
    SHELL_RC="$HOME/.bashrc"
    ;;
  *)
    SHELL_RC="$HOME/.profile"
    ;;
esac

PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'

if ! grep -qF "$PATH_LINE" "$SHELL_RC" 2>/dev/null; then
  echo "" >> "$SHELL_RC"
  echo "# Added by getgraphqlschema installer" >> "$SHELL_RC"
  echo "$PATH_LINE" >> "$SHELL_RC"
  echo "Updated PATH in $SHELL_RC"
else
  echo "PATH already configured in $SHELL_RC"
fi

echo ""
echo "Done."
echo "Restart your shell or run: source $SHELL_RC"
echo "Then you can use: getgraphqlschema"
