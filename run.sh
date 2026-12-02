#!/bin/sh
# Micro Agent Benchmark runner.
#   ./run.sh [-t TASKFILE_OR_DIR] [-n NAME_FILTER] [-v] AGENT_CMD
# AGENT_CMD is an executable that gets the prompt as $1 and prints the final
# answer on stdout. A task passes only if the agent exits 0 and the answer
# matches. Exit status: 0 all passed, 1 some failed.
tasks=tasks; filter=; verbose=0
while getopts t:n:v o; do
  case $o in t) tasks=$OPTARG;; n) filter=$OPTARG;; v) verbose=1;; *) exit 2;; esac
done
shift $((OPTIND-1))
[ $# -ge 1 ] || { echo "usage: $0 [-t tasks] [-n filter] [-v] AGENT_CMD" >&2; exit 2; }
agent=$1
[ -d "$tasks" ] && files=$(ls "$tasks"/*.tsv) || files=$tasks
TAB=$(printf '\t'); pass=0; fail=0; skip=0
for f in $files; do
  while IFS="$TAB" read -r id match expected prompt image; do
    case $id in ''|'#'*) continue;; esac
    [ -z "$filter" ] || case $id in *"$filter"*) ;; *) continue;; esac
    out=$("$agent" "$prompt" ${image:+"$image"} 2>/dev/null); rc=$?
    if [ $rc -eq 77 ]; then skip=$((skip+1)); echo "SKIP $id (no image support)"; continue; fi
    ok=0
    if [ $rc -eq 0 ]; then
      case $match in
        exact) norm=$(printf '%s' "$out" | tr -d '\r' | tr '\n' ' ' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//;s/\.$//')
               [ "$(printf %s "$norm" | tr A-Z a-z)" = "$(printf %s "$expected" | tr A-Z a-z)" ] && ok=1;;
        any)   printf '%s' "$out" | tr A-Z a-z | grep -Eq "(^|[^[:alnum:]])($(printf %s "$expected" | tr A-Z a-z))([^[:alnum:]]|$)" && ok=1;;
        token) printf '%s' "$out" | tr A-Z a-z | grep -Eq "(^|[^[:alnum:].-])$(printf %s "$expected" | tr A-Z a-z)([^[:alnum:]]|\.([^[:alnum:]]|$)|$)" && ok=1;;
      esac
    fi
    if [ $ok -eq 1 ]; then pass=$((pass+1)); echo "PASS $id"
    else fail=$((fail+1)); echo "FAIL $id (exit $rc)"
      [ $verbose -eq 1 ] && { echo "     expected($match): $expected"; echo "     got: $out" | head -5; }
    fi
  done < "$f"
done
echo "---"; echo "$pass passed, $fail failed, $skip skipped"
[ $fail -eq 0 ]
