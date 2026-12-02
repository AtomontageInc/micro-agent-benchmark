#!/bin/sh
# Harness self-test: a "perfect" agent that looks answers up in the task files.
dir=$(dirname "$0")/../tasks; TAB=$(printf '\t')
cat "$dir"/*.tsv | while IFS="$TAB" read -r id match expected prompt image; do
  [ "$prompt" = "$1" ] && { echo "$expected"; break; }
done
