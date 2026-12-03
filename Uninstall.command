#!/bin/zsh
# Removes the "Convert to JPEG" Quick Action.
rm -rf "$HOME/Library/Services/Convert to JPEG.workflow"
/System/Library/CoreServices/pbs -update
killall Finder 2>/dev/null || true
echo "Uninstalled."
