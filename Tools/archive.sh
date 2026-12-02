#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FACTORY_ROOT="$(cd "$ROOT/../../../.." && pwd)"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
export PATH="$FACTORY_ROOT/scripts/bin:$PATH"
export GF_BUILD_LOCK="$FACTORY_ROOT/.artifacts/locks/build.lock"
cd "$ROOT"
RUN="${1:-final}"
xcodebuild -project SmoothieBook.xcodeproj -scheme SmoothieBook -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath Artifacts/DeviceDerivedData -archivePath "Artifacts/SmoothieBook-unsigned-$RUN.xcarchive" -resultBundlePath "QA/DeviceArchive-$RUN.xcresult" CODE_SIGNING_ALLOWED=NO DEBUG_INFORMATION_FORMAT=dwarf GCC_GENERATE_DEBUGGING_SYMBOLS=NO SWIFT_SERIALIZE_DEBUGGING_OPTIONS=NO archive > "QA/device-archive-$RUN.log" 2>&1
