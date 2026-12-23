# Medieval Duel – Ganzkörperstudie

Öffne project.godot in Godot 4.8 und starte scenes/combat_preview.tscn mit F6. F5 startet das Duell gegen den Beggar.

## Testablauf

1. Beobachte die Atmung in Idle. Wähle Gehen oder Laufen, dann Richtung für die nächste der acht Laufrichtungen. WASD und Umschalt überschreiben die Auswahl so lange du die Tasten hältst.
2. Ziehe außerhalb der Schaltflächen mindestens 25 Projektpixel und halte die Eingabe für die Deckung. Die letzte Richtung vor dem Loslassen bestimmt den Angriff. Für eine Finte die Richtung wechseln. Kurzes Tippen löst den Stich aus. In der Frontansicht erscheint die rechte Seite des Kämpfers links im Bild.
3. Treffer spielt BalanceLoss und BalanceRecover ab. Knie spielt Kneel und StandRecover ab. Danach setzt die ausgewählte Bewegung wieder ein.
4. Kamera dreht die Figur in Schritten von 45 Grad. Tempo wechselt zwischen einfacher Geschwindigkeit und 35 Prozent.

## Clips

assets/characters/beggar_combat.glb enthält 57 Clips. Die neue Variante ersetzt die bisherigen Bewegungs- und Recovery-Clips.

- Idle mit Atembewegung, 3,2 Sekunden
- Walk und Run in je acht Richtungen. Ohne Zusatz bedeutet vorwärts. Weitere Endungen sind RightForward, Right, RightBack, Back, LeftBack, Left und LeftForward.
- Prepare, Guard, Strike und Return für acht Richtungen und Pierce. Der Stich verwendet Guard_Center.
- BalanceLoss, BalanceRecover, Kneel und StandRecover

Die Vorschau aktiviert Schleifen für Idle, Walk, Run und Guard per Skript. In anderen Szenen sind die Schleifen ebenfalls einzustellen. Die Fortbewegung läuft auf der Stelle. Es gibt keine automatische Verschiebung der Spielfigur durch den Clip. Für spätere Integration die Abspielgeschwindigkeit an die tatsächliche Geschwindigkeit anpassen. Während Angriff und Trefferreaktion pausiert der Laufzyklus.

Die Vorschau enthält keine Gegner-KI, keine Schadensberechnung und keine Blockprüfung. Sie ändert weder die Ego-Kamera noch die Hauptszene.

## Tests im Projektordner

```bash
godot --headless --import
godot --headless -s tests/body_test.gd
godot --headless -s tests/combat_preview_test.gd
godot scenes/combat_preview.tscn
```

Der erste Test prüft die Bewegung aller 57 Clips sowie die Endposen geschlossener Schleifen und fester Sequenzen. Der zweite simuliert Eingaben und prüft Angriffs- und Erholungszustände. Visuelle Prüfungen auf dem Zielgerät bleiben erforderlich.
