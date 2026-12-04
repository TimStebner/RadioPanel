# AGENTS.md – MSFS Radio Panel

Regeln für Coding-Agenten in diesem öffentlichen Repository. Ziele und Aufbau: [PROJECT.md](PROJECT.md). Eine `PRODUCT.md` gehört dem Design-Skill impeccable.

## Projekt

Natives Windows-Panel für MSFS 2020 und 2024 (C#, .NET 10 Native AOT, Win32/GDI, native SimConnect-C-API).

## Bauen und prüfen

- `dotnet test .\tests\RadioPanel.Tests\RadioPanel.Tests.csproj -c Release`
- `dotnet publish .\src\RadioPanel\RadioPanel.csproj -c Release -r win-x64 -o .\publish`
- `build.ps1` und `build.cmd` installieren fehlende Voraussetzungen und bauen. Nur auf Wunsch ausführen.
- Tests und Publish brauchen Windows; die CI (`.github/workflows/build.yml`) läuft auf `windows-latest`. Wenn etwas lokal nicht ausführbar ist, das sagen.

## Regeln

- Native AOT bleibt Ziel: kein Electron, WebView, WPF oder WinForms; keine NuGet-Laufzeitabhängigkeiten.
- Keine Render-Schleife und kein Polling-Thread; neu gezeichnet wird nur, was sich geändert hat.
- SimConnect-Aufrufe laufen auf dem UI-Thread.
- Keine unbelegten Offsets oder Datenfelder für Addons verwenden; Standard-SimVars sind der Fallback.
- `SimConnect.dll` und `settings.ini` nicht committen.
- Messwerte (RAM, CPU, Dateigröße) erst als erreicht nennen, wenn sie am Release-Build gemessen sind.
- Öffentliches Repository: keine Geheimnisse, privaten Notizen oder Fortschritts- und Übergabedateien wie `PROGRESS.md` committen.
- Commit und Push nur, wenn der Maintainer es verlangt.
