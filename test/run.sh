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

# --- testlauf-buendel und testlauf-betroffen an einem Wegwerf-Paket --------
proj=$(mktemp -d); trap 'rm -rf "$tmp" "$proj"' EXIT
cd "$proj" && git init -q . && git commit -q --allow-empty -m start
mkdir -p lib test/a test/b
printf "import 'package:p/basis.dart';\n" > lib/mitte.dart
printf "// basis\n" > lib/basis.dart
printf "import 'package:p/mitte.dart';\nvoid main() {}\n" > test/a/eins_test.dart
printf "void main() {}\n" > test/a/zwei_test.dart
printf "Future<void> main() async {}\n" > test/b/async_test.dart
printf "TESTLAUF_PAKETE=\"p=lib\"\n" > .testlauf.conf
liste=$(testlauf-buendel)
check "zwei Dateien gebündelt, async einzeln" "$(printf '%s\n' "$liste" | grep -c _buendel)/$(printf '%s\n' "$liste" | grep -c async_test)" "2/1"
check "group mit Pfad" "$(cat test/_buendel/*.dart | grep -c "group('test/a/")" 2
testlauf-buendel --aufraeumen
check "aufgeräumt" "$(ls test/_buendel 2>/dev/null | wc -l | tr -d ' ')" 0
check "betroffen über zwei Schritte" "$(testlauf-betroffen --dateien lib/basis.dart)" "test/a/eins_test.dart"
check "Tiefe 1 reicht nicht" "$(testlauf-betroffen --dateien lib/basis.dart --tiefe 1)" ""
check "Doku trifft nichts" "$(testlauf-betroffen --dateien README.md)" ""
check "pubspec löst VOLL aus" "$(testlauf-betroffen --dateien pubspec.yaml)" "VOLL pubspec.yaml geändert"
# --- testlauf-platz ---------------------------------------------------------
export TESTLAUF_PLAETZE=1 TESTLAUF_PLATZ_ORT="$tmp/plaetze"
check "je Lauf alle Kerne bei einem Platz" "$(testlauf-platz --je-lauf)" "$(sysctl -n hw.ncpu 2>/dev/null || nproc)"
testlauf-platz sh -c 'exit 3' 2>/dev/null; check "Exit-Code kommt durch" "$?" 3
start=$(date +%s)
testlauf-platz sleep 2 & p1=$!
sleep 0.5
testlauf-platz true 2>/dev/null
check "zweiter Lauf wartet auf den Platz" "$(( $(date +%s) - start >= 2 ))" 1
wait $p1
testlauf-platz sleep 2 & p1=$!
sleep 0.5
start=$(date +%s)
TESTLAUF_VORRANG=1 testlauf-platz true
check "Vorrang wartet nicht" "$(( $(date +%s) - start < 2 ))" 1
wait $p1
check "Plätze wieder frei" "$(testlauf-platz --status)" ""

# --- Zeitlimit (#1738) ------------------------------------------------------
out=$(TESTLAUF_HOECHSTENS=2 testlauf-platz sh -c 'sleep 47 & sleep 47' 2>&1); rc=$?
check "Hänger endet mit 124" "$rc" 124
check "Hänger empfiehlt Neustart" "$(printf '%s' "$out" | grep -c 'neu starten')" 1
sleep 1
check "Prozessbaum beendet" "$(pgrep -f 'sleep 47' | wc -l | tr -d ' ')" 0
check "Platz nach Abbruch frei" "$(testlauf-platz --status)" ""
TESTLAUF_HOECHSTENS=5 testlauf-platz sh -c 'exit 5'
check "Exit unter dem Limit durchgereicht" "$?" 5
TESTLAUF_OHNE_PLATZ=1 TESTLAUF_HOECHSTENS=1 testlauf-platz sleep 47 2>/dev/null
check "Limit auch ohne Platz" "$?" 124
unset TESTLAUF_PLAETZE TESTLAUF_PLATZ_ORT
exit $fail
