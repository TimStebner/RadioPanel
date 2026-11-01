# MSFS Radio Panel

[![Build & Test](https://github.com/TimStebner/RadioPanel/actions/workflows/build.yml/badge.svg)](https://github.com/TimStebner/RadioPanel/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform: Windows](https://img.shields.io/badge/Platform-Windows%20(win--x64)-blue.svg)](#)
[![Framework: .NET 10 Native AOT](https://img.shields.io/badge/.NET-10.0%20Native%20AOT-purple.svg)](#)

Ein extrem leichtgewichtiges, natives Windows-Panel für **Microsoft Flight Simulator 2020 und 2024**. Es zeigt in einem kompakten Fenster die Funkfrequenzen für **COM1** und **COM2** (Active & Standby) an.

Entwickelt mit **.NET 10 Native AOT**, direktem **Win32** und **GDI** sowie der nativen SimConnect-C-API – **ohne** Electron, WebView, Chromium, WPF oder WinForms-Laufzeitüberhang.

---

## Highlights

- ⚡ **Zero Bloat & Maximale Performance:** Native AOT-Einzeldatei (ca. 1,6 MB), 0,0 % CPU-Last im Leerlauf und minimaler RAM-Verbrauch (< 20 MB).
- 🎨 **Smarte GDI-Ausgabe:** Kein Dauer-Render-Timer. Neu gezeichnet werden über Dirty-Regions nur die Frequenzzeilen, deren Wert sich tatsächlich geändert hat, oder die Status-LED.
- 🪟 **Kompakt & Rahmenlos:** 320 × 160 px, per linker Maustaste an jeder Stelle frei auf dem Bildschirm verschiebbar.
- 📌 **Always on Top & Menü:** Rechtsklick öffnet das Kontextmenü für „Always on Top“ und „Beenden“.
- 💾 **Persistente Einstellungen:** Fensterposition und Vordergrund-Status werden automatisch in `%LOCALAPPDATA%\RadioPanel\settings.ini` gespeichert. Bei Monitorwechseln oder Auflösungsänderungen wird das Fenster automatisch in den sichtbaren Bereich geholt.
- ✈️ **Flugzeug-Routing:**
  - **Standard-MSFS:** Universelle SimVars für Standardflugzeuge.
  - **Fenix A320:** Anbindung über das MobiFlight WASM Client-Data-Protokoll. Nicht bestätigte Werte werden mit `*` gekennzeichnet.
  - **PMDG:** Automatischer Fallback auf Standard-SimVars.

---

## 🚀 Schnelleinstieg: Automatischer 1-Klick-Build

Du musst keine Tools manuell heraussuchen und konfigurieren! Das beiliegende PowerShell-Skript prüft dein System, installiert fehlende Voraussetzungen (.NET 10 SDK & Visual Studio C++ Build Tools für Native AOT) automatisch via `winget` und baut die fertige `RadioPanel.exe`:

### Option A: Per Doppelklick
Führe einfach die Datei **`build.cmd`** per Doppelklick aus.

### Option B: Über PowerShell
Öffne ein PowerShell-Terminal im Projektordner und führe aus:

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

Nach wenigen Augenblicken findest du die fertige native Datei unter:
```text
publish\RadioPanel.exe
```

---

## Manuelles Bauen (für Entwickler)

Wer die benötigten Werkzeuge (.NET 10 SDK sowie MSVC C++ Build Tools und Windows SDK) bereits installiert hat, kann das Projekt direkt über die .NET CLI bauen:

```powershell
# Unit-Tests ausführen
dotnet test .\tests\RadioPanel.Tests\RadioPanel.Tests.csproj -c Release

# Native AOT Einzeldatei kompilieren
dotnet publish .\src\RadioPanel\RadioPanel.csproj -c Release -r win-x64 -o .\publish
```

---

## Voraussetzungen zur Ausführung

1. **Betriebssystem:** Windows 10 oder Windows 11 (64-Bit, x64).
2. **Simulator:** Microsoft Flight Simulator (MSFS 2020 oder MSFS 2024).
3. **SimConnect.dll:**
   - Wenn der MSFS auf deinem Rechner installiert ist, wird die SimConnect-Laufzeitumgebung in der Regel automatisch gefunden.
   - Sollte `RadioPanel.exe` eine Fehlermeldung bezüglich einer fehlenden `SimConnect.dll` ausgeben, kopiere einfach die 64-Bit `SimConnect.dll` aus dem MSFS SDK (z. B. unter `MSFS SDK\SimConnect SDK\lib\`) in denselben Ordner wie die `RadioPanel.exe`.

---

## Status-LED

In der oberen rechten Ecke signalisiert eine dezente LED den Verbindungsstatus:
- 🟢 **Grün:** Erfolgreich mit SimConnect und MSFS verbunden.
- 🟡 **Gelb:** Verbindung wird aufgebaut oder wartet auf den Simulatorstart (Automatischer Reconnect alle 3 Sekunden).
- 🔴 **Rot:** Verbindungsfehler oder SimConnect-Treiber nicht verfügbar.

---

## Projektstruktur

```text
RadioPanel/
├── .github/workflows/         # Automatisierte CI/CD-Pipelines (Build & Test)
├── publish/                   # Zielordner für die kompilierte RadioPanel.exe (in .gitignore)
├── src/RadioPanel/            # C# Quellcode (Native AOT, Win32, GDI)
│   ├── Aircraft/              # Router & Flugzeug-Provider (Fenix, PMDG, Standard)
│   ├── Domain/                # Domain-Modelle & Datenstrukturen
│   ├── Platform/              # Win32-P/Invoke & Monitor-Verwaltung
│   ├── Settings/              # INI-Store (%LOCALAPPDATA%\RadioPanel\settings.ini)
│   ├── SimConnect/            # Native SimConnect C-API Wrapper & Parser
│   └── UI/                    # Fenstererstellung & GDI-Rendering
├── tests/RadioPanel.Tests/    # MSTest Unit-Tests
├── build.ps1                  # Automatisiertes PowerShell Setup- & Build-Skript
├── build.cmd                  # 1-Klick-Starter für Windows Explorer
├── RadioPanel.sln             # Visual Studio Solution
└── LICENSE                    # MIT-Lizenz
```

---

## Lizenz

Dieses Projekt steht unter der [MIT-Lizenz](LICENSE).
