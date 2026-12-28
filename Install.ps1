# RS-16 Grot: instalator / installer (Windows, FlightGear 2024.1)
# Uruchom przez Install.bat. / Run it through Install.bat.
param([string]$Cel, [string]$Jezyk, [string]$Fgfs, [string]$FgRoot, [switch]$BezPytan)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$zrodlo = Join-Path $PSScriptRoot 'Aircraft\RS-16-Grot'

if ($Jezyk -notin 'pl', 'en') {
    $domyslny = if ((Get-UICulture).TwoLetterISOLanguageName -eq 'pl') { 'pl' } else { 'en' }
    if ($BezPytan) { $Jezyk = $domyslny } else {
        $o = Read-Host "Język / Language: [1] polski  [2] English  (Enter = $domyslny)"
        $Jezyk = switch ($o.Trim()) { '1' { 'pl' } '2' { 'en' } default { $domyslny } }
    }
}
function T($pl, $en) { if ($Jezyk -eq 'pl') { $pl } else { $en } }
function Zapytaj($t) { if ($BezPytan) { '' } else { (Read-Host $t).Trim().Trim('"') } }
function Ascii($s) { $s -notmatch '[^\x20-\x7e]' }

try {
    Write-Host ''
    Write-Host (T 'RS-16 Grot: instalacja samolotu dla FlightGear' 'RS-16 Grot: aircraft installation for FlightGear')
    if (-not (Test-Path -LiteralPath "$zrodlo\RS-16-Prototype-set.xml")) { throw (T "Brakuje folderu Aircraft\RS-16-Grot obok instalatora. Rozpakuj cały plik ZIP." "The Aircraft\RS-16-Grot folder is missing next to the installer. Extract the whole ZIP file.") }

    # --- dokad / where to
    if (-not $Cel) {
        $d = Join-Path $env:PUBLIC 'FlightGear\Aircraft'
        $Cel = Zapytaj (T "Folder na samoloty (Enter = $d)" "Aircraft folder (Enter = $d)")
        if (-not $Cel) { $Cel = $d }
    }
    if (-not [IO.Path]::IsPathRooted($Cel)) { throw (T "Podaj pełną ścieżkę folderu, np. C:\FlightGear\Aircraft." "Enter a full folder path, for example C:\FlightGear\Aircraft.") }
    $Cel = [IO.Path]::GetFullPath($Cel).TrimEnd('\')
    if (-not (Ascii $Cel)) { throw (T "Ścieżka $Cel zawiera polskie lub inne znaki spoza alfabetu angielskiego. FlightGear może nie wczytać z niej modelu lotu. Wybierz inny folder." "The path '$Cel' contains non-English characters. FlightGear may fail to load the flight model from it. Choose another folder.") }
    $nowy = Join-Path $Cel 'RS-16-Grot'
    if ([IO.Path]::GetFullPath($zrodlo).TrimEnd('\') -eq $nowy) { throw (T 'To jest folder źródłowy pakietu. Wybierz inny.' 'This is the package source folder. Choose another one.') }

    # --- FlightGear
    if (-not $Fgfs) {
        $m = @()
        foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*') {
            $m += Get-ItemProperty $k -ErrorAction SilentlyContinue | Where-Object { $_.PSObject.Properties['DisplayName'] -and $_.DisplayName -match '^FlightGear' -and $_.PSObject.Properties['InstallLocation'] -and $_.InstallLocation } | ForEach-Object { Join-Path $_.InstallLocation.Trim('"') 'bin\fgfs.exe' }
        }
        $m += Get-ChildItem $env:ProgramFiles -Directory -Filter 'FlightGear*' -ErrorAction SilentlyContinue | ForEach-Object { Join-Path $_.FullName 'bin\fgfs.exe' }
        $Fgfs = $m | Where-Object { Test-Path -LiteralPath $_ } | Sort-Object { $_ -match '2024' } -Descending | Select-Object -First 1
    }
    if (-not $Fgfs) { $Fgfs = Zapytaj (T 'Nie znalazłem FlightGear. Podaj ścieżkę do fgfs.exe (Enter = pomiń)' 'FlightGear was not found. Enter the path to fgfs.exe (Enter = skip)') }
    if ($Fgfs -and -not (Test-Path -LiteralPath $Fgfs)) { throw (T "Nie ma pliku: $Fgfs" "File not found: $Fgfs") }

    # --- dane FlightGear / FlightGear data (fgdata)
    if (-not $FgRoot) {
        $m = @()
        if ($Fgfs) { $m += Join-Path (Split-Path (Split-Path $Fgfs)) 'data' }
        $m += Get-ChildItem "$env:APPDATA\flightgear.org\FlightGear" -Filter 'FlightGear_*.ini' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | ForEach-Object {
            Select-String -LiteralPath $_.FullName -Pattern '^download-dir=(.+)$' | ForEach-Object { Join-Path $_.Matches[0].Groups[1].Value.Replace('/', '\') 'fgdata_2024_1' } }
        $m += Join-Path $env:USERPROFILE 'FlightGear\Downloads\fgdata_2024_1'
        $FgRoot = $m | Where-Object { Test-Path -LiteralPath (Join-Path $_ 'defaults.xml') } | Select-Object -First 1
    }

    # --- kopiowanie; poprzednia wersja nie jest kasowana / the previous version is not deleted
    New-Item -ItemType Directory -Force $Cel | Out-Null
    if (Test-Path -LiteralPath $nowy) {
        $kopia = Join-Path (Split-Path $Cel) ("RS-16-Grot_backup_" + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'))
        Move-Item -LiteralPath $nowy $kopia
        Write-Host (T "Poprzednią wersję przeniosłem do: $kopia" "The previous version was moved to: $kopia")
    }
    Copy-Item -LiteralPath $zrodlo $nowy -Recurse
    $a = @(Get-ChildItem -LiteralPath $zrodlo -Recurse -File).Count; $b = @(Get-ChildItem -LiteralPath $nowy -Recurse -File).Count
    if ($a -ne $b) { throw (T "Skopiowało się $b z $a plików. Sprawdź wolne miejsce i uruchom instalator jeszcze raz." "Only $b of $a files were copied. Check free disk space and run the installer again.") }

    $start = Join-Path $Cel 'RS-16-Grot_Start'
    New-Item -ItemType Directory -Force $start | Out-Null
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'Start_RS-16.ps1'), (Join-Path $PSScriptRoot 'Start_RS-16.bat') $start -Force
    [ordered]@{ jezyk = $Jezyk; fgfs = "$Fgfs"; fgroot = "$FgRoot"; samoloty = $Cel } | ConvertTo-Json | Out-File -LiteralPath (Join-Path $start 'settings.json') -Encoding utf8

    Write-Host ''
    Write-Host (T "Gotowe. Samolot jest w: $nowy ($b plików)" "Done. The aircraft is in: $nowy ($b files)") -ForegroundColor Green
    Write-Host (T "Wybór wersji i start: $start\Start_RS-16.bat" "Choose a version and fly: $start\Start_RS-16.bat")
    Write-Host ''
    Write-Host (T 'Żeby samolot był też na liście w programie startowym FlightGear:' 'To list the aircraft in the FlightGear launcher as well:')
    Write-Host (T "  Add-ons (Dodatki) > Additional aircraft folders > + i wskaż folder $Cel" "  Add-ons > Additional aircraft folders > + and choose the folder $Cel")
    Write-Host (T '  Potem w Aircraft znajdź RS-16 Grot i strzałkami przy nazwie wybierz wersję.' '  Then find RS-16 Grot under Aircraft and choose the version with the arrows next to its name.')
    if (-not $Fgfs) { Write-Host (T 'Nie wskazano FlightGear. Skrypt startowy zapyta o niego przy pierwszym uruchomieniu.' 'FlightGear was not specified. The start script will ask for it on first use.') -ForegroundColor Yellow }
}
catch {
    Write-Host ''; Write-Host ((T 'Nie udało się: ' 'Failed: ') + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
