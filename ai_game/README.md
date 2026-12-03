# VOID BREAKER

Ein taktischer Arcade-Shooter im Stil von *Space Invaders* und *Galaga*, komplett in **MISA Assembly (Mnemonimov v0.1.7)** geschrieben – mit 320×240 Monochrom-Luma-Grafik, 60 FPS Game-Loop, pixelgenauer Bunker-Erosion, Bosskämpfen und persistentem Highscore.

---

## Steuerung

Das Spiel unterstützt **Tastatur (WASD + Q/E + Leertaste)** sowie gleichzeitig **Pfeiltasten / Gamepad-Buttons**:

| Taste (Tastatur) | Gamepad / Alt. | Aktion | Beschreibung |
| :--- | :--- | :--- | :--- |
| **`W` `A` `S` `D`** | Pfeiltasten / D-Pad | **Bewegung** | Freie Bewegung in der unteren Verteidigungszone (`Y = 176..222`), um präzise zu zielen und Projektilen auszuweichen. |
| **`Leertaste`** | `J` / `BTN_A` | **Pulslaser** | Standardwaffe – gedrückt halten für gleichmäßiges Dauerfeuer. |
| **`Q`** | `BTN_B` | **Aegis-Deflektor** | Aktiviert für ~0,5 s einen Schutzschild um dein Schiff (Cooldown: 2 s). Blockt feindliche Schüsse und wandelt jeden abgefangenen Treffer in **+25 % Overcharge-Energie** und **+50 Basispunkte** um. |
| **`E`** | `BTN_X` | **Nova-Railbeam** | Verfügbar bei **100 % Overcharge-Energie** (Leiste unten rechts blinkt). Feuert einen breiten Laserstrahl über den gesamten Bildschirm, der **alle Gegner in der Spalte** mehrfach trifft und gegnerische Geschosse in der Bahn auslöscht. |
| **`P` / `Esc`** | `BTN_START` | **Pause** | Pausiert das Spiel und zeigt das Pause-Menü. |
| **`R`** | `BTN_SELECT` | **Neustart** | Startet aus dem Pause-Menü heraus sofort eine neue Partie. |
| **`Enter` / `Leertaste`** | `BTN_A` / `BTN_START` | **Bestätigen** | Startet vom Titelbildschirm oder nach Game Over. |

---

## Spielmechaniken & Besonderheiten

### 1. Overcharge- & Graze-System
Deine **Overcharge-Energie** (Leiste unten rechts, `0–100 %`) füllt sich auf drei Arten:
- **Gegner-Abschüsse:** +6 % pro Gegner (+35 % bei Bossen, +50 % beim UFO).
- **Aegis-Deflektor (`Q`):** +25 % für jedes aktiv geblockte Projektil.
- **Graze (Streifschuss):** Fliegt ein gegnerisches Projektil knapp an deinem Jäger vorbei, ohne dich zu treffen, erhältst du **+5 % Energie** und **+15 Basispunkte**.

### 2. Combo-Multiplikator & Extra-Leben
- Jeder Abschuss erhöht deinen **Combo-Zähler** (läuft nach 4 Sekunden ohne Kill oder bei eigenem Treffer ab).
- Alle 5 Kills steigt der Punkte-Multiplikator bis maximal **`x5`** (oben links neben dem Score als `X2`–`X5` angezeigt).
- Alle **10.000 Punkte** erhältst du ein zusätzliches Leben (bis max. 5 Leben).

### 3. Zerstörbare Energie-Bunker
- Über deiner Verteidigungszone stehen **3 Energie-Barrikaden**.
- Jeder Treffer (sowohl gegnerische als auch eigene Laser) stanzt **pixelgenau einen Krater** in die Bunker-Textur (`gtpx` / `stpx`).
- Schwere **Bomber-Plasmaschüsse** hinterlassen deutlich größere Krater als normale Laser.
- Nach dem Besiegen eines Sektor-Bosses (Welle 5, 10, 15…) werden die Bunker für den nächsten Sektor wiederhergestellt.

---

## Gegnertypen & Wellen-Progression

Die Schwierigkeit steigt nicht durch unfaire Hyper-Geschwindigkeit, sondern durch **taktische Gegnertypen, Panzerung und Angriffsmuster**:

