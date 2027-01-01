#!/bin/bash
# The same game on a Mac: builds it, plays it with the test player, then plays it with a real keyboard. usage: mac.sh <part>...
set -u; mkdir -p shots; APP=$PWD/out/Build/Products/Release-maccatalyst/PramDad.app
[ -d "$APP" ] || { [ -n "${CI:-}" ] || { echo "This changes the project file, so it only runs on a test copy"; exit 1; }; sed -i "" 's/TARGETED_DEVICE_FAMILY = 1;/TARGETED_DEVICE_FAMILY = "1,2"; SUPPORTS_MACCATALYST = YES; DERIVE_MACCATALYST_PRODUCT_BUNDLE_IDENTIFIER = NO;/' PramDad.xcodeproj/project.pbxproj
  xcodebuild -project PramDad.xcodeproj -scheme PramDad -configuration Release -destination 'generic/platform=macOS,variant=Mac Catalyst' -derivedDataPath out ONLY_ACTIVE_ARCH=YES ARCHS=$(uname -m) CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO build > mac.log 2>&1 || { grep -E "error:" mac.log | sort -u | head -40; tail -5 mac.log; exit 1; }; codesign -s - --force --deep "$APP"; }
cat > keys.swift <<'S'
import CoreGraphics
import Foundation
// presses the keys named, together, for so many seconds: keys <seconds> <code>...
let a = CommandLine.arguments.dropFirst().compactMap { Double($0) }, src = CGEventSource(stateID: .hidSystemState)
var flags = CGEventFlags()
func go(_ k: Double, _ d: Bool) {
    guard let e = CGEvent(keyboardEventSource: src, virtualKey: CGKeyCode(k), keyDown: d) else { return print("no event") }
    if k == 56 { e.type = .flagsChanged; flags = d ? .maskShift : [] }
    e.flags = flags; e.post(tap: .cghidEventTap)
}
for k in a.dropFirst() { go(k, true); usleep(40_000) }
Thread.sleep(forTimeInterval: a[0])
for k in a.dropFirst().reversed() { go(k, false); usleep(40_000) }
S
swiftc keys.swift -o keys || exit 1; BAD=0
for part in "$@"; do
  osascript -e 'quit app "PramDad"' > /dev/null 2>&1; rm -f ~/Documents/bot.log
  MORE="-eps $part"; [ "$part" = keys ] && MORE="-eps 1 -keys"
  open -n "$APP" --args -bot $MORE; i=0; END=$((SECONDS + ${LIMIT:-900}))
  while [ $SECONDS -lt $END ]; do
    sleep 5; i=$((i + 1)); screencapture -x -t jpg shots/$part-$(printf %03d $i).jpg
    L=$(find ~/Documents ~/Library/Containers/com.malexmes.pramdad/Data/Documents -maxdepth 1 -name bot.log 2> /dev/null | head -1); [ -n "$L" ] || continue
    pgrep -x PramDad > /dev/null || { echo "THE APP STOPPED"; touch shots/STOPPED; BAD=1; break; }
    if [ "$part" = keys ] && grep -q "KEYS ready" "$L"; then
      osascript -e 'tell application "PramDad" to activate'; sleep 2
      ./keys 3 126; ./keys 2 126 56; ./keys 1.5 126 123; screencapture -x -t jpg shots/keys-walk.jpg; ./keys 1.5 126 124; ./keys 2 13; ./keys 2 125; sleep 2; ./keys 0.1 53; sleep 6; ./keys 0.1 11; sleep 5
      cp "$L" shots/$part.log; grep "KEYS felt" "$L"
      for w in walk run left right back "let go" baby pause; do grep "KEYS felt" "$L" | grep -q "$w" || { echo "FAILED the keyboard: $w"; BAD=1; }; done; break
    fi
    [ $i = 14 ] && { P=$(pgrep -x PramDad); footprint $P > shots/foot-$part.txt 2>&1; vmmap $P | grep -iE "IOAccelerator" | awk '{print $NF, $0}' | cut -c1-200 > shots/vm-$part.txt 2>&1; heap -s $P 2>/dev/null | head -50 > shots/heap-$part.txt; }
    grep -qE "FINISHED|FAILED" "$L" && break
  done
  cp "$L" shots/$part.log; tail -12 shots/$part.log; [ "$part" = keys ] || grep -q FINISHED shots/$part.log || BAD=1; grep -q FAILED shots/$part.log && BAD=1
done
pkill -x PramDad; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i pram && { cp ~/Library/Logs/DiagnosticReports/*ram* shots/; BAD=1; }
exit $BAD
