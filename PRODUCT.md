# PRODUCT.md – MSFS Radio Panel

> Ziele und Grundaufbau. Anpassen, wenn sich diese ändern, nicht nach jeder Sitzung.
> Erstfassung 2026-12-04, abgeleitet aus `README.md`, `design.md`, `implementation-plan.md` und der Projektdatei.

## Ziel

Ein extrem leichtes natives Windows-Panel, das für MSFS 2020 und 2024 die Funkfrequenzen COM1 und COM2 zeigt, jeweils Active und Standby.

## So soll es funktionieren

- Rahmenloses Fenster (320 × 160 px), frei verschiebbar, optional immer im Vordergrund; Rechtsklickmenü.
- Status-LED grün, gelb oder rot; neuer Verbindungsversuch alle 3 Sekunden.
- Neu gezeichnet wird nur bei geänderten Werten.
- Position und Vordergrund-Status in `%LOCALAPPDATA%\RadioPanel\settings.ini`.
- Flugzeug-Routing: Standard-SimVars; Fenix A320 über die MobiFlight-WASM-Bridge (unbestätigte Werte mit `*`); PMDG nutzt vorerst Standard-SimVars.
- Zielgrenzen für den Release-Build: höchstens 20 MB Private Working Set und 0,0 % CPU im Leerlauf.

## Aufbau

- C#, .NET 10 Native AOT (win-x64), Win32 und GDI, native SimConnect-C-API.
- `src/RadioPanel/`: `Aircraft/`, `Domain/`, `Platform/`, `Settings/`, `SimConnect/`, `UI/`.
- `tests/RadioPanel.Tests/`: MSTest.
- Architekturentwurf: [design.md](design.md). Umsetzungsstand: [implementation-plan.md](implementation-plan.md).

## Stand bei Erstellung (2026-12-04)

- Noch kein Release, MIT-Lizenz.
- Laut `implementation-plan.md` offen: finaler Publish-Lauf, Abnahme mit MSFS 2020/2024 und den Addons, Messung von RAM und CPU.
