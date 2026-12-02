#!/bin/sh
# Adapter for the CX micro agents (femtoclaw, mimiclaw, zclaw) from
# skycoin/skycoin-cx-playground-android. See docs/setup.md.
#   AGENT=femtoclaw|mimiclaw|zclaw  CX=/path/to/cx  A=/path/to/android-repo
#   BACKEND=http://localhost:18080  (default)
: "${AGENT:?set AGENT=femtoclaw|mimiclaw|zclaw}" "${CX:?set CX}" "${A:?set A}"
BS=${BS:-$A/build/microagents/backendstore}
work=$(mktemp -d); mkdir -p "$work/spiffs"; cd "$work" || exit 1
"$CX" --enable=file,net,osproc "$A/$AGENT-cx" ++p="$1" \
  ++backend="${BACKEND:-http://localhost:18080}" ++client="$BS" 2>/dev/null
rc=$?; rm -rf "$work"; exit $rc
