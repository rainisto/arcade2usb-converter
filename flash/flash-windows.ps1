# Updates a 7-button arcade2usb adapter (USB ID 22BA:1020) on Windows 10/11.
# Needs avrdude.exe and avrdude.conf in the same folder. See FLASHING.md.
param([string]$Hex = 'arcade2usb-7button-v1.3.hex', [switch]$CheckOnly)

$ErrorActionPreference = 'Stop'
function Fail($text) { Write-Host "`n$text" -ForegroundColor Red; exit 1 }

# Returns the COM ports of connected USB devices whose ID matches the pattern.
function Get-UsbPort($pattern) {
    @(Get-PnpDevice -PresentOnly -Class Ports -ErrorAction SilentlyContinue |
        Where-Object { $_.InstanceId -match $pattern -and $_.FriendlyName -match '\((COM\d+)\)' } |
        ForEach-Object { if ($_.FriendlyName -match '\((COM\d+)\)') { $Matches[1] } })
}
# Removes the bootloader area (from address 0x7000) from an Intel HEX file, so
# that restoring the file can never overwrite the bootloader.
function Remove-Bootloader($path) {
    $lines = Get-Content -LiteralPath $path | Where-Object {
        -not ($_ -match '^:..(....)00' -and [Convert]::ToInt32($Matches[1], 16) -ge 0x7000)
    }
    Set-Content -LiteralPath $path -Value $lines -Encoding Ascii
}
$adapterId = 'VID_22BA&PID_1020'
$bootId = 'VID_(2341|2A03)&PID_0036|VID_1B4F&PID_920[3-7]'

Set-Location -LiteralPath $PSScriptRoot
if (-not (Test-Path -LiteralPath $Hex)) { Fail "Firmware file $Hex is missing from this folder." }
if (-not (Test-Path 'avrdude.exe') -or -not (Test-Path 'avrdude.conf')) {
    Fail 'avrdude.exe and avrdude.conf must be in this folder. See FLASHING.md, step 2.'
}

$adapter = @(Get-UsbPort $adapterId)
$boot = @(Get-UsbPort $bootId)
if ($adapter.Count + $boot.Count -eq 0) { Fail 'No adapter found. Plug it into this computer and try again.' }
if ($adapter.Count + $boot.Count -gt 1) { Fail 'More than one adapter or Arduino found. Leave only one connected and try again.' }
Write-Host "Adapter found on $(@($adapter + $boot)[0])."
if ($CheckOnly) { Write-Host 'Check only, nothing was written.'; exit 0 }

Write-Host "`nThis firmware is ONLY for the adapter with 7 buttons and 2 slide switches."
Write-Host 'On the older 4-button adapter the buttons would stop working correctly.'
if ((Read-Host 'Does your adapter have 7 buttons and 2 slide switches? (y/n)') -notmatch '^(y|yes)$') { Fail 'Cancelled, nothing was written.' }

if ($adapter.Count) {
    # Opening the port at 1200 baud restarts the adapter into its bootloader.
    $port = New-Object IO.Ports.SerialPort $adapter[0], 1200
    try { $port.Open(); $port.DtrEnable = $true; Start-Sleep -Milliseconds 50; $port.DtrEnable = $false }
    catch { Fail "Could not open $($adapter[0]). Close other programs that use it, reconnect the adapter and try again." }
    finally { $port.Dispose() }
    $timer = [Diagnostics.Stopwatch]::StartNew()
    do { Start-Sleep -Milliseconds 200; $boot = @(Get-UsbPort $bootId) } until ($boot.Count -or $timer.Elapsed.TotalSeconds -gt 10)
    if (-not $boot.Count) { Fail 'The adapter did not enter update mode. Reconnect it and try again.' }
}

# The old firmware is saved first. If that fails, avrdude stops before writing.
$backup = 'backup-{0:yyyyMMdd-HHmmss}.hex' -f (Get-Date)
Write-Host "`nUpdating. Do not unplug the adapter."
& .\avrdude.exe -C avrdude.conf -p atmega32u4 -c avr109 -P $boot[0] -b 57600 -D -U "flash:r:${backup}:i" -U "flash:w:${Hex}:i"
$result = $LASTEXITCODE
if (Test-Path -LiteralPath $backup) { Remove-Bootloader $backup }
if ($result -ne 0) { Fail 'The update failed. Reconnect the adapter and run this again.' }
Write-Host "`nDone. The old firmware was saved as $backup." -ForegroundColor Green
