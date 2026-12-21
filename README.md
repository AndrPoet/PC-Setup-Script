# PC-Setup Skript

Hey, das hier ist ein kleines PowerShell-Skript, das ich zum Einrichten neuer PCs für mich geschrieben habe. 
Wenn du damit was anfangen kannst, cool! :)

> **Note:** Everything here is in German. If you don't speak German, feel free to use an AI or translator of your choice to get around.

## Voraussetzungen

* Windows PowerShell 5.1 oder PowerShell 7+
* Administratorrechte
* **Internet-Markierung (Mark of the Web) entfernen:**
  1. Öffne ein Terminal-Fenster mit Administratorrechten (z. B. über `Win + X`).
  2. Navigiere mit `cd` in den Ordner, in den du das Skript heruntergeladen hast.
  3. Entferne die Sperre mit folgendem Befehl:
     ```powershell
     Unblock-File -Path ".\Setup.ps1"
     ```
* **Passende Execution Policy aktivieren:**
  Führe im selben Terminal-Fenster diesen Befehl aus:
  ```powershell
  Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
  ```
  *(Optional: Nach Abschluss kannst du die Richtlinie wieder zurücksetzen, z. B. mit `Set-ExecutionPolicy -ExecutionPolicy Restricted -Scope CurrentUser`.)*

## Verwendung

Starte das Skript im selben Terminal-Fenster:

```powershell
.\Setup.ps1
```

## Hinweise

* **Logging:** Das Skript legt eine Log-Datei (`.txt`) auf dem Desktop ab.
* **Automatische Backups & Updates:** Unter `C:\Registry-Backups` wird ein Skript angelegt, das wöchentlich den `HKEY_CURRENT_USER`-Teil der Registry sichert und über `winget` installierte Software aktualisiert. Details dazu kannst du im Skript über die Variablen in den Zeilen **135 bis 141** anpassen.
* **Support:** Ich kann nicht versprechen, ob und wie regelmäßig ich dieses Projekt pflege. Bei Problemen oder eigenen Änderungswünschen fummelt euch bitte selbst durch.

Viel Spaß!
