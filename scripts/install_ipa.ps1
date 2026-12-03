param(
    [string]$Ipa = (Join-Path $PSScriptRoot '..\PangleTest.ipa')
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $Ipa)) {
    Write-Host "ipa not found: $Ipa"
    exit 1
}

$Ipa = (Resolve-Path $Ipa).Path
Write-Host "installing: $Ipa"

python -m pymobiledevice3 apps install $Ipa 2>&1 | Select-Object -Last 25

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "install failed, fallback steps:"
    Write-Host "  1. install AppSync Unified on the device (Sileo repo https://cydia.akemi.ai/)"
    Write-Host "  2. copy the ipa to the device (Filza / iCloud / AirDrop)"
    Write-Host "  3. open it in Filza and tap Install"
}
