#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p .work
swiftc -parse-as-library Shared/{Hangul,Reply,OnDevice,Suggestions}.swift Tests/EngineChecks.swift -o .work/check
.work/check
if [[ ${1:-} = --ocr ]]; then
    swiftc -parse-as-library Shared/Reply.swift App/ChatReader.swift Tests/ReaderChecks.swift -o .work/reader-checks
    .work/reader-checks
fi
if [[ ${1:-} = --live ]]; then
    swiftc -parse-as-library Shared/{Reply,OnDevice}.swift Tests/LiveModel.swift -o .work/live-model
    .work/live-model
fi
