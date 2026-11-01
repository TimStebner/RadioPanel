<#
.SYNOPSIS
    Automatisiertes Build- und Setup-Skript für MSFS Radio Panel.
.DESCRIPTION
    Dieses Skript überprüft alle benötigten Voraussetzungen (.NET 10 SDK,
    Visual Studio C++ Build Tools für Native AOT), installiert fehlende
    Komponenten automatisch via winget oder Web-Installer, führt alle Unit-Tests
    aus und kompiliert die native RadioPanel.exe Einzeldatei nach .\publish\.
.EXAMPLE
    .\build.ps1
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\build.ps1
.EXAMPLE
    .\build.ps1 -SkipTests
#>

[CmdletBinding()]
param(
    [switch]$SkipTests,
    [switch]$SkipPrereqInstall,
    [string]$Configuration = "Release"
)

$ErrorActionPreference = "Stop"
$script:Root = $PSScriptRoot
if (-not $script:Root) { $script:Root = Get-Location }

function Write-Step {
    param([string]$Message)
    Write-Host "`n>>> $Message" -ForegroundColor Cyan
}

function Write-Success {
    param([string]$Message)
    Write-Host "[OK] $Message" -ForegroundColor Green
}

function Write-Warn {
    param([string]$Message)
    Write-Host "[WARNUNG] $Message" -ForegroundColor Yellow
}

function Write-Fail {
    param([string]$Message)
    Write-Host "[FEHLER] $Message" -ForegroundColor Red
}

function Refresh-EnvironmentPath {
    $machinePath = [System.Environment]::GetEnvironmentVariable("Path", "Machine")
    $userPath = [System.Environment]::GetEnvironmentVariable("Path", "User")
    $env:Path = "$machinePath;$userPath"

    $extraPaths = @(
        "$env:ProgramFiles\dotnet",
        "$env:LocalAppData\Microsoft\dotnet"
    )
    foreach ($p in $extraPaths) {
        if ((Test-Path $p) -and ($env:Path -notlike "*$p*")) {
            $env:Path = "$p;$env:Path"
        }
    }
}

function Test-DotNetSdk10 {
    Refresh-EnvironmentPath
    if (-not (Get-Command "dotnet" -ErrorAction SilentlyContinue)) {
        return $false
    }
    try {
        $sdks = & dotnet --list-sdks 2>$null
        foreach ($sdk in $sdks) {
            if ($sdk -match '^10\.') {
                return $true
            }
        }
    } catch {
        return $false
    }
    return $false
}

function Install-DotNetSdk10 {
    Write-Host "Installiere .NET 10 SDK..." -ForegroundColor Cyan

    # Versuch 1: winget
    if (Get-Command "winget" -ErrorAction SilentlyContinue) {
        Write-Host "Verwende Windows Package Manager (winget)..." -ForegroundColor Gray
        try {
            & winget install --id Microsoft.DotNet.SDK.10 -e --accept-package-agreements --accept-source-agreements --silent
            Refresh-EnvironmentPath
            if (Test-DotNetSdk10) { return }
        } catch {
            Write-Warn "winget-Installation schlug fehl, wechsle auf Web-Installer..."
        }
    }

    # Versuch 2: Offizielles Microsoft dotnet-install.ps1 Skript
    Write-Host "Lade Microsoft dotnet-install.ps1 herunter..." -ForegroundColor Gray
    $installScriptUrl = "https://dot.net/v1/dotnet-install.ps1"
    $tempScript = Join-Path $env:TEMP "dotnet-install.ps1"
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.SecurityProtocolType]::Tls13
        Invoke-WebRequest -Uri $installScriptUrl -OutFile $tempScript -UseBasicParsing
        & $tempScript -Channel 10.0
        Refresh-EnvironmentPath
    } finally {
        if (Test-Path $tempScript) { Remove-Item $tempScript -Force -ErrorAction SilentlyContinue }
    }
}

function Test-MsvcTools {
    # 1. Prüfen ob link.exe / cl.exe bereits im PATH ist
    if (Get-Command "link.exe" -ErrorAction SilentlyContinue) {
        return $true
    }

    # 2. Prüfen via vswhere.exe
    $vswherePaths = @(
        "$env:ProgramFiles (x86)\Microsoft Visual Studio\Installer\vswhere.exe",
        "$env:ProgramFiles\Microsoft Visual Studio\Installer\vswhere.exe"
    )
    foreach ($vswhere in $vswherePaths) {
        if (Test-Path $vswhere) {
            $path = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath 2>$null
            if ($path -and (Test-Path $path)) {
                return $true
            }
        }
    }
    return $false
}

function Install-MsvcTools {
    Write-Host "Installiere Visual Studio C++ Build Tools (MSVC & Windows SDK)..." -ForegroundColor Cyan
    Write-Host "Dies ist für .NET Native AOT erforderlich und kann einige Minuten dauern." -ForegroundColor Gray

    if (Get-Command "winget" -ErrorAction SilentlyContinue) {
        try {
            & winget install --id Microsoft.VisualStudio.2022.BuildTools -e --override "--quiet --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended" --accept-package-agreements --accept-source-agreements
            if (Test-MsvcTools) { return }
        } catch {
            Write-Warn "winget-Installation der C++ Build Tools meldete einen Fehler."
        }
    }

    Write-Fail "Visual Studio C++ Build Tools konnten nicht automatisch installiert werden."
    Write-Host "Bitte installiere die 'Desktopentwicklung mit C++' manuell via:" -ForegroundColor Yellow
    Write-Host "https://visualstudio.microsoft.com/visual-cpp-build-tools/`n" -ForegroundColor Yellow
    throw "MSVC C++ Build Tools fehlen."
}

