# Run the app in one step (Windows). Backend is migrated, started and seeded if needed.
#   .\dev.ps1                      menu: pick how to run and which device
#   .\dev.ps1 android [serial]     phone (USB or wireless adb) or emulator; without serial: device menu
#   .\dev.ps1 wifi [serial]        phone on the same network as this laptop (e.g. its hotspot): API at the laptop's IP
#   .\dev.ps1 backend              only prepare the local backend
# `android` reaches the backend through `adb reverse`, so Wi-Fi, IPs and firewalls don't matter.
# If scripts are blocked: powershell -ExecutionPolicy Bypass -File dev.ps1
param([string]$Mode = "", [string]$Serial = "")
$ErrorActionPreference = "Stop"

# >------------------------------------------------------------------- Constants
$Port = 8000
$Api = "http://localhost:$Port"
$BackendLog = Join-Path $env:TEMP "artapp-backend.log"
$ImagesDir = "backend\data\met_paintings"
$WaitSeconds = 90

Set-Location $PSScriptRoot

function Die($message) { Write-Host "ERROR: $message" -ForegroundColor Red; exit 1 }

# Runs a native command and stops the script when it fails.
function Run($exe) {
  & $exe @args
  if ($LASTEXITCODE -ne 0) { Die "'$exe $args' failed" }
}

# Waits up to WaitSeconds for a script block to return something truthy.
function Wait-For($what, [scriptblock]$check) {
  $deadline = (Get-Date).AddSeconds($WaitSeconds)
  while (-not (& $check)) {
    if ((Get-Date) -gt $deadline) { Die "timed out waiting for $what" }
    Start-Sleep -Milliseconds 500
  }
}

function Require-Tools {
  foreach ($tool in "uv", "flutter", "dart") {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { Die "missing '$tool': install it first (see README.md, Uruchomienie)" }
  }
}

function Find-Adb {
  $cmd = Get-Command adb -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  foreach ($sdk in $env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, "$env:LOCALAPPDATA\Android\Sdk") {
    if ($sdk -and (Test-Path "$sdk\platform-tools\adb.exe")) { return "$sdk\platform-tools\adb.exe" }
  }
  Die "adb not found: install Android SDK platform-tools or set ANDROID_HOME"
}

function Backend-Up {
  try { return (Invoke-WebRequest "$Api/openapi.json" -UseBasicParsing -TimeoutSec 2).Content -match '"/artworks"' }
  catch { return $false }
}

