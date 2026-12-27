# 🧪 testlauf

> Startet Tests, merkt sich das Ergebnis und sagt Bescheid, wenn sie fertig sind. Gemacht für die Arbeit mit KI-Agenten.

![Status](https://img.shields.io/badge/Status-nutzbar-green)
![Lizenz](https://img.shields.io/badge/Lizenz-MIT-green)

[English below](#-english)

## Wofür

Wenn ein Agent dir sagt „starte mal die Tests“, willst du nicht im Terminal sitzen und warten. `testlauf` stellt sich vor jeden Testbefehl, schreibt mit, wie der Lauf ausgeht, und meldet sich, wenn er fertig ist. Der Agent kann mit `testlauf-wait` selbst auf das Ergebnis warten und es auswerten.

## So funktioniert es

```bash
testlauf flutter test          # oder: testlauf npm test, testlauf swift test, …
testlauf-wait                  # wartet auf den nächsten Lauf in diesem Repo
```

| Befehl | Was er tut |
|---|---|
| `testlauf <Testbefehl>` | Führt den Testbefehl aus. Schreibt Status (*läuft / grün / rot*), Dauer, bestandene und fehlgeschlagene Tests und das volle Log nach `.superpowers/tests/` im Repo. Dauert der Lauf länger als 60 s, kommt am Ende eine Mitteilung |
| `testlauf-wait` | Wartet, bis der nächste Lauf im selben Repo fertig ist, und gibt Status und das Ende des Logs aus. Gedacht für Agenten |

Pro Lauf eine Zeile in `.superpowers/tests/runs.jsonl`:

```json
{"ts":"2026-12-19T08:41:00Z","cmd":"flutter test","status":"gruen","dauer_s":252,"bestanden":48,"fehlgeschlagen":0,"log":"2026-12-19T08-41-00.log"}
```

## Große Suiten: bündeln, betroffene Tests, Wächter

Für Flutter-/Dart-Projekte mit vielen Testdateien. Gemessen in einem Projekt mit 1.315 Testdateien: volle Suite **17:40 → 5:49 min** durch Bündeln; vor dem Merge laufen statt der vollen Suite nur die betroffenen Tests (typisch 1–3 min), die volle Suite übernimmt ein Wächter auf `main`.

| Befehl | Was er tut |
|---|---|
| `testlauf-platz <befehl …>` | Fährt den Befehl erst, wenn auf dem Rechner einer von `TESTLAUF_PLAETZE` (Standard 2) Testplätzen frei ist, rechnerweit über alle Worktrees. `--je-lauf` nennt den Kernanteil je Lauf (für `--concurrency`), `--status` die Halter. `TESTLAUF_VORRANG=1` (der Wächter) nimmt einen eigenen Platz außer der Reihe. Viele Läufe nebeneinander füllen den Speicher; nacheinander sind sie schneller |
| `testlauf-buendel [pfad …]` | Fasst Testdateien je Bereich zu Sammeldateien unter `test/_buendel/` zusammen (`group('<pfad>', main)`) und druckt, was `flutter test` fahren soll. `--aufraeumen` löscht sie wieder. Dateien, die sich im gemeinsamen Prozess stören, stehen in einer Ausnahmeliste und laufen einzeln |
| `testlauf-betroffen` | Liest die Importe und druckt die Testdateien, die die Änderungen gegen `origin/main` bis zu drei Schritte weit treffen. `VOLL <grund>` bei Dateien, die auf jeden Test wirken (pubspec …), `SUITE <name>` für Zusatz-Suiten |
| `testlauf-waechter` | Prüft alle 15 min, ob `main` einen neuen Stand hat, und fährt dann die volle Suite — eine je Rechner, die Rechner verständigen sich über einen Zweig `main-lebenszeichen`. Bei Rot sucht er den Verursacher mit `git bisect` und legt eine Karte an; repariert wird nichts. `--einrichten` plant ihn per launchd ein (macOS) |

Eingestellt wird über `.testlauf.conf` im Projekt (Shell-Schnipsel, `KEY="wert"`); die Umgebung geht vor. Die wichtigsten Schlüssel:

```bash
TESTLAUF_FLUTTER="app"                       # Paket mit test/
TESTLAUF_PAKETE="meine_app=app/lib"          # package:-Namen → Ordner
TESTLAUF_QUELLEN="app/lib app/test"          # wo Importe gelesen werden
TESTLAUF_VOLL_BEI="app/pubspec.yaml app/pubspec.lock"
TESTLAUF_EINZELN_LISTE=".testlauf-einzeln"   # nicht bündeln
TESTLAUF_VOLL="…"      # Befehl der vollen Suite (Wächter)
TESTLAUF_KARTE="…"     # Befehl, der bei Rot eine Karte anlegt (Standard: gh issue create)
```

Alle Schlüssel stehen im Kopf des jeweiligen Skripts. `test/_buendel/` gehört in die `.gitignore` des Projekts.

## Grundsätze

- **Eigenständig:** läuft in jedem Repo mit jedem Testbefehl. Es braucht nur `bash` und `git` (`jq` nur für die optionale Paseo-Anbindung).
- **Zusätze nur, wenn da:** macOS-Mitteilung, Push über [Paseo](https://paseo.sh) und die Anzeige in einem Dashboard greifen nur, wenn das jeweilige Werkzeug vorhanden ist.
- **Keine persönlichen Daten im Code:** Einstellungen kommen aus Umgebungsvariablen (`TESTLAUF_NOTIFY_MIN`, `TESTLAUF_PASEO`) oder `~/.config/testlauf/config`. Zähler werden für flutter, jest/vitest, pytest, dotnet und swift erkannt, sonst `null`.
- **Exit-Code bleibt erhalten:** `testlauf` gibt immer den Exit-Code des Testbefehls zurück, CI und Skripte merken keinen Unterschied.

## Installation

```bash
git clone https://github.com/Burgerlein/testlauf.git
cd testlauf && ./install.sh     # verlinkt testlauf und testlauf-wait nach ~/.local/bin
```

### Als Submodule in einem Projekt

```bash
git submodule add https://github.com/Burgerlein/testlauf.git tools/testlauf
git commit -m "testlauf als Submodule einbinden"

tools/testlauf/bin/testlauf npm test       # direkt nutzen, ohne Installation
tools/testlauf/install.sh                  # oder in den PATH verlinken
```

Wer das Projekt klont: `git clone --recurse-submodules …` (oder nachträglich `git submodule update --init`).
Update auf die neueste Version: `git submodule update --remote tools/testlauf`.

Rauchtest: `test/run.sh`. Später auch als Homebrew-Tap.

## Lizenz

**MIT** – darf jeder frei nutzen, ändern und weitergeben, auch kommerziell. Einzige Bedingung: Der Lizenzhinweis bleibt drin. Siehe [`LICENSE`](LICENSE).

---

## 🇬🇧 English

`testlauf` ("test run") wraps any test command, records how the run went and notifies you when it is done. Built for working with AI coding agents: an agent can call `testlauf-wait` to block until your next run finishes and then read the result.

```bash
testlauf flutter test      # or any other test command
testlauf-wait              # waits for the next run in this repo
```

- Each run appends a line to `.superpowers/tests/runs.jsonl` (status `laeuft` / `gruen` / `rot` = running / green / red, duration, passed/failed counts, log file) and stores the full log next to it.
- Runs longer than 60 s end with a notification. macOS notifications, [Paseo](https://paseo.sh) push and dashboard integration are optional and only used when available.
- The exit code of your test command is passed through unchanged.

**Status:** usable. Install with `./install.sh`, smoke test with `test/run.sh`.

**License:** MIT – free for anyone to use, modify and share, including commercially. See [`LICENSE`](LICENSE).
