# 🧪 testlauf

> Startet Tests, merkt sich das Ergebnis und sagt Bescheid, wenn sie fertig sind. Gemacht für die Arbeit mit KI-Agenten.

![Status](https://img.shields.io/badge/Status-Planung-orange)
![Lizenz](https://img.shields.io/badge/Lizenz-MIT-green)

[English below](#-english)

## Wofür

Wenn ein Agent dir sagt „starte mal die Tests“, willst du nicht im Terminal sitzen und warten. `testlauf` stellt sich vor jeden Testbefehl, schreibt mit, wie der Lauf ausgeht, und meldet sich, wenn er fertig ist. Der Agent kann mit `testlauf-wait` selbst auf das Ergebnis warten und es auswerten.

## So soll es funktionieren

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

## Grundsätze

- **Eigenständig:** läuft in jedem Repo mit jedem Testbefehl. Es braucht nur eine Shell und `git`.
- **Zusätze nur, wenn da:** macOS-Mitteilung, Push über [Paseo](https://paseo.sh) und die Anzeige in einem Dashboard greifen nur, wenn das jeweilige Werkzeug vorhanden ist.
- **Keine persönlichen Daten im Code:** Einstellungen kommen aus Umgebungsvariablen oder `~/.config/testlauf/config`.
- **Exit-Code bleibt erhalten:** `testlauf` gibt immer den Exit-Code des Testbefehls zurück, CI und Skripte merken keinen Unterschied.

## Installation (geplant)

```bash
git clone https://github.com/Burgerlein/testlauf.git
cd testlauf && ./install.sh     # legt testlauf und testlauf-wait in den PATH
```

Später auch als Homebrew-Tap.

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

**Status:** planning, not usable yet.

**License:** MIT – free for anyone to use, modify and share, including commercially. See [`LICENSE`](LICENSE).
