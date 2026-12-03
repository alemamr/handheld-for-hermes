#!/bin/sh
# Removes the push plugin and board skill. Your boards and their history stay in ~/.hermes/handheld.
set -eu
H="${HERMES_HOME:-$HOME/.hermes}"
hermes plugins disable handheld-push || true
rm -rf "$H/plugins/handheld-push" "$H/skills/productivity/handheld-boards"
echo "Removed."
