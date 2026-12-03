#!/bin/sh
# Takes the App Store screenshots (6.9-inch iPhone) from the sample data, the same way every time.
set -eu
cd "$(dirname "$0")/.."
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
D=$(xcrun simctl list devices available | grep "iPhone 17 Pro Max" | head -1 | grep -oE '[0-9A-F-]{36}')
ID=$(sed -n 's/^APP_ID = "\(.*\)".*/\1/p' tools/genproj.py)
nice -n 15 xcodebuild -project Handheld.xcodeproj -scheme Handheld -configuration Debug -destination "id=$D" -derivedDataPath build/shots SWIFT_ACTIVE_COMPILATION_CONDITIONS="DEBUG SIDELOAD" build > build/shots.log 2>&1 || { grep error: build/shots.log | head; exit 1; }
xcrun simctl shutdown "$D" 2>/dev/null || true; xcrun simctl boot "$D"  # nothing left open over the app
xcrun simctl bootstatus "$D" -b >/dev/null
H=$(date +%-I); xcrun simctl status_bar "$D" override --time "$H:41" --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularMode active --cellularBars 4
xcrun simctl ui "$D" appearance light; xcrun simctl ui "$D" content_size large
xcrun simctl uninstall "$D" "$ID" 2>/dev/null || true
xcrun simctl install "$D" build/shots/Build/Products/Debug-iphonesimulator/Handheld.app
xcrun simctl spawn "$D" defaults write "$ID" demo -bool YES; xcrun simctl spawn "$D" defaults write "$ID" installed -bool YES
mkdir -p store/screenshots; rm -f store/screenshots/*.png
shot() { # name, place in the app
    SIMCTL_CHILD_HANDHELD_SHOW="handheldforhermes://$2" xcrun simctl launch --terminate-running-process "$D" "$ID" >/dev/null
    sleep "${WAIT:-9}"
    xcrun simctl io "$D" screenshot "store/screenshots/$1.png" >/dev/null 2>&1; echo "$1"
}
shot 3-today today >/dev/null  # the first launch is slower
shot 1-live session/demo-live; shot 2-board board/job-search; shot 3-today today; shot 4-manage manage
shot 5-brief brief; shot 6-chat session/demo-jobs; shot 7-progress progress; shot 8-privacy privacy
xcrun simctl status_bar "$D" clear
