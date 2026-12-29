#!/bin/bash
# Installs the app in an iPhone simulator, lets the test player loose and keeps pictures, a film and the memory log.
set -u; mkdir -p shots; EPS=${1:-1}
ID=$(xcrun simctl list devices available -j | python3 -c "import json,sys; d=json.load(sys.stdin)['devices']; l=[x for k in sorted(d) if 'iOS' in k for x in d[k]]; print((([x for x in l if x['name']=='iPhone 16'] or [x for x in l if x['name'].startswith('iPhone')])[-1])['udid'])")
# each day on a different size of phone, when this Mac has one
want() { xcrun simctl list devices available | grep -E "^ +$1 \(" | tail -1 | grep -oE "[0-9A-F-]{36}"; }
case $EPS in 2) N=$(want "iPhone 1[67] Pro Max");; 3) N=$(want "iPhone 1[67]e");; 4) N=$(want "iPhone 1[67] Pro");; 5) N=$(want "iPhone 16 Plus|iPhone Air");; *) N=;; esac; ID=${N:-$ID}
if [ "$EPS" = 7 ]; then S=$(xcrun simctl create Small com.apple.CoreSimulator.SimDeviceType.iPhone-SE-3rd-generation) && ID=$S; fi   # the smallest screen we support
if [ "$EPS" = 8 ]; then ID=$(xcrun simctl list devices available | grep -m1 "iPad" | grep -oE "[0-9A-F-]{36}"); EPS=7; fi   # an iPhone app must also open on an iPad
xcrun simctl list devices | grep $ID; xcrun simctl boot $ID; xcrun simctl bootstatus $ID -b > /dev/null; sleep 40
# a simulator that has just started keeps the Mac busy for minutes. Wait until it is calm, or a pause says nothing about the game
W=$SECONDS; while [ $((SECONDS - W)) -lt 420 ] && [ "$(sysctl -n vm.loadavg | awk '{print ($2 > 12)}')" = 1 ]; do sleep 10; done; echo "waited $((SECONDS - W)) s for a calm Mac, load $(sysctl -n vm.loadavg)"
xcrun simctl uninstall $ID com.malexmes.pramdad 2> /dev/null; xcrun simctl install $ID out/Release-iphonesimulator/PramDad.app
DATA=$(xcrun simctl get_app_container $ID com.malexmes.pramdad data)
xcrun simctl io $ID recordVideo --codec hevc --force full.mov & REC=$!
# when the game stands still, look at what it is doing at that very moment, from before it opens
( n=0; while sleep 0.5; do [ -e "$DATA/tmp/HANG" ] && [ $n -lt 12 ] && { n=$((n + 1)); P=$(pgrep -f "PramDad.app/PramDad" | head -1); sample $P 1 -mayDie -file shots/hang-$n.sample > /dev/null 2>&1; uptime > shots/hang-$n.txt; ps -Aro %cpu,comm | head -8 >> shots/hang-$n.txt; while [ -e "$DATA/tmp/HANG" ]; do sleep 0.3; done; }; done ) & SPY=$!
xcrun simctl launch $ID com.malexmes.pramdad -bot -eps $EPS $([ $EPS = 7 ] && echo -account)
DATA=$(xcrun simctl get_app_container $ID com.malexmes.pramdad data)
END=$((SECONDS + ${LIMIT:-1080})); i=0   # a day that takes longer than this has gone wrong
while [ $SECONDS -lt $END ]; do sleep 6; i=$((i + 1)); xcrun simctl io $ID screenshot --type jpeg shots/$(printf %03d $i).jpg > /dev/null 2>&1; grep -qE "FINISHED|FAILED" "$DATA/Documents/bot.log" && break; { [ $i = 14 ] || [ $i = 45 ]; } && { xcrun simctl launch $ID com.apple.Preferences > /dev/null; sleep 4; xcrun simctl launch $ID com.malexmes.pramdad > /dev/null; echo "went to another app and came back"; }; pgrep -f "PramDad.app/PramDad" > /dev/null || { echo "THE APP STOPPED"; touch shots/STOPPED; sleep 12; xcrun simctl spawn $ID log show --last 4m --style compact --predicate 'eventMessage CONTAINS[c] "pramdad" OR process == "PramDad"' > shots/why.log 2>&1; grep -iE "terminat|watchdog|8badf00d|exit|crash|fatal|jetsam" shots/why.log | tail -25 | cut -c1-400; break; }; done
kill $SPY; kill -INT $REC; wait $REC; avconvert --source full.mov --output shots/play.m4v --preset PresetAppleM4V720pHD --replace > /dev/null 2>&1 || cp full.mov shots/play.mov; ls -la shots | tail -3; cp "$DATA/Documents/bot.log" shots/; cat shots/bot.log | tail -70; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i pram && cp ~/Library/Logs/DiagnosticReports/*ram* shots/
[ ! -e shots/STOPPED ] && ! grep -q FAILED shots/bot.log && grep -q FINISHED shots/bot.log   # the run only passes if the day was finished
