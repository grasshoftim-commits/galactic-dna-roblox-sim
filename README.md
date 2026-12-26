# galactic-dna-roblox-sim

Roblox-Spiel, gebaut mit [Rojo](https://rojo.space).

## Entwicklung

1. Werkzeuge installieren: `rokit install`
2. Einmalig das Rojo-Plugin für Studio installieren: `rojo plugin install`
3. Synchronisierung starten: `rojo serve`
4. In Roblox Studio das Rojo-Plugin öffnen und verbinden.

## Struktur

- `src/shared` → ReplicatedStorage/Shared: Typen, Konfiguration, Hilfsfunktionen
- `src/server` → ServerScriptService/Server: Spiellogik, Daten, Validierung
- `src/client` → StarterPlayerScripts/Client: Darstellung, Eingabe, UI

## Prüfungen

- Formatieren: `stylua src`
- Linting: `selene src`
- Build: `rojo build --output game.rbxl`
"# galactic-dna-roblox-sim" 
