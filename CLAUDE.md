# galactic-dna-roblox-sim

Roblox-Spiel in Luau. Mit dem Nutzer Deutsch sprechen; Code und Bezeichner auf Englisch.

## Quelle der Wahrheit

- Skripte: Dateien in `src/`, per Rojo nach Studio synchronisiert. Skripte nie direkt in
  Studio (auch nicht per MCP `multi_edit`) ändern, Rojo überschreibt sie.
- Welt, Modelle, Terrain: der Place in Studio, bearbeitet über den MCP-Server `Roblox_Studio`.
  `.rbxl`-Dateien sind nicht in Git; der Place wird in Roblox gespeichert.

## Regeln

- Jede Luau-Datei beginnt mit `--!strict`.
- Der Server entscheidet. Alles, was per Remote vom Client kommt, wird validiert.
- Server-Systeme in `src/server/Systems`, Client-Controller in `src/client/Controllers`.
  Beide exportieren optional `init()` und `start()`; der Bootstrap lädt sie automatisch.

## Prüfen

`stylua --check src`, `selene src`, `rojo build --output game.rbxl`, danach Playtest in Studio.