# ----------------- Start des Build-Ablaufs -----------------

Clear-Host
Write-Host "==============================================================" -ForegroundColor DarkCyan
Write-Host "        MSFS Radio Panel - Automatisierter Build              " -ForegroundColor Cyan
Write-Host "==============================================================" -ForegroundColor DarkCyan

# 1. System-Check
if ([System.IntPtr]::Size -ne 8) {
    Write-Fail "Dieses Projekt erfordert ein 64-Bit Windows System (win-x64)."
    exit 1
}

# 2. .NET 10 SDK prüfen
Write-Step "[1/4] Prüfe .NET 10 SDK..."
if (Test-DotNetSdk10) {
    Write-Success ".NET 10 SDK ist installiert."
} else {
    if ($SkipPrereqInstall) {
        Write-Fail ".NET 10 SDK wurde nicht gefunden und -SkipPrereqInstall wurde übergeben."
        exit 1
    }
    Install-DotNetSdk10
    if (-not (Test-DotNetSdk10)) {
        Write-Fail ".NET 10 SDK konnte nicht bereitgestellt werden. Bitte installiere es von https://dotnet.microsoft.com/download/dotnet/10.0"
        exit 1
    }
    Write-Success ".NET 10 SDK erfolgreich eingerichtet."
}

# 3. C++ Toolchain prüfen (für Native AOT)
Write-Step "[2/4] Prüfe Visual Studio C++ Build Tools (Native AOT)..."
if (Test-MsvcTools) {
    Write-Success "MSVC C++ Compiler & Linker sind vorhanden."
} else {
    if ($SkipPrereqInstall) {
        Write-Warn "MSVC C++ Build Tools wurden nicht erkannt. Native AOT benötigt Visual Studio C++ Tools."
    } else {
        Install-MsvcTools
        if (-not (Test-MsvcTools)) {
            Write-Fail "MSVC C++ Build Tools sind weiterhin nicht verfügbar."
            exit 1
        }
        Write-Success "MSVC C++ Build Tools erfolgreich installiert."
    }
}

# 4. Tests ausführen
$testProject = Join-Path $script:Root "tests\RadioPanel.Tests\RadioPanel.Tests.csproj"
if (-not $SkipTests) {
    Write-Step "[3/4] Führe Unit-Tests aus..."
    & dotnet test $testProject -c $Configuration --verbosity minimal
    if ($LASTEXITCODE -ne 0) {
        Write-Fail "Tests fehlgeschlagen! Build wird abgebrochen."
        exit $LASTEXITCODE
    }
    Write-Success "Alle Tests erfolgreich bestanden."
} else {
    Write-Step "[3/4] Unit-Tests übersprungen (-SkipTests)."
}

# 5. Kompilieren via Native AOT
$srcProject = Join-Path $script:Root "src\RadioPanel\RadioPanel.csproj"
$publishDir = Join-Path $script:Root "publish"

Write-Step "[4/4] Kompiliere RadioPanel.exe (Native AOT, win-x64, Einzeldatei)..."
if (-not (Test-Path $publishDir)) {
    New-Item -ItemType Directory -Path $publishDir -Force | Out-Null
}

& dotnet publish $srcProject -c $Configuration -r win-x64 -o $publishDir
if ($LASTEXITCODE -ne 0) {
    Write-Fail "Fehler beim Erstellen der Native-AOT-Binärdatei."
    exit $LASTEXITCODE
}

$outputExe = Join-Path $publishDir "RadioPanel.exe"
if (-not (Test-Path $outputExe)) {
    Write-Fail "Die Zieldatei $outputExe wurde nach dem Veröffentlichen nicht gefunden."
    exit 1
}

$fileSizeMb = [math]::Round((Get-Item $outputExe).Length / 1MB, 2)

Write-Host "`n==============================================================" -ForegroundColor Green
Write-Host "                     BUILD ERFOLGREICH!                       " -ForegroundColor Green
Write-Host "==============================================================" -ForegroundColor Green
Write-Host "Erstellte Datei: $outputExe" -ForegroundColor White
Write-Host "Dateigröße:      $fileSizeMb MB (Native AOT Einzeldatei)" -ForegroundColor Gray
Write-Host "`nNächste Schritte:" -ForegroundColor Cyan
Write-Host "  1. Starte Microsoft Flight Simulator (2020 oder 2024)." -ForegroundColor White
Write-Host "  2. Starte '$outputExe'." -ForegroundColor White
Write-Host "  3. SimConnect-Hinweis: MSFS stellt die Schnittstelle normalerweise direkt" -ForegroundColor Gray
Write-Host "     zur Verfügung. Sollte SimConnect.dll fehlen, kopiere sie aus dem" -ForegroundColor Gray
Write-Host "     MSFS SDK in den Ordner '$publishDir'." -ForegroundColor Gray
Write-Host "==============================================================`n" -ForegroundColor Green
