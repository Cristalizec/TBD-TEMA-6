param([string]$Device='')
. "$PSScriptRoot/common.ps1"
if (-not (Test-Path 'android/gradlew.bat')) { & "$PSScriptRoot/prepare_android.ps1" }
$settings = Get-LocalSettings
$emulatorUrl = $settings.url -replace '127\.0\.0\.1|localhost','10.0.2.2'
@{SUPABASE_URL=$emulatorUrl; SUPABASE_KEY=$settings.public} | ConvertTo-Json -Compress | Set-Content -Encoding ASCII 'local_config.json'
$flutterArgs = @('run','--dart-define-from-file=local_config.json')
if ($Device) { $flutterArgs += @('-d',$Device) }
& flutter @flutterArgs
