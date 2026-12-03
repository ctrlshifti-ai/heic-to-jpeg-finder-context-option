#!/bin/zsh
# Installs the "Convert to JPEG" Quick Action into Finder's right-click menu.
# Works on any Mac (Intel or Apple Silicon) running macOS 10.15 Catalina or later:
# it only uses tools built into macOS (zsh, sips, Automator).
set -e

if [ "$(uname)" != "Darwin" ]; then
  echo "This installer only works on macOS."
  exit 1
fi

here="${0:A:h}"
name="Convert to JPEG.workflow"
dest="$HOME/Library/Services"

mkdir -p "$dest"
rm -rf "$dest/$name"
cp -R "$here/$name" "$dest/"

# Files downloaded from the internet are quarantined, which can stop the
# Quick Action from running. Remove that flag from the installed copy.
xattr -dr com.apple.quarantine "$dest/$name" 2>/dev/null || true

# Tell macOS to pick up the new service, then restart Finder so the menu refreshes.
/System/Library/CoreServices/pbs -update
killall Finder 2>/dev/null || true

echo "Installed. Right-click a .heic file in Finder -> Quick Actions -> Convert to JPEG"
