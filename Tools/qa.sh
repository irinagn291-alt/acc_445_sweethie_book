#!/bin/bash
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FACTORY_ROOT="$(cd "$ROOT/../../../.." && pwd)"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
export PATH="$FACTORY_ROOT/scripts/bin:$PATH"
export GF_BUILD_LOCK="$FACTORY_ROOT/.artifacts/locks/build.lock"
: "${GF_SIMULATOR_UDID:?Run this entire script via simulator_pool.py}"
cd "$ROOT"
BASE="${1:-iPhone-01}"
FILTER=()
SELECTED="${2:-}"
if [ -n "$SELECTED" ]; then
 IFS=, read -r -a TESTS <<< "$SELECTED"
 for TEST in "${TESTS[@]}"; do FILTER+=("-only-testing:$TEST"); done
fi
if [[ "$BASE" == iPad-* && -f "QA/$BASE-exit-code.txt" ]] && [ "$(cat "QA/$BASE-exit-code.txt")" -eq 0 ]; then
 exit 0
fi
status() {
 python3 - "$1" "$2" "$3" <<'PY_STATUS'
import json,sys,datetime
from pathlib import Path
p=Path('QA/qa-status.json');d=json.loads(p.read_text()) if p.exists() else {}
d.update(phase=sys.argv[1],updatedAt=datetime.datetime.now(datetime.timezone.utc).isoformat())
if sys.argv[2]:d[sys.argv[2]]={'testExitCode':int(sys.argv[3])}
p.write_text(json.dumps(d,indent=2)+'\n')
PY_STATUS
}
status "booting_$BASE" '' 0
xcrun simctl boot "$GF_SIMULATOR_UDID" > "QA/$BASE-device.log" 2>&1 || true
xcrun simctl bootstatus "$GF_SIMULATOR_UDID" -b >> "QA/$BASE-device.log" 2>&1
xcrun simctl status_bar "$GF_SIMULATOR_UDID" override --time '9:41' --dataNetwork wifi --wifiMode active --wifiBars 3 --batteryState charged --batteryLevel 100 >> "QA/$BASE-device.log" 2>&1
if [[ "$BASE" == iPad-* ]]; then xcrun simctl ui "$GF_SIMULATOR_UDID" appearance dark >> "QA/$BASE-device.log" 2>&1; else xcrun simctl ui "$GF_SIMULATOR_UDID" appearance light >> "QA/$BASE-device.log" 2>&1; fi
STATUS=1
for ATTEMPT in 1 2 3 4; do
 RUN="$BASE"
 if [ "$ATTEMPT" -gt 1 ]; then RUN="$BASE-retry$ATTEMPT"; fi
 status "testing_$RUN" '' 0
 run_test() {
  xcodebuild -project SmoothieBook.xcodeproj -scheme SmoothieBook -configuration Debug -derivedDataPath Artifacts/QADerivedData -resultBundlePath "QA/$RUN.xcresult" -destination "id=$GF_SIMULATOR_UDID" -jobs 2 -parallel-testing-enabled NO -test-timeouts-enabled YES -default-test-execution-time-allowance 180 -maximum-test-execution-time-allowance 240 ${FILTER[@]+"${FILTER[@]}"} CODE_SIGN_IDENTITY=- CODE_SIGNING_ALLOWED=YES test
 }
 if [ "${GF_RECORD_INTRO:-0}" = 1 ]; then
  python3 -c 'import time; print(time.time())' > "QA/$RUN-record-start.txt"
  xcrun simctl io "$GF_SIMULATOR_UDID" recordVideo --codec=h264 --force "QA/$RUN-intro-raw.mp4" > "QA/$RUN-record.log" 2>&1 &
  RECORD_PID=$!
  : > "QA/$RUN-test.log"
  run_test > "QA/$RUN-test.log" 2>&1 &
  TEST_PID=$!
  while kill -0 "$TEST_PID" 2>/dev/null; do
   if rg -q "testIntroCarouselAndSkip.* (passed|failed)" "QA/$RUN-test.log"; then break; fi
   sleep 1
  done
  kill -INT "$RECORD_PID" 2>/dev/null || true
  wait "$RECORD_PID" 2>/dev/null || true
  wait "$TEST_PID"
  STATUS=$?
 else
  run_test > "QA/$RUN-test.log" 2>&1
  STATUS=$?
 fi
 mkdir -p "QA/$RUN-attachments"
 xcrun xcresulttool export attachments --path "QA/$RUN.xcresult" --output-path "QA/$RUN-attachments" > "QA/$RUN-export.log" 2>&1
 xcrun simctl io "$GF_SIMULATOR_UDID" screenshot "QA/$RUN-final.png" >> "QA/$BASE-device.log" 2>&1
 CONTAINER="$(xcrun simctl get_app_container "$GF_SIMULATOR_UDID" com.smoothiebook.app data 2>/dev/null)"
 if [ -n "$CONTAINER" ] && [ -f "$CONTAINER/Library/Application Support/orchard-state-v1.json" ]; then
  cp "$CONTAINER/Library/Application Support/orchard-state-v1.json" "QA/$RUN-local-state.json"
 fi
 GROUP_CONTAINER="$(xcrun simctl get_app_container "$GF_SIMULATOR_UDID" com.smoothiebook.app group.com.smoothiebook.app 2>/dev/null)"
 if [ -n "$GROUP_CONTAINER" ] && [ -f "$GROUP_CONTAINER/orchard-state-v1.json" ]; then
  cp "$GROUP_CONTAINER/orchard-state-v1.json" "QA/$RUN-local-state.json"
 fi
 printf '%s\n' "$STATUS" > "QA/$RUN-exit-code.txt"
 status "finished_$RUN" "$RUN" "$STATUS"
 if [ "$STATUS" -eq 0 ]; then break; fi
 if [ "$ATTEMPT" -eq 4 ]; then break; fi
 status "awaiting_repair_$RUN" "$RUN" "$STATUS"
 REPAIR_WINDOW=600
 if [ -n "$SELECTED" ]; then REPAIR_WINDOW=180; fi
 DEADLINE=$((SECONDS+REPAIR_WINDOW))
 while [ ! -f "QA/$BASE-retry-request" ] && [ "$SECONDS" -lt "$DEADLINE" ]; do sleep 2; done
 if [ ! -f "QA/$BASE-retry-request" ]; then break; fi
 rm "QA/$BASE-retry-request"
done
if [ "$STATUS" -eq 0 ] && [[ "$BASE" == iPhone-* ]]; then
 NEXT="${BASE/iPhone/iPad}"
 if [ -f "QA/$NEXT-exit-code.txt" ] && [ "$(cat "QA/$NEXT-exit-code.txt")" -eq 0 ]; then
  exit 0
 fi
 if [ -e "QA/$NEXT.xcresult" ]; then NEXT="$NEXT-paired"; fi
 xcrun simctl shutdown "$GF_SIMULATOR_UDID" >> "QA/$BASE-device.log" 2>&1 || true
 python3 "$FACTORY_ROOT/gf/genesis/simulator_pool.py" 4671120C-F54F-4008-A170-413F94D007D6 bash "$ROOT/Tools/qa.sh" "$NEXT" "$SELECTED" > "QA/$NEXT-pool.log" 2>&1
 exit "$?"
fi
exit "$STATUS"
