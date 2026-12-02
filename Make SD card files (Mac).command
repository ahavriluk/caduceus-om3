#!/bin/bash
# Unofficial video-sharpening alpha.2: diagnostic test version, not upstream stable.
cd "$(dirname "$0")"
if ! command -v python3 >/dev/null 2>&1; then
  echo "Python 3 is needed. macOS will offer to install it (Command Line Tools); then double-click this again."
  xcode-select --install 2>/dev/null
  read -n 1 -s -r -p "Press any key to close."; exit 1
fi
python3 firmware/patch.py --release v0.40.3-video-sharpening-alpha.2 "$@"
echo
read -n 1 -s -r -p "Press any key to close."
