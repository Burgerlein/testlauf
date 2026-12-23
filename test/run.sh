#!/usr/bin/env bash
# Rauchtest: legt ein Wegwerf-Repo an und prüft Exit-Code, Status, Zähler und testlauf-wait.
set -uo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cd "$tmp" && git init -q . && export PATH="$here/bin:$PATH" TESTLAUF_PASEO=0
fail=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: erwartet '$3', war '$2'"; fail=1; fi; }
last() { tail -n1 .superpowers/tests/runs.jsonl; }

testlauf true >/dev/null; check "Exit 0 durchgereicht" "$?" 0
check "Status grün" "$(last | sed -nE 's/.*"status":"([^"]*)".*/\1/p')" gruen
testlauf sh -c 'exit 3' >/dev/null; check "Exit 3 durchgereicht" "$?" 3
check "Status rot" "$(last | sed -nE 's/.*"status":"([^"]*)".*/\1/p')" rot
testlauf echo "Tests:       1 failed, 4 passed, 5 total" >/dev/null
check "jest-Zähler" "$(last | sed -nE 's/.*"bestanden":([^,]*),"fehlgeschlagen":([^,]*),.*/\1\/\2/p')" "4/1"
testlauf echo "00:05 +48 -2: Some tests failed." >/dev/null
check "flutter-Zähler" "$(last | sed -nE 's/.*"bestanden":([^,]*),"fehlgeschlagen":([^,]*),.*/\1\/\2/p')" "48/2"
check "4 Zeilen in runs.jsonl" "$(wc -l < .superpowers/tests/runs.jsonl | tr -d ' ')" 4
check "nicht im git status" "$(git status --porcelain)" ""

( sleep 1; testlauf sh -c 'sleep 1; echo fertig' >/dev/null ) &
out=$(testlauf-wait 1)
check "wait meldet grün" "$(printf '%s' "$out" | head -1 | cut -c1-11)" "Tests gruen"
wait
exit $fail
