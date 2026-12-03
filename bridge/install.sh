#!/bin/sh
# Adds Handheld's plugin and board skill to Hermes. Hermes loads it straight away, so no restart is needed.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
H="${HERMES_HOME:-$HOME/.hermes}"
HERMES="${HANDHELD_HERMES:-hermes}"
[ -d "$H" ] || { echo "No Hermes folder at $H"; exit 1; }
if [ -d "$H/plugins/talaria-push" ]; then "$HERMES" plugins disable talaria-push || true; fi  # its earlier name
mkdir -p "$H/plugins/handheld-push" "$H/handheld/boards"
chmod 700 "$H/handheld"
cp "$HERE"/handheld-push/*.py "$HERE"/handheld-push/plugin.yaml "$HERE"/handheld-push/page.html "$H/plugins/handheld-push/"
cp -R "$HERE"/handheld-push/skills "$H/plugins/handheld-push/"
rm -rf "$H/skills/productivity/handheld-boards"  # where earlier versions kept it; the plugin brings its own now
[ -f "$H/config.yaml" ] && cp "$H/config.yaml" "$H/config.yaml.before-handheld-$(date +%Y%m%d-%H%M%S)"
"$HERMES" plugins enable handheld-push
echo
echo "Installed. To connect an iPhone: hermes handheld"
echo "To undo: $HERE/uninstall.sh"
