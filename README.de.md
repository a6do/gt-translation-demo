# Gas Town Translation Demo

Eine Live-Demonstration von [Gas Town](https://github.com/gastownhall/gastown), einem
Multi-Agent-Orchestrierungssystem, das als Übersetzungsarbeitsbelastung ausgeführt wird.

Diese README ist Gegenstand der Demo. Zehn Agenten übersetzen sie gleichzeitig in zehn
Sprachen, und ein elfter Agent überprüft eine dieser Übersetzungen nach Abschluss. Wenn Sie eine übersetzte Kopie dieser
Datei lesen, hat ein Agent, der nach einem berühmten Schauspieler benannt ist, sie geschrieben.

## Was die Demo beweist

Zwei Dinge, in einem einzigen Durchlauf.

**Parallel fan-out.** Zehn Worker werden gleichzeitig entsandt, jeder mit seinem eigenen Git-
Worktree, seinem eigenen Branch und seiner eigenen isolierten Session. Sie koordinieren nicht
miteinander. Ihre Ergebnisse werden über eine Merge-Queue erfasst, die die Pushes
ohne Serialisierung der Arbeit serialisiert.

**Dependent tasks.** Die elfte Aufgabe kann nicht beginnen, bis eine bestimmte frühere
Aufgabe abgeschlossen ist. Sie wird nicht durch einen Timer oder durch einen Menschen geplant, der
den richtigen Moment abwartet. Die Abhängigkeit wird im Voraus deklariert, und der Scheduler
hält die Aufgabe zurück, bis der Blocker von selbst schließt.

Der zweite Punkt ist der schwierigere, und er ist der Grund für die Existenz der Demo.
Viele Agenten parallel auszuführen ist nicht schwierig. Einen Agent zuverlässig dazu zu bringen, auf
einen anderen zu warten, über separate Prozesse hinweg, die jeweils alles vergessen, wenn sie
neu gestartet werden, ist der Ort, an dem die meisten Multi-Agent-Systeme zusammenbrechen.

## Die Besetzung

Jeder Worker ist ein Polecat: ein Gas Town Agent mit einer persistenten Identität und einer
kurzlebigen Session. Jeder Polecat ist nach einem bekannten Schauspieler aus seiner
Zielsprache benannt.

| Sprache | Output-Datei | Polecat |
|----------|-------------|---------|
| Mandarin Chinese | `README.zh.md` | `polecat-jackie-chan` |
| Hindi | `README.hi.md` | `polecat-shah-rukh-khan` |
| Spanish | `README.es.md` | `polecat-penelope-cruz` |
| French | `README.fr.md` | `polecat-jean-reno` |
| Arabic | `README.ar.md` | `polecat-omar-sharif` |
| Bengali | `README.bn.md` | `polecat-soumitra-chatterjee` |
| Portuguese | `README.pt.md` | `polecat-rodrigo-santoro` |
| Russian | `README.ru.md` | `polecat-yul-brynner` |
| Urdu | `README.ur.md` | `polecat-fawad-khan` |
| German | `README.de.md` | `polecat-bruno-ganz` |

Der elfte Polecat ist `polecat-reviewer`. Er wartet darauf, dass `polecat-bruno-ganz`
fertig wird, überprüft dann die deutsche Übersetzung anhand dieses Originals, korrigiert
alles Falsche und signiert die Datei.

Die Sprachen sind die zehn am weitesten verbreiteten der Welt, ausgenommen Englisch,
das die Quelle ist. Deutsch ist anstelle von Indonesisch enthalten, damit der
Überprüfungsschritt in einer Sprache landet, die die meisten Demo-Zuschauer selbst
überprüfen können.

## Wie es funktioniert

Die Arbeit wird als Beads nachverfolgt, den Vorgangsdatensätzen, die Gas Town als Kontrollebene verwendet.
Elf Beads werden erstellt: zehn Übersetzungen und eine Überprüfung. Die Überprüfungs-Bead
deklariert eine „blocked-by"-Abhängigkeit von der deutschen Bead.

Der Dispatch-Scheduler wird im aufgeschobenen Modus mit einem Concurrency-Cap von zehn ausgeführt. In
diesem Modus filtert er ausstehende Arbeiten durch eine Bereitschaftsprüfung, bevor er sie entsendet,
sodass eine Bead mit einem ungelösten Blocker niemals an einen Worker übergeben wird. Die Überprüfungs-Bead
sitzt in der Warteschlange, sichtbar blockiert, während die zehn Übersetzer laufen.

Wenn die deutsche Übersetzung mergt, schließt ihre Bead. Die Überprüfungs-Bead wird
beim nächsten Entsendungsdurchlauf bereit, und `polecat-reviewer` wird erzeugt, um sie aufzugreifen.

Jeder Polecat committet unter seiner eigenen Identität, damit die Git-Historie aufzeichnet, welcher
Agent welche Datei produziert hat.

## Ausführung

Die Demo läuft auf einem kleinen Linux-Host, auf dem Gas Town, Beads, Dolt, tmux und die
Claude Code CLI bereits installiert sind.

```bash
demo/configure-demo.sh    # rig, polecat names, scheduler
demo/create-beads.sh      # eleven beads and the dependency
demo/run-demo.sh          # dispatch the ten translators
demo/run-reviewer.sh      # dispatch the dependent review task
```

Siehe [demo/RUNBOOK.md](demo/RUNBOOK.md) für das vollständige Operatorhandbuch, einschließlich
Vor-Flug-Checks, Speichergrößen, Überprüfungsschritte und zum Zurücksetzen zwischen
Läufen.

Ein kompletter Durchlauf dauert etwa sechs bis zehn Minuten.

## Repository-Inhalt

| Pfad | Zweck |
|------|---------|
| `README.md` | Diese Datei. Die Übersetzungsquelle. |
| `demo/actors.txt` | Polecat-Namenspool, in Zuweisungsreihenfolge. |
| `demo/languages.txt` | Sprache, Output-Dateiname und Polecat für jede Aufgabe. |
| `demo/configure-demo.sh` | Rig-Setup, Namenspool, Runtime-Alias, Scheduler-Konfiguration. |
| `demo/create-beads.sh` | Erstellt die elf Beads und verdrahtet die Abhängigkeit. |
| `demo/run-demo.sh` | Entsendet die zehn Übersetzer. |
| `demo/run-reviewer.sh` | Entsendet die Überprüfungsaufgabe, sobald Deutsch gelandet ist. |
| `demo/RUNBOOK.md` | Operatorhandbuch für den Live-Betrieb. |

Reviewed by: polecat-reviewer
