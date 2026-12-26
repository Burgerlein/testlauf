# lib/conf.sh — liest die Projekteinstellungen für testlauf-buendel,
# testlauf-betroffen und testlauf-waechter.
#
# Gesucht wird `.testlauf.conf` im Wurzelverzeichnis des Repos, in dem der
# Befehl aufgerufen wird (nicht in tools/testlauf). Die Datei ist ein
# Shell-Schnipsel mit KEY="wert"-Zeilen; fehlt sie, gelten die Standardwerte
# unten. Umgebungsvariablen gehen der Datei vor.

PROJEKT="$(git rev-parse --show-toplevel 2>/dev/null)" || {
  echo "testlauf: kein Git-Repo" >&2; exit 2; }

_vorher="$(env | grep '^TESTLAUF_' || true)"
# shellcheck disable=SC1091
[ -f "$PROJEKT/.testlauf.conf" ] && . "$PROJEKT/.testlauf.conf"
# Was in der Umgebung stand, gewinnt gegen die Datei.
while IFS='=' read -r _k _v; do [ -n "$_k" ] && export "$_k=$_v"; done <<< "$_vorher"
unset _vorher _k _v

: "${TESTLAUF_FLUTTER:=.}"                     # Flutter-/Dart-Paket mit test/
: "${TESTLAUF_EINZELN_LISTE:=.testlauf-einzeln}" # Testdateien, die nicht gebündelt laufen
: "${TESTLAUF_BUENDEL_GROESSE:=40}"
: "${TESTLAUF_BASIS:=origin/main}"
: "${TESTLAUF_TIEFE:=3}"
: "${TESTLAUF_HAUPTZWEIG:=main}"
: "${TESTLAUF_LZ_ZWEIG:=main-lebenszeichen}"
: "${TESTLAUF_INTERVALL:=900}"
: "${TESTLAUF_SUCHE_ZURUECK:=48 hours ago}"
export TESTLAUF_FLUTTER TESTLAUF_EINZELN_LISTE TESTLAUF_BUENDEL_GROESSE TESTLAUF_BASIS \
  TESTLAUF_TIEFE TESTLAUF_HAUPTZWEIG TESTLAUF_LZ_ZWEIG TESTLAUF_INTERVALL TESTLAUF_SUCHE_ZURUECK
