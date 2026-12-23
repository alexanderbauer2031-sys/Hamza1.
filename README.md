# Medieval Duel · Beggar

Importiere die ZIP über den Projektmanager von Godot 4.8 in einen leeren Ordner. Alternativ kannst du die ZIP entpacken und project.godot öffnen. Warte, bis Godot die beiden GLBs importiert hat. Starte das Duell mit F5.

## Erste Runde

Du beginnst gegenüber einem leichten Bot. Deine fünf Herzen stehen rechts oben, seine links. Drücke F oder tippe auf Fokus. Der Bot kommt auf dich zu und kündigt zuerst einen Schlag von oben an. Halte den rechten Stick nach oben, bis „Pariert“ erscheint. Lass für den Konter los. Ein kurzer Stich ist eine gute Wahl, wenn der Gegner oben deckt.

| Aktion | Maus und Tastatur | Touch im Querformat |
| --- | --- | --- |
| Bewegen | WASD | Linker Stick |
| Blick drehen | Rechte Maustaste und ziehen | Freie Fläche ziehen |
| Gegner fixieren oder lösen | F | Fokus |
| Deckung wählen | Linke Maustaste ziehen und halten | Rechten Stick in die Richtung halten |
| Finte | Vor dem Loslassen Richtung ändern | Stick umlenken |
| Schlagen | Linke Taste loslassen | Rechten Stick loslassen |
| Stechen | Kurzer Linksklick | Stickmitte antippen |
| Stich abwehren | Linke Taste ohne Ziehen halten | Stickmitte halten |
| Neue Runde nach Sieg oder Niederlage | R, Eingabe oder Klick | Tippen |

## Kampfregeln

Der helle Ring auf dem rechten Stick zeigt die nötige Abwehr. Die Richtung wird aus deiner Sicht bestimmt. Ein Schlag von links oben wird links oben abgewehrt. Bleibe dem Gegner zugewandt. Der Moment des Aufpralls entscheidet. Während des eigenen Schlages gibt es keine Deckung. Auch der Bot kann beim Ausholen die entsprechende Richtung decken. Trifft ein ungeschützter Schlag, verliert der Getroffene genau ein Herz. Nach fünf solchen Treffern ist das Duell beendet.

Die Reichweite und der Blickwinkel entscheiden über den Treffer. Die Klingen werden nicht über eine physikalische Kontaktsimulation ausgewertet. Das rote Aufleuchten und die Kamerabewegung zeigen eigene Treffer an. Die zusätzliche Gerätehaptik hängt vom Mobilgerät ab.

## Projekt

- scenes/main.tscn startet die runde Arena und erzeugt Spieler, Gegner und Anzeige.
- scenes/combat_preview.tscn zeigt die Ganzkörperanimationen separat. Öffne die Szene und drücke F6. Weitere Details stehen in COMBAT_PREVIEW.md.
- scripts/player_controller.gd enthält Bewegung, Fokus, Gesten und prozedurale Ego-Animationen. scripts/rules.gd ordnet die Deckung der sichtbaren Richtung des Gegenübers zu.
- scripts/opponent.gd steuert den Bot samt seinen Erholungsphasen. scripts/duel.gd wertet Treffer und Rundenende aus.
- assets/characters/beggar_combat.glb enthält die Figur, das Schwert und 57 Clips. assets/sword.glb enthält dieselbe Waffe für die Ego-Ansicht.
- scripts/arena.gd bündelt wiederholte Geometrie in MultiMeshes. scripts/duel_hud.gd zeichnet Herzen und Bedienelemente.

## Tests mit Godot 4.8

Im entpackten Projektordner ausführen. Die Tests laufen ohne Grafikfenster. Eine Anzeige auf dem Zielgerät, Touchkomfort und Gerätehaptik müssen separat geprüft werden.

```bash
godot --headless --import
godot --headless --fixed-fps 60 -s tests/body_test.gd
godot --headless --fixed-fps 60 -s tests/combat_preview_test.gd
godot --headless --fixed-fps 60 -s tests/duel_test.gd
godot --headless --fixed-fps 60 -s tests/input_test.gd
```
