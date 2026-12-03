#!/bin/zsh
# Builds the two files to attach to a GitHub release:
#   dist/Convert-to-JPEG-<version>.pkg      double-click to install
#   dist/Uninstall-Convert-to-JPEG.pkg      double-click to remove
# Usage: ./make-release.sh 1.0.0
set -e

version="$1"
if [ -z "$version" ]; then
  echo "Usage: ./make-release.sh <version>   e.g. ./make-release.sh 1.0.0"
  exit 1
fi

here="${0:A:h}"
dist="$here/dist"
work="$dist/work"
id="io.github.ctrlshifti-ai.heic-to-jpeg-finder-context-option"

rm -rf "$work"
mkdir -p "$work"

# Build from clean copies: strip the hidden macOS metadata (extended attributes)
# this Mac adds to files, and stop the tools adding "._" files for it.
export COPYFILE_DISABLE=1
cp -R "$here/pkg" "$work/pkg"
xattr -cr "$work/pkg"

# Writes an Installer "distribution" file. It installs into the current user's
# home folder only (no admin password), runs natively on Intel and Apple Silicon
# (no Rosetta prompt) and needs macOS 10.15 or later.
write_distribution() {
  local file="$1" title="$2" pkg_id="$3" component="$4" done_page="$5"
  cat > "$file" <<XML
<?xml version="1.0" encoding="utf-8"?>
<installer-gui-script minSpecVersion="2">
  <title>$title</title>
  <conclusion file="$done_page" mime-type="text/html"/>
  <domains enable_anywhere="false" enable_currentUserHome="true" enable_localSystem="false"/>
  <options customize="never" require-scripts="false" hostArchitectures="x86_64,arm64"/>
  <allowed-os-versions><os-version min="10.15"/></allowed-os-versions>
  <choices-outline><line choice="default"/></choices-outline>
  <choice id="default" title="$title"><pkg-ref id="$pkg_id"/></choice>
  <pkg-ref id="$pkg_id" version="$version">$component</pkg-ref>
</installer-gui-script>
XML
}

# --- Installer -------------------------------------------------------------
# The payload mirrors where the file ends up: ~/Library/Services/...
mkdir -p "$work/root/Library/Services"
cp -R "$here/Convert to JPEG.workflow" "$work/root/Library/Services/"
xattr -cr "$work/root"

pkgbuild --quiet \
  --root "$work/root" \
  --install-location "/" \
  --scripts "$work/pkg/install-scripts" \
  --identifier "$id" \
  --version "$version" \
  "$work/install-component.pkg"

write_distribution "$work/install.xml" "Convert to JPEG" "$id" \
  "install-component.pkg" "install-done.html"

productbuild --quiet \
  --distribution "$work/install.xml" \
  --package-path "$work" \
  --resources "$work/pkg/resources" \
  "$dist/Convert-to-JPEG-$version.pkg"

# --- Uninstaller -----------------------------------------------------------
# No files to install: its script just deletes the Quick Action.
pkgbuild --quiet \
  --nopayload \
  --scripts "$work/pkg/uninstall-scripts" \
  --identifier "$id.uninstall" \
  --version "$version" \
  "$work/uninstall-component.pkg"

write_distribution "$work/uninstall.xml" "Uninstall Convert to JPEG" "$id.uninstall" \
  "uninstall-component.pkg" "uninstall-done.html"

productbuild --quiet \
  --distribution "$work/uninstall.xml" \
  --package-path "$work" \
  --resources "$work/pkg/resources" \
  "$dist/Uninstall-Convert-to-JPEG.pkg"

rm -rf "$work"
xattr -c "$dist/Convert-to-JPEG-$version.pkg" "$dist/Uninstall-Convert-to-JPEG.pkg"
echo "Built:"
echo "  $dist/Convert-to-JPEG-$version.pkg"
echo "  $dist/Uninstall-Convert-to-JPEG.pkg"
