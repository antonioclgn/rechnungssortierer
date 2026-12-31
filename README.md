# Rechnungssortierer

Du leitest Rechnungen an ein eigenes Gmail-Postfach weiter. Der Raspberry Pi holt sie alle 10 Minuten ab, Gemini liest sie, und sie landen sortiert in deinem Netzwerkordner. Neben jedem Original liegt eine `info.txt` mit Produkt, Zweck und Steuerhinweis. Zu jeder Mail bekommst du eine Antwort, ob es geklappt hat.

```
Rechnungen/
  Rechnungen 2027/
    Gewerbe/
      2027-01-14_Logitech_89,90/
        rechnung.pdf
        info.txt
    Arbeit/  Studium/  Privat/
  _Pruefen/        alles, was du dir ansehen musst
```

## 1. Postfach anlegen (einmalig)

1. Ein neues Gmail-Konto nur für Rechnungen erstellen.
2. Im Google-Konto die **Bestätigung in zwei Schritten** einschalten.
3. Auf https://myaccount.google.com/apppasswords ein App-Passwort erstellen und notieren. Google zeigt es nur einmal.
4. In Gmail einen Filter anlegen: **Von** ist deine eigene Adresse, Aktion **Nie als Spam einstufen**.

## 2. Google-Schlüssel erstellen (einmalig)

Auf https://aistudio.google.com/apikey einen Schlüssel in einem **neuen Projekt** erstellen. Das kostenlose Limit gilt pro Projekt, so kommt es anderen Programmen nicht in die Quere.

## 3. Auf den Raspberry Pi bringen (einmalig)

Der Pi braucht Python 3.11 oder neuer, also Raspberry Pi OS ab Version 12 (Bookworm), am besten in 64 Bit. Alle Befehle laufen in einem Terminal auf dem Pi, als normaler Benutzer ohne `sudo`. Er muss in den Netzwerkordner schreiben dürfen.

**Code holen:**

```bash
cd ~
git clone https://github.com/antonioclgn/rechnungssortierer.git
cd rechnungssortierer
```

**Ordner für die Rechnungen anlegen.** Der erste Befehl zeigt die Pfade deiner Samba-Freigaben:

```bash
testparm -s 2>/dev/null | grep -E '^\[|path'
mkdir /PFAD/DER/FREIGABE/Rechnungen
```

**Zugangsdaten und deine Situation eintragen.** Beide Dateien bleiben nur auf dem Pi:

```bash
cp .env.example .env
chmod 600 .env
nano .env                  # RECHNUNGEN_ORDNER ist der Ordner von eben, App-Passwort ohne Leerzeichen

cp meine_situation.example.md meine_situation.md
nano meine_situation.md
```

**Einrichten:**

```bash
bash einrichten.sh
```

Das Skript installiert alles, macht einen Probelauf und startet den Timer. Stimmt etwas in der `.env` nicht, bricht es mit der Fehlermeldung ab. Dann korrigieren und nochmal starten.

**Updates:** Vor jedem Durchgang holt der Pi den neuesten Stand von GitHub. Was du am PC änderst und hochlädst, läuft also spätestens nach 10 Minuten auf dem Pi. Startet ein neuer Stand nicht, bleibt er beim alten. Ändere den Code deshalb nur am PC, Änderungen auf dem Pi werden überschrieben.

## Im Alltag

- **Rückmeldung:** Zu jeder Mail kommt eine Antwort an die Adresse, von der du weitergeleitet hast:
  - `Einsortiert`: liegt im Ordner, der Text der `info.txt` steht gleich dabei
  - `Bitte prüfen`: liegt in `_Pruefen`, weil etwas unklar ist
  - `Schon vorhanden`: war schon abgelegt
  - `Nicht einsortiert`: keine Rechnung gefunden, mit Grund
  - `Noch nicht einsortiert`: Gemini ist gerade nicht erreichbar oder am Limit. Der Pi versucht es weiter und meldet sich danach noch einmal.
- **Keine Antwort nach 20 Minuten?** Dann wurde die Mail nicht bearbeitet, siehe Fehlersuche.
- **Notiz dazuschreiben:** Schreib beim Weiterleiten oben in die Mail, wofür es ist, zum Beispiel „fürs Gewerbe“ oder „Laptop, halb Studium, halb privat“. Das geht immer vor der Vermutung der KI.
- **Papierbelege:** Foto machen und an das Postfach schicken.
- **`_Pruefen` ansehen:** Dort liegen Rechnungen mit unklaren Angaben und Hinweise auf Mails ohne Rechnung, zum Beispiel nur mit Download-Link. Hier lädst du die Rechnung selbst herunter und schickst sie als Anhang.
- **Falsch einsortiert?** Ordner einfach verschieben. Das Programm merkt sich keine Orte.
- **Doppelt weitergeleitet?** Die gleiche Datei wird nur einmal abgelegt.

## Fehlersuche

- **`_Pruefen/_FEHLER.txt` ist da:** Der letzte Lauf ist gescheitert, der Grund steht darin. Die Datei verschwindet nach dem nächsten Lauf ohne Fehler.
  - `Invalid credentials`: App-Passwort in `.env` prüfen. Nach einer Änderung des Google-Passworts brauchst du ein neues.
  - `API_KEY_INVALID`: Schlüssel in `.env` prüfen.
  - `429`: Das kostenlose Limit ist erreicht. Das Tageslimit beginnt um Mitternacht kalifornischer Zeit neu, bei uns meist 9 Uhr morgens. Deine Limits stehen auf https://aistudio.google.com/rate-limit.
- **Es kommt keine Rückmeldung:** Zuerst in deinem eigenen Spam nachsehen. Danach im Rechnungspostfach im Spam und im Label `Pruefen`: Dort landen Mails von Adressen, die nicht in `ERLAUBTE_ABSENDER` stehen, ohne Antwort. Ist auch dort nichts, hilft das Protokoll auf dem Pi.
- **Protokoll auf dem Pi:** `journalctl -u rechnungssortierer -n 50`
- **Nächster Lauf:** `systemctl list-timers rechnungssortierer.timer`
- **Sofort starten:** `sudo systemctl start rechnungssortierer`

## Gut zu wissen

- **Steuer:** Die Hinweise sind Einschätzungen einer KI und ersetzen keine Steuerberatung. Die Regeln dafür stehen in `steuerprofil.md`. Prüf die Beträge dort jedes Jahr im Januar.
- **Datenschutz:** Jede Rechnung geht zur Auswertung an Google. Im EWR gelten laut [Bedingungen](https://aistudio.google.com/docs/terms) auch im kostenlosen Tarif die Datenregeln des bezahlten, also keine Nutzung zur Verbesserung der Produkte. Google rät trotzdem davon ab, vertrauliche oder persönliche Daten über den kostenlosen Tarif zu schicken. Sehr Privates wie Arztrechnungen legst du besser von Hand ab.
- **Backup:** Belege des Gewerbes musst du 8 Jahre aufbewahren. Sichere den Ordner regelmäßig auf ein zweites Gerät, eine SD-Karte allein reicht nicht.

## Am PC testen

```powershell
python -m venv .venv
.venv\Scripts\pip install -r requirements.txt
Copy-Item .env.example .env
Copy-Item meine_situation.example.md meine_situation.md
mkdir testausgabe

# Eine einzelne Datei, ohne Postfach. Dafür reicht der Google-Schlüssel in der .env
.venv\Scripts\python rechnungssortierer.py --datei C:\Pfad\zur\rechnung.pdf --notiz "fürs Gewerbe"
```

Das Ergebnis liegt in `testausgabe`.
