# Renders the store screenshots from raw/*.png with mockup.html.
# Run from the project root: powershell -File store_assets\_src\render.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Web
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
$template = 'file:///' + ("$root\mockup.html" -replace '\\', '/')

# img, headline (<br> allowed), subtitle, status bar icons (light on dark headers)
$screens = @(
  @('01_home', 'All your pets,<br>one happy home', 'Profiles, health stats and care in one place', 'light'),
  @('02_clinics', 'Find trusted clinics<br>near you', 'Vets, grooming, boarding and more', 'dark'),
  @('03_clinic', 'Everything you<br>need to know', 'Services, prices, reviews and opening hours', 'light'),
  @('04_booking', 'Book a visit<br>in seconds', 'Pick your pet, service, specialist and time', 'dark'),
  @('05_chat', 'Chat directly<br>with your vet', 'Get answers fast, right from the app', 'dark'),
  @('06_bookings', 'Never miss<br>an appointment', 'Keep track of upcoming and past visits', 'dark')
)
$targets = @(
  @{ os = 'android'; w = 1080; h = 1920; dir = "$root\..\google_play\screenshots" },
  @{ os = 'ios'; w = 1320; h = 2868; dir = "$root\..\app_store\screenshots_6.9in" },
  @{ os = 'ios'; w = 1179; h = 2556; dir = "$root\..\app_store\screenshots_1179x2556" }
)

foreach ($t in $targets) {
  New-Item -ItemType Directory -Force $t.dir | Out-Null
  $i = 0
  foreach ($s in $screens) {
    $i++
    $q = 'img=' + [Web.HttpUtility]::UrlEncode("raw/$($s[0]).png") +
      '&t=' + [Web.HttpUtility]::UrlEncode($s[1]) +
      '&s=' + [Web.HttpUtility]::UrlEncode($s[2]) +
      "&w=$($t.w)&h=$($t.h)&os=$($t.os)&sb=$($s[3])"
    $out = [IO.Path]::GetFullPath("$($t.dir)\$($s[0]).png")
    Start-Process -FilePath $chrome -Wait -NoNewWindow -RedirectStandardError "$env:TEMP\chrome-err.txt" -ArgumentList @(
      '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
      "--window-size=$($t.w),$($t.h)", '--virtual-time-budget=8000', '--allow-file-access-from-files',
      "--user-data-dir=$env:TEMP\chrome-store", "--screenshot=$out", "$template`?$q")
    Write-Output "$($t.os) $($s[0]) -> $out"
  }
}
