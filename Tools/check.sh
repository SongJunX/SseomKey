#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p .work
swiftc -parse-as-library Shared/{Hangul,Reply}.swift Tests/EngineChecks.swift -o .work/check
.work/check
