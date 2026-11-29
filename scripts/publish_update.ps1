# Sends app code/design changes to installed apps (EAS Update), no reinstall needed.
# Run from the project folder:
#   powershell -ExecutionPolicy Bypass -File scripts\publish_update.ps1 "What changed"
# Installed apps download it in the background on start and use it from the next start.
# Only reaches builds with the same app version (runtimeVersion = version in app.json).
# If you add a native package or permission, bump "version" in app.json and rebuild the APK instead.
param([string]$Message = "App update")
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

Write-Host "Running checks first..."
npm run typecheck; if ($LASTEXITCODE -ne 0) { throw "typecheck failed; nothing published" }
npm run lint;      if ($LASTEXITCODE -ne 0) { throw "lint failed; nothing published" }
npm test;          if ($LASTEXITCODE -ne 0) { throw "tests failed; nothing published" }

$env:EXPO_PUBLIC_PICKS_URL = "https://raw.githubusercontent.com/VincentMugondora/football-predictor/master/site/picks.json"
npx eas-cli update --channel preview --environment preview --message $Message
if ($LASTEXITCODE -ne 0) { throw "eas update failed" }
Write-Host "Published. Phones get it the next time the app is opened (and use it from the start after)."