# Migrates the DB, (re)starts an outdated or missing backend with auto-reload, seeds it if empty.
function Prepare-Backend {
  if (-not (Test-Path backend\.env)) { Copy-Item backend\.env.example backend\.env }
  Push-Location backend; Run uv run alembic upgrade head; Pop-Location
  if (-not (Backend-Up)) {
    $old = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
    if ($old) {
      Write-Host "Stopping outdated backend on port $Port..."
      $old | ForEach-Object { Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue }
    }
    Write-Host "Starting backend, log: $BackendLog"
    Start-Process uv -ArgumentList "run --directory backend fastapi dev app/main.py --host 0.0.0.0 --port $Port" `
      -RedirectStandardOutput $BackendLog -RedirectStandardError "$BackendLog.err" -WindowStyle Hidden
    Wait-For "backend (see $BackendLog.err)" { Backend-Up }
  }
  if (Test-Path $ImagesDir) {
    Run uv run --project backend python scripts\faker.py --images-dir $ImagesDir
  } else {
    Write-Host "WARNING: missing $ImagesDir (scraped paintings, not in git): no demo data, ask the team for it" -ForegroundColor Yellow
  }
}

function Online-Devices {
  @(& $script:adb devices | Select-Object -Skip 1 | Where-Object { $_ -match "\tdevice$" } | ForEach-Object { ($_ -split "\t")[0] })
}

function Running-Emulator { Online-Devices | Where-Object { $_ -like "emulator-*" } | Select-Object -First 1 }

function Booted($serial) { (& $script:adb -s $serial shell getprop sys.boot_completed 2>$null) -eq "1" }

# Prints a numbered menu and reads the answer. Out: the picked index, from 0.
function Choose($title, [string[]]$options) {
  Write-Host ""; Write-Host $title
  for ($i = 0; $i -lt $options.Count; $i++) { Write-Host "  $($i + 1)) $($options[$i])" }
  while ($true) {
    $reply = Read-Host ">"
    $n = 0
    if ([int]::TryParse($reply, [ref]$n) -and $n -ge 1 -and $n -le $options.Count) { return $n - 1 }
    Write-Host "Type a number from 1 to $($options.Count)."
  }
}

function Choose-Mode {
  $modes = "wifi", "android", "backend"
  $modes[(Choose "How do you want to run the app?" @(
    "Phone over Wi-Fi: same network as this computer, e.g. its hotspot",
    "Phone or emulator through adb: USB cable, wireless adb or emulator",
    "Backend only"))]
}

function Connection-Of($serial) {
  if ($serial -like "emulator-*") { return "emulator" }
  if ($serial -match ":" -or $serial -like "*._adb-tls-connect._tcp") { return "wireless" }
  "USB"
}

function List-Avds {
  & flutter emulators 2>$null | Where-Object { $_ -match " • " -and $_ -notmatch "^Id\s" } | ForEach-Object { ($_ -split " • ")[0].Trim() }
}

# Out: one @{Kind; Value; Label} per device: connected ones, wireless phones found nearby, and
# emulators to start (when $withAvds and none runs).
function Device-Choices([bool]$withAvds) {
  $connected = @(& $script:adb devices -l | Select-Object -Skip 1 | Where-Object { $_ -match "^(\S+)\s+device\b" } | ForEach-Object {
    $serial = ($_ -split "\s+")[0]
    $model = if ($_ -match "model:(\S+)") { $Matches[1] -replace "_", " " } else { $serial }
    @{ Kind = "serial"; Value = $serial; Label = "$model ($(Connection-Of $serial))" }
  })
  $choices = [System.Collections.ArrayList]@($connected)
  & $script:adb mdns services 2>$null | Select-Object -Skip 1 | ForEach-Object {
    $name, $type, $addr = $_ -split "\s+"
    if ($type -ne "_adb._tcp" -and $type -ne "_adb-tls-connect._tcp") { return }
    $serialno = ($name -replace "^adb-", "") -replace "-[^-]*$", ""  # mDNS names look like adb-<serialno>-<suffix>
    if ($connected | Where-Object { $_.Value -like "*$addr*" -or $_.Value -like "*$serialno*" }) { return }
    [void]$choices.Add(@{ Kind = "mdns"; Value = $addr; Label = "Wireless phone nearby, $addr (connect)" })
  }
  if ($withAvds -and -not ($connected | Where-Object { $_.Value -like "emulator-*" })) {
    List-Avds | ForEach-Object { [void]$choices.Add(@{ Kind = "avd"; Value = $_; Label = "Emulator $_ (start)" }) }
  }
  , $choices
}

function Connect-Wireless($addr) {
  Write-Host "Connecting to $addr..."
  & $script:adb connect $addr | Out-Host
  for ($i = 0; $i -lt 10; $i++) {
    if ((Online-Devices) -contains $addr) { return $true }
    Start-Sleep -Milliseconds 500
  }
  Write-Host "Could not connect to ${addr}: is Wireless debugging on? Try pairing it first."
  $false
}

function Pair-Phone {
  Write-Host ""
  Write-Host "On the phone (same Wi-Fi as this computer): Settings > Developer options > Wireless debugging"
  Write-Host "> Pair device with pairing code."
  $addr = Read-Host "IP address & Port shown there, e.g. 192.168.1.5:37145"
  $code = Read-Host "Wi-Fi pairing code"
  & $script:adb pair $addr $code | Out-Host
  if ($LASTEXITCODE -eq 0) {
    Write-Host "Paired. The phone connects by itself in a few seconds; pick it below (or Refresh)."
    Start-Sleep -Seconds 3
  } else {
    Write-Host "Pairing failed: check the address and code, they change each time the dialog opens."
  }
}

function Start-Emulator($avd) {
  Write-Host "Starting emulator $avd..."
  & flutter emulators --launch $avd | Out-Host
  Wait-For "emulator to connect" { Running-Emulator }
  $serial = Running-Emulator
  Wait-For "emulator to boot" { Booted $serial }
  $serial
}

# A serial from the command line, or one picked from the menu.
# Without a serial it asks, unless exactly one device is connected and nothing else is around.
function Pick-Device($wanted, [bool]$withAvds) {
  if ($wanted) {
    if ((Online-Devices) -notcontains $wanted -and -not (Connect-Wireless $wanted)) { Die "device $wanted not connected" }
    return $wanted
  }
  while ($true) {
    $choices = Device-Choices $withAvds
    if ($choices.Count -eq 1 -and $choices[0].Kind -eq "serial") {
      Write-Host "Using $($choices[0].Label)"; return $choices[0].Value
    }
    if ([Console]::IsInputRedirected) { Die "pick a device: .\dev.ps1 $Mode <serial>" }
    if (& $script:adb devices | Select-String "unauthorized") { Write-Host "A phone is connected but unauthorized: accept the prompt on it, then Refresh." }
    $labels = @($choices | ForEach-Object { $_.Label }) + "Pair a new wireless phone", "Refresh the list"
    $idx = Choose "Which device?" $labels
    if ($idx -eq $choices.Count) { Pair-Phone; continue }
    if ($idx -gt $choices.Count) { continue }
    $pick = $choices[$idx]
    switch ($pick.Kind) {
      "serial" { return $pick.Value }
      "mdns"   { if (Connect-Wireless $pick.Value) { return $pick.Value } }
      "avd"    { return Start-Emulator $pick.Value }
    }
  }
}

# Generates *.g.dart and *.freezed.dart (not in git), then runs the app.
# .env is a bundled asset, so the build fails without it even though --dart-define wins.
function Flutter-Run($device, $api, $extra) {
  Set-Location mobile
  if (-not (Test-Path .env)) { Copy-Item .env.example .env }
  Run flutter pub get
  Run dart run build_runner build
  Write-Host "API: $api"
  & flutter run -d $device @extra --dart-define=API_BASE_URL=$api
}

function Run-Android {
  $script:adb = Find-Adb
  $device = Pick-Device $Serial $true
  # Impeller draws a black screen on the emulator's emulated GPU.
  $extra = @(); if ($device -like "emulator-*") { $extra = @("--no-enable-impeller") }
  Prepare-Backend
  Run $script:adb -s $device reverse "tcp:$Port" "tcp:$Port"
  Flutter-Run $device $Api $extra
}

# adb (USB or wireless) is needed only for the install; afterwards the app talks to the backend over Wi-Fi.
function Run-Wifi {
  $script:adb = Find-Adb
  $device = Pick-Device $Serial $false
  $ip = (Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1).IPv4Address.IPAddress
  if (-not $ip) { Die "no network address found: connect this laptop to the phone's network" }
  Prepare-Backend
  # Checked from the phone: the laptop reaching its own IP would bypass the firewall.
  & $script:adb -s $device shell "toybox nc -w 3 $ip $Port </dev/null" *> $null
  if ($LASTEXITCODE -ne 0) {
    Die "phone can't reach http://${ip}:${Port}: same network? Allow Python in Windows Firewall (private networks)"
  }
  & $script:adb -s $device reverse --remove "tcp:$Port" *> $null
  Flutter-Run $device "http://${ip}:$Port" @()
}

Require-Tools
if (-not $Mode -and -not [Console]::IsInputRedirected) { $Mode = Choose-Mode }
switch ($Mode) {
  "android" { Run-Android }
  "phone"   { Run-Android }
  "wifi"    { Run-Wifi }
  "backend" { Prepare-Backend }
  default   { Write-Host "usage: .\dev.ps1 [android [serial] | wifi [serial] | backend]"; exit 1 }
}
