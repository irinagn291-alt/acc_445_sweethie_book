#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
cd "$ROOT"
mkdir -p Artifacts/LogicChecks.app/Contents/MacOS Artifacts/LogicChecks.app/Contents/Resources Artifacts/HostModuleCache
cp Resources/Pantry.json Resources/Drinks.json Artifacts/LogicChecks.app/Contents/Resources/
python3 - <<'PY'
import plistlib
from pathlib import Path
p=Path('Artifacts/LogicChecks.app/Contents/Info.plist')
p.write_bytes(plistlib.dumps({'CFBundleIdentifier':'com.smoothiebook.app.logic','CFBundleExecutable':'LogicChecks','CFBundlePackageType':'APPL'}))
PY
xcrun swiftc -I "$DEVELOPER_DIR/Platforms/MacOSX.platform/Developer/usr/lib" -L "$DEVELOPER_DIR/Platforms/MacOSX.platform/Developer/usr/lib" -lXCTestSwiftSupport -Xlinker -rpath -Xlinker "$DEVELOPER_DIR/Platforms/MacOSX.platform/Developer/usr/lib" -swift-version 5 -D PURE_ORCHARD -parse-as-library -module-cache-path Artifacts/HostModuleCache -F "$DEVELOPER_DIR/Platforms/MacOSX.platform/Developer/Library/Frameworks" -Xlinker -rpath -Xlinker "$DEVELOPER_DIR/Platforms/MacOSX.platform/Developer/Library/Frameworks" Sources/Koru.swift QA/Checks.swift -o Artifacts/LogicChecks.app/Contents/MacOS/LogicChecks
Artifacts/LogicChecks.app/Contents/MacOS/LogicChecks > QA/host-logic-tests.log 2>&1
