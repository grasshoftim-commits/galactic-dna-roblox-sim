# Erste spielbare Version: Kernkreislauf

Grundlage: GitHub-Tickets 1 und 2. Freigegeben am 26.12.2026 ("alles was du empfiehlst ist
richtig, benutz das, um mit Part A zu starten").

## Ziel

Früh herausfinden, ob der Kern Spaß macht: hinfliegen, betäuben, DNA schnappen, fliehen,
mutieren, Geld verdienen, besser werden.

## Umfang

- Sechs Labore in einer Reihe, einsehbar, jedes mit Landeplatz und eigener Rakete.
- Magma-Planet mit 5 Kreaturen (Common bis Legendary), gemeinsam für alle Spieler.
- Betäubungsgewehr, DNA-Diebstahl, Verfolgung, Sichern an der Rakete.
- DNA-Regal (12 Plätze), Mutationsmaschine, 6 Gehege, Geld pro Sekunde.
- Ein Upgrade: Betäubungsdauer. Ohne Ausgabemöglichkeit wäre Geld bedeutungslos.
- Anzeige und Menüs für PC und Handy, Testknöpfe nur in Studio.

## Nicht in dieser Version

Speichern, Laufband, Raketen-Upgrades, Rebirth, Index, weitere Planeten und Galaxien,
Ranked, Diamanten, Auren, Skins, Sounds, fertige Modelle. Nichts davon ist gestrichen.

## Entscheidungen des Nutzers

- Mutation ergibt Kreaturen der beteiligten Planeten, mit Chance auf höhere Seltenheit,
  eigener Qualität und sichtbaren Merkmalen, dazu geheime Rezepte.
- Planeten werden geteilt; wer zuerst betäubt, hat kurz Vorrecht auf die DNA.
- Später: Rebirth verlangt bestimmte Kreaturen. Das Laufband trainiert langsam von allein,
  schneller mit Timing-Spiel. Ranked läuft gegen gespeicherte Kreaturen anderer Spieler.

## Eigene Festlegungen (änderbar)

- Man trägt höchstens eine ungesicherte DNA-Probe.
- Die Probe ist sicher, sobald man an der eigenen Rakete ist. Danach darf man weiterjagen.
- Eine Kreatur verfolgt nur den Dieb und ist dabei immun gegen Betäubung.
- Je seltener eine Kreatur, desto weiter von der Rakete lebt sie.
- Neue Kreaturen ziehen automatisch ins erste freie Gehege. Sind alle belegt, muss man erst
  eine freilassen.

## Technik

Ansätze: (A) kleiner kompletter Kreislauf zuerst, gewählt; (B) Phasen wie im Ticket, erst nach
Phase 3 spielbar.

- Der Server besitzt allen Zustand. Clients senden nur Wünsche: Schuss, Mutation, Upgrade,
  Freilassen.
- Kreaturen sind auf dem Server nur eine unsichtbare Hitbox. Modell und Animation baut jeder
  Client selbst; das spart Netzwerklast und sieht flüssig aus.
- Alle Werte stehen in `src/shared/Config.luau` und `src/shared/Creatures.luau`.
- Reine Regeln liegen in `src/shared/Util` und werden beim Start in Studio automatisch geprüft
  (`SelfTest`).

## Bekannte Grenze

Lauftempo berechnet Roblox beim Spieler. Eine Erkennung von Speed-Cheats fehlt noch und muss
vor der Veröffentlichung kommen.
