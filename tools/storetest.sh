#!/bin/sh
# Purchase tests against Apple's simulated store. Stops after three minutes: a stuck simulator hangs rather than failing.
cd "$(dirname "$0")/.."
DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer} perl -e 'alarm 180; exec @ARGV' nice -n 15 xcodebuild test -project Handheld.xcodeproj -scheme Handheld -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' -derivedDataPath build/dd > build/test.log 2>&1 || echo "Did not finish cleanly. See build/test.log."
grep -E "error:|Test Case.*(passed|failed)|TEST (SUCC|FAIL)" build/test.log | sed "s#$PWD/##" | cut -c1-220
