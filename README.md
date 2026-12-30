# Summa – Lern-App

Lern-App mit Login. Das App-Gerüst liegt öffentlich auf GitHub Pages, **ohne Inhalte**.
Module und Fortschritt liegen privat in Supabase: Zugriff nur nach Anmeldung, abgesichert durch Row Level Security.

## Einrichtung (einmalig)
1. supabase.com → New project. Unter **SQL Editor** `supabase-setup.sql` ausführen.
2. **Authentication → Users → Add user**: deine E-Mail und dein Passwort anlegen.
   Danach unter **Authentication → Sign In / Providers** „Allow new users to sign up“ **ausschalten**.
3. **Settings → API**: Project URL und `anon public` Key in `config.js` eintragen.
4. **Authentication → URL Configuration**: die GitHub-Pages-Adresse als Site URL eintragen (für „Passwort vergessen“).
5. GitHub Pages aktivieren: Repository → Settings → Pages → Branch `main` / root.
6. App öffnen, anmelden, unter „Module verwalten“ die Modul-Dateien hochladen.
7. iPhone: in Safari öffnen → Teilen → „Zum Home-Bildschirm“.

## Neues Modul
JSON-Datei(en) im Schema der App (`<id>.json`, optional `<id>_quest.json`, `<id>_training.json`) in der App hochladen. Gleicher Dateiname ersetzt die alte Version. Ein Update der App ist dafür nicht nötig.

## KI-Tutor
Die Schaltfläche „Tutor fragen“ schickt die Frage und den geöffneten Stoff an die Edge Function `supabase/functions/tutor`, die die Claude API aufruft. Zugriff nur für freigegebene Konten, höchstens 80 Fragen pro Tag (`supabase/migrations/20261227190000_tutor_usage.sql`).
- Secret `ANTHROPIC_API_KEY` in Supabase unter Edge Functions → Secrets eintragen, nie ins Repo.
- Optional `TUTOR_MODEL`: `claude-haiku-5-5` (Standard, am günstigsten) oder `claude-sonnet-5-6` (genauer, etwa 20-mal so teuer).

## Wiederholungsregel

Alle Übungstypen außer Normketten laufen über `sched` in `index.html`. Fällig wird tageweise.

- Richtig und fällig: eine Stufe höher. Abstände: Aufgaben, Schemata, Kurzfälle 3/7/14/30/60 Tage, Karten 1/3/7/14/30 Tage.
- Falsch oder geraten: nächster Tag, nicht bestandener Kurzfall nach 3 Tagen.
- Vor der Fälligkeit richtig: Stufe bleibt gleich.
- Termine nach der Klausur werden auf die letzten drei Wochen davor verteilt, außer der Stoff sitzt.
- Normketten: 2/7/21 Tage (`nkNext`).

## Schemata: Paragraphen-Lücken

In den Stufen „Lückenliste“ und „einzelne Punkte“ fehlt auch der Zahlenteil der Norm. Die Lücken entstehen automatisch aus dem Feld `norm` der Schemaschritte (`normGaps`), neue Schemata brauchen nichts Zusätzliches. Format: `§ 433 II BGB`, `§§ 280 I, 241 II BGB`, `Art. 3 I GG`. Paragraf und Absatz müssen stimmen, Satz und Nummer sind freiwillig (`normCheck`).

## Beispielfälle

Zu jeder Aufgabe gibt es einen aufklappbaren Beispielfall. Zeile `<Modul>_beispiele.json` in `module_store`: `{"<Aufgaben-ID>":{"f":"Fall mit Frage","l":"Lösung"}}`. Vor der Antwort zeigt die App nur `f`, danach auch `l`; `f` darf die Lösung der Aufgabe nicht verraten. In der laufenden Probeklausur ist das Feld ausgeblendet. Fehlt ein Eintrag, erscheint kein Feld.
