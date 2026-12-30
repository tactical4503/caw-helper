#!/bin/bash
# tools/build_windows.sh   exports the Windows build, adds the launcher and controls sheet, zips it into build/
set -e; cd "$(dirname "$0")/.."; rm -rf build/windows; mkdir -p build/windows
timeout 100 godot --headless --path . --export-release Windows "build/windows/STILL PEOPLE.exe" > build/export.log 2>&1 || true
grep -iE "^(SCRIPT )?ERROR" build/export.log | head; [ -f "build/windows/STILL PEOPLE.exe" ] && [ -f "build/windows/STILL PEOPLE.pck" ]
sed 's/$/\r/' tools/launcher.bat > "build/windows/Play STILL PEOPLE.bat"; sed 's/$/\r/' docs/CONTROLS.md > build/windows/Controls.txt; mkdir -p build/windows/licences; cp assets/fonts/LICENSE-* build/windows/licences/; cp docs/LICENCES.md build/windows/licences/
V=$(grep config/version project.godot | cut -d'"' -f2); (cd build && rm -f STILL-PEOPLE-*.zip && python3 -c "import shutil,sys; shutil.make_archive('STILL-PEOPLE-$V-windows','zip','windows')"); ls -la build/*.zip build/windows
