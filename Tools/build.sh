#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FACTORY_ROOT="$(cd "$ROOT/../../../.." && pwd)"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
export PATH="$FACTORY_ROOT/scripts/bin:$PATH"
export GF_BUILD_LOCK="$FACTORY_ROOT/.artifacts/locks/build.lock"
cd "$ROOT"
RUN="${1:-03}"
xcodebuild -project SmoothieBook.xcodeproj -scheme SmoothieBook -configuration Debug -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' -derivedDataPath Artifacts/DerivedData -resultBundlePath "QA/Build-$RUN.xcresult" CODE_SIGNING_ALLOWED=NO build > "QA/build-$RUN.log" 2>&1
