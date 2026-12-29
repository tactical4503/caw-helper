#!/usr/bin/env bash
# Every automatic check, in one command (about 10 seconds).
# Needs rojo, stylua, selene, lune and node: see docs/SETUP.md.
set -uo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
[ -d tools/node_modules ] || (cd tools && npm install --silent --no-package-lock)
rojo build -o build/WARGROUNDS.rbxl > build/build.log 2>&1 || { cat build/build.log; exit 1; }
echo "ok    build"

names=(); pids=()
start() { local name=$1; shift; "$@" > "build/$name.log" 2>&1 & names+=("$name"); pids+=($!); }
start format stylua --check src tests
start lint selene src
start types node tools/typecheck.mjs
for suite in hotel sim multiplayer; do start "$suite" lune run tests/run.luau build/WARGROUNDS.rbxl "$suite"; done

fail=0
for i in "${!names[@]}"; do
  if wait "${pids[$i]}"; then echo "ok    ${names[$i]}  $(tail -1 "build/${names[$i]}.log")"
  else echo "FAIL  ${names[$i]}"; cat "build/${names[$i]}.log"; fail=1; fi
done
exit $fail
