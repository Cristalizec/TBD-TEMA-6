. "$PSScriptRoot/common.ps1"
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { throw 'Install Docker Desktop first.' }
& docker info --format '{{.ServerVersion}}'
if ($LASTEXITCODE -ne 0) { throw 'Start Docker Desktop and wait until its engine is ready.' }
Invoke-Supabase start
$settings = Get-LocalSettings
$emulatorUrl = $settings.url -replace '127\.0\.0\.1|localhost','10.0.2.2'
@{SUPABASE_URL=$emulatorUrl; SUPABASE_KEY=$settings.public} | ConvertTo-Json -Compress | Set-Content -Encoding ASCII 'local_config.json'
Write-Host 'Local Studio: http://127.0.0.1:54323'
Write-Host 'Public Flutter configuration created: local_config.json'
