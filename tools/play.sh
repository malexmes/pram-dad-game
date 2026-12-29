#!/bin/bash
# Installs the app in an iPhone simulator, lets the test player loose and keeps pictures, a film and the memory log.
set -u; mkdir -p shots; EPS=${1:-1}
ID=$(xcrun simctl list devices available -j | python3 -c "import json,sys; d=json.load(sys.stdin)['devices']; l=[x for k in sorted(d) if 'iOS' in k for x in d[k]]; print((([x for x in l if x['name']=='iPhone 16'] or [x for x in l if x['name'].startswith('iPhone')])[-1])['udid'])")
xcrun simctl boot $ID; xcrun simctl bootstatus $ID -b > /dev/null; xcrun simctl install $ID out/Release-iphonesimulator/PramDad.app
xcrun simctl launch $ID com.malexmes.pramdad -bot -eps $EPS
xcrun simctl io $ID recordVideo --codec h264 --force shots/play.mov & REC=$!
DATA=$(xcrun simctl get_app_container $ID com.malexmes.pramdad data)
N=$((300 + 110 * $(echo $EPS | tr ',' '\n' | wc -l)))
for i in $(seq 1 $N); do sleep 1.6; xcrun simctl io $ID screenshot --type jpeg shots/$(printf %03d $i).jpg > /dev/null 2>&1; grep -q FINISHED "$DATA/Documents/bot.log" && break; pgrep -f "PramDad.app/PramDad" > /dev/null || { echo "THE APP STOPPED"; touch shots/STOPPED; break; }; done
kill -INT $REC; wait $REC; cp "$DATA/Documents/bot.log" shots/; cat shots/bot.log | tail -70; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i pram && cp ~/Library/Logs/DiagnosticReports/*ram* shots/
[ ! -e shots/STOPPED ] && grep -q FINISHED shots/bot.log   # the run only passes if the day was finished
