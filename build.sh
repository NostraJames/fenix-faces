#!/bin/bash
# Build for the watch (or `./build.sh sim` to run in the simulator). Needs the Connect IQ SDK and a developer key.
set -e
cd "$(dirname "$0")"
SDK=$(ls -d ~/.Garmin/ConnectIQ/Sdks/*/ | sort | tail -1)
KEY=${CIQ_KEY:-$HOME/.Garmin/developer_key.der}
DEV=fenix8solar51mm
mkdir -p bin
"$SDK/bin/monkeyc" -d $DEV -f monkey.jungle -o bin/nostromo.prg -y "$KEY" -w
if [ "$1" = sim ]; then "$SDK/bin/connectiq" & sleep 3; "$SDK/bin/monkeydo" bin/nostromo.prg $DEV; fi
echo "Built bin/nostromo.prg. To install: plug the watch in and copy it to GARMIN/APPS/"
