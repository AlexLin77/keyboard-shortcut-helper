#!/bin/bash
# Runs `swift test`, passing along any arguments, e.g. scripts/test.sh --filter TryItTests
#
# With only the Command Line Tools, `swift test` may not find Swift Testing or its macros, so this
# adds their locations. They must be given here: settings in Package.swift don't reach the test
# launcher that SwiftPM generates, which then reports success without running anything.
set -euo pipefail
cd "$(dirname "$0")/.."

tools="$(xcode-select -p)"
flags=()
if [[ "$tools" == */CommandLineTools ]]; then
    frameworks="$tools/Library/Developer/Frameworks"
    macros="$tools/usr/lib/swift/host/plugins/testing#$tools/usr/bin/swift-plugin-server"
    flags=(
        -Xswiftc -F -Xswiftc "$frameworks"
        # -Xfrontend because the Swift driver can drop plugin options.
        -Xswiftc -Xfrontend -Xswiftc -external-plugin-path -Xswiftc -Xfrontend -Xswiftc "$macros"
        -Xlinker -rpath -Xlinker "$frameworks"
        -Xlinker -rpath -Xlinker "$tools/Library/Developer/usr/lib"
    )
fi

log="$(mktemp)"
trap 'rm -f "$log"' EXIT
# The ${...+} form keeps macOS's old bash from failing on an empty list.
swift test ${flags[@]+"${flags[@]}"} "$@" 2>&1 | tee "$log"
if ! grep -qE 'Test run with [1-9][0-9]* tests?' "$log"; then
    echo "No tests ran." >&2
    exit 1
fi
