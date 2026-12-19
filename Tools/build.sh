#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .work
if [[ -x .work/xcodegen/bin/xcodegen ]]; then
  .work/xcodegen/bin/xcodegen generate
elif command -v xcodegen >/dev/null; then
  xcodegen generate
elif [[ ! -d SseomKey.xcodeproj ]]; then
  echo "XcodeGen 2.49.1 is required for initial project generation" >&2
  exit 1
fi
args=(-project SseomKey.xcodeproj -scheme SseomKey -derivedDataPath .work/DerivedData)
case ${1:-sim} in
 sim) xcodebuild "${args[@]}" -destination 'generic/platform=iOS Simulator' build ;;
 test) xcodebuild "${args[@]}" -destination "platform=iOS Simulator,name=${DEVICE:-iPhone 18 Pro Max}" -parallel-testing-enabled NO test ;;
 *) exit 2 ;;
esac
