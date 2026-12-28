# RS-16 Grot: wybor wersji i start FlightGear / choose a version and start FlightGear
# Dziala po instalacji i wprost z rozpakowanego pakietu. / Works after installation and straight from the extracted package.
param([string]$Jezyk, [ValidateSet('', 'Prototype', 'Modern')][string]$Wersja, [string]$Lotnisko, [string]$Dodatkowe, [switch]$BezPytan, [switch]$Pokaz)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$plik = Join-Path $PSScriptRoot 'settings.json'
$u = if (Test-Path -LiteralPath $plik) { Get-Content -LiteralPath $plik -Raw -Encoding utf8 | ConvertFrom-Json } else { [pscustomobject]@{ jezyk = ''; fgfs = ''; fgroot = ''; samoloty = (Join-Path $PSScriptRoot 'Aircraft') } }

if ($Jezyk -notin 'pl', 'en') {
    $d = if ($u.jezyk -in 'pl', 'en') { $u.jezyk } elseif ((Get-UICulture).TwoLetterISOLanguageName -eq 'pl') { 'pl' } else { 'en' }
    $o = if ($BezPytan) { '' } else { (Read-Host "Język / Language: [1] polski  [2] English  (Enter = $d)").Trim() }
    $Jezyk = switch ($o) { '1' { 'pl' } '2' { 'en' } default { $d } }
}
function T($pl, $en) { if ($Jezyk -eq 'pl') { $pl } else { $en } }

try {
    if (-not $Wersja) {
        Write-Host ''
        Write-Host (T '[1] Prototypowa' '[1] Prototype')
        Write-Host (T '    Samolot według projektu z lat 60. Klasyczna tablica z zegarami. Lżejszy i trochę szybszy.' '    The aircraft as designed in the 1960s. Classic analogue panel. Lighter and slightly faster.')
        Write-Host (T '[2] Współczesna' '[2] Modern')
        Write-Host (T '    Hipotetyczna dzisiejsza wersja. Trzy ekrany, mapa z terenem, celownik przezierny, prowadnice na skrzydłach.' '    A hypothetical present-day version. Three screens, terrain map, head-up sight, wing rails.')
        $o = if ($BezPytan) { '1' } else { (Read-Host (T 'Którą wersją lecisz? (Enter = 1)' 'Which version do you want to fly? (Enter = 1)')).Trim() }
        $Wersja = if ($o -eq '2') { 'Modern' } else { 'Prototype' }
        if (-not $Lotnisko -and -not $BezPytan) { $Lotnisko = (Read-Host (T 'Kod lotniska ICAO, np. EPGD (Enter = domyślne)' 'Airport ICAO code, for example EPGD (Enter = default)')).Trim() }
    }
    if ($Lotnisko -and $Lotnisko -notmatch '^[A-Za-z0-9]{3,4}$') { throw (T "To nie jest kod lotniska: $Lotnisko" "This is not an airport code: $Lotnisko") }
    if (-not $u.fgfs -or -not (Test-Path -LiteralPath $u.fgfs)) {
        $f = if ($BezPytan) { '' } else { (Read-Host (T 'Podaj ścieżkę do fgfs.exe' 'Enter the path to fgfs.exe')).Trim().Trim('"') }
        if (-not $f -or -not (Test-Path -LiteralPath $f)) { throw (T 'Nie znalazłem fgfs.exe. Uruchom najpierw Install.bat.' 'fgfs.exe was not found. Run Install.bat first.') }
        $u.fgfs = $f; if (Test-Path -LiteralPath $plik) { $u | ConvertTo-Json | Out-File -LiteralPath $plik -Encoding utf8 }
    }
    $a = @("--fg-aircraft=`"$($u.samoloty)`"", "--aircraft=RS-16-$Wersja", "--prop:string:/rs16/jezyk-start=$Jezyk")
    if ($u.fgroot -and (Test-Path -LiteralPath $u.fgroot)) { $a += "--fg-root=`"$($u.fgroot)`"" }
    if ($Lotnisko) { $a += "--airport=$($Lotnisko.ToUpper())", '--enable-terrasync' }
    if ($Dodatkowe) { $a += $Dodatkowe }
    if ($Pokaz) { "`"$($u.fgfs)`" $($a -join ' ')"; return }
    Write-Host (T 'Uruchamiam FlightGear...' 'Starting FlightGear...')
    Start-Process -FilePath $u.fgfs -ArgumentList $a
}
catch {
    Write-Host ''; Write-Host ((T 'Nie udało się: ' 'Failed: ') + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
