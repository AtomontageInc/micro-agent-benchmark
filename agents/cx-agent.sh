#!/bin/sh
# Adapter for the CX micro agents (femtoclaw, mimiclaw, zclaw).
#   AGENT=femtoclaw|mimiclaw|zclaw  CX=/path/to/cx  A=/path/to/android-repo
#   BACKEND=http://localhost:18080 (default; keep identical for record/replay)
#   MODE=live|record|replay  TAPEDIR=dir for tapes (record/replay)
#   WASM=1 runs under node via cx-wasm.sh (needs CX_WASM; replay only)
[ -n "$2" ] && { echo "image input not supported by CX agents" >&2; exit 77; }
: "${AGENT:?set AGENT}" "${CX:?set CX}" "${A:?set A}"
BS=${BS:-$A/build/microagents/backendstore}
BACKEND=${BACKEND:-http://localhost:18080}; MODE=${MODE:-live}
tape=; if [ "$MODE" != live ]; then
  : "${TAPEDIR:?set TAPEDIR}"; mkdir -p "$TAPEDIR"
  tape=$(cd "$TAPEDIR" && pwd)/$AGENT.$(printf %s "$1" | cksum | cut -d' ' -f1).tape
fi
work=$(mktemp -d); mkdir -p "$work/spiffs"; cd "$work" || exit 1
[ "$MODE" = replay ] && cp "$tape" run.tape  # cx only reads/writes tapes in the run folder
run=$CX; [ "${WASM:-0}" = 1 ] && run="sh $A/microagents-cx.tools/cx-wasm.sh"
export CX_WASM
if [ "$MODE" = live ]; then
  $run --enable=file,net,osproc "$A/$AGENT-cx" ++p="$1" ++backend="$BACKEND" ++client="$BS" 2>/dev/null
else
  $run --enable=file,net,osproc "$A/$AGENT-cx" ++p="$1" ++backend="$BACKEND" ++client="$BS" ++mode="$MODE" ++tape=run.tape 2>/dev/null
fi
rc=$?; [ "$MODE" = record ] && [ -f run.tape ] && cp run.tape "$tape"
rm -rf "$work"; exit $rc