| Gegner | HP | Basispunkte | Verhalten |
| :--- | :--- | :--- | :--- |
| **Drone** | 1 | 100 | Klassischer Formations-Jäger mit geraden Einzelschüssen. |
| **Bomber** | 2 | 150 | Schießt langsame, breite **Plasmakugeln**, die große Löcher in Bunker reißen. |
| **Cruiser** | 3–4 | 250 | Stark gepanzert (Rüstungspunkte als Balken unter dem Schiff), feuert **Doppelsalven** schräg nach unten. |
| **Diver** | 1 | 175 | Schert ab Welle 3 aus der Formation aus und jagt in **Sinus-Sturzflügen** nach unten. |
| **Sniper** | 1–2 | 200 | Zielt aktiv auf deine **aktuelle Position** und feuert schnelle Präzisionsschüsse. |
| **UFO-Drohne** | 1 | 300 | Fliegt unregelmäßig ganz oben vorbei – Abschuss liefert **+50 % Overcharge**! |
| **Sector Dreadnought (Boss)** | 30–240 | 2000 | Erscheint alle **5 Wellen**. Patrouilliert oben, feuert 3-fach-Salven und schaltet unter 50 % HP in Phase 2 (schneller + zusätzliche Sniper-Schüsse; ab Welle 10 mit Eskorte). |

---

## Speicherstand (`storage_id`)

Der **Highscore** und die **höchste erreichte Welle** werden automatisch über `SYS_STORAGE_READ` und `SYS_STORAGE_WRITE` (mit Magic-Header `VBRK` und Checksumme) gespeichert.

In [project.mnemonimov](file:///c:/Users/M-PC/AppData/Roaming/Mnemonimov/user_projects/ai_game/project.mnemonimov) ist bereits `"storage_id": "void_breaker"` eingetragen, damit das Spiel seinen eigenen Speicherbereich nutzt und nicht mit anderen Projekten in `"common"` kollidiert.

---

## Projektstruktur

- [main.asm](file:///c:/Users/M-PC/AppData/Roaming/Mnemonimov/user_projects/ai_game/main.asm) – Einstiegspunkte (`_start`, `_update`, `_draw`) und Modul-Includes
- [constants.asm](file:///c:/Users/M-PC/AppData/Roaming/Mnemonimov/user_projects/ai_game/constants.asm) – Konstanten, Balancing, Tasten-Bitmasks, Struct-Offsets
- [state.asm](file:///c:/Users/M-PC/AppData/Roaming/Mnemonimov/user_projects/ai_game/state.asm) – Speichervariablen, Entity-Pools, Bunker-Texturen, eingebettete Assets & Texte
- [input.asm](file:///c:/Users/M-PC/AppData/Roaming/Mnemonimov/user_projects/ai_game/input.asm) – `_keyboard_input`-Prozess (WASD/Q/E/Space) + Controller-Mapping
- [waves.asm](file:///c:/Users/M-PC/AppData/Roaming/Mnemonimov/user_projects/ai_game/waves.asm) – Sternenfeld, Bunker-Generator, Wellen- und Boss-Spawning
- [entities.asm](file:///c:/Users/M-PC/AppData/Roaming/Mnemonimov/user_projects/ai_game/entities.asm) – Game-Loop, Spielerfähigkeiten, Gegner-KI, Kollisionen & Bunker-Erosion
- [render.asm](file:///c:/Users/M-PC/AppData/Roaming/Mnemonimov/user_projects/ai_game/render.asm) – Sprites, Bitmap-Text-Renderer, HUD, Partikel & Screen-Shake
- [storage.asm](file:///c:/Users/M-PC/AppData/Roaming/Mnemonimov/user_projects/ai_game/storage.asm) – Persistentes Laden & Speichern von Highscore und Max-Welle
- [assets/sprites.png](file:///c:/Users/M-PC/AppData/Roaming/Mnemonimov/user_projects/ai_game/assets/sprites.png) – Monochrom-Luma-Spritesheet (Schiffe, Gegner, Boss, Schild, HUD-Icons)
- [assets/font.png](file:///c:/Users/M-PC/AppData/Roaming/Mnemonimov/user_projects/ai_game/assets/font.png) – 5×7 Bitmap-Font
