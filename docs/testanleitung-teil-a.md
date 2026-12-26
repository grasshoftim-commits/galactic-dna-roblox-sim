# Testanleitung Teil A: der Spielkreislauf

Dauer: etwa 10 Minuten.

## Starten

1. `rojo build --output game.rbxl` ausführen und `game.rbxl` in Roblox Studio öffnen.
2. Auf **Play** (F5) klicken.
3. Im Fenster **Output** muss `[SelfTest] 7 passed, 0 failed` stehen. Rote Meldungen bitte kopieren.

## Durchspielen

| Schritt | Was du tust | Was passieren soll |
| --- | --- | --- |
| 1 | Zur Rakete laufen, **E** drücken | Rakete hebt ab, du landest auf dem Magma-Planeten und hältst das Betäubungsgewehr |
| 2 | Auf eine Kreatur klicken (Reichweite 70) | Sie kippt um, darüber läuft ein Countdown |
| 3 | Hingehen, **E** halten | Rotes Banner „UNGESICHERTE DNA“ |
| 4 | Zur Rakete zurücklaufen | Meldung „DNA ist gesichert!“ |
| 5 | Noch einmal stehlen, aber stehen bleiben | Die Kreatur wacht auf, erwischt dich, du bist ohne diese DNA im Labor |
| 6 | Zwei Proben sammeln, an der Rakete **E** drücken | Rückflug ins Labor (die Rakete muss im Bild sein) |
| 7 | **Mutation** öffnen, zwei Proben wählen, **MUTIEREN** | Nach 4 Sekunden erscheint eine neue Kreatur und steht im Gehege |
| 8 | Kurz warten | Das Geld steigt jede Sekunde |
| 9 | **Upgrade** öffnen und kaufen | Kreaturen bleiben 10 % länger betäubt |
| 10 | **Kreaturen** öffnen, zweimal **Freilassen** | Das Gehege ist wieder frei |

Abkürzung: Der Knopf **TEST** (nur in Studio) gibt Geld und DNA oder leert die Gehege.

## Zu zweit testen

In Studio unter **Test** einen lokalen Server mit 2 Spielern starten. Prüfen: Jeder hat ein eigenes
Labor, beide sehen dieselben Kreaturen, und wer zuerst betäubt, hat 3 Sekunden Vorrang bei der DNA.

## Rückmeldung

- Ist die Flucht zu leicht oder zu schwer? Bei welcher Kreatur?
- Dauert es zu lange bis zum ersten Upgrade?
- Was war unklar, ohne dass es jemand erklärt hat?

Der Fortschritt wird noch nicht gespeichert.
