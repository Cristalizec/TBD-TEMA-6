$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root
function Invoke-Supabase {
    if (Get-Command supabase -ErrorAction SilentlyContinue) { & supabase @args }
    else { & npx.cmd --yes supabase @args }
    if ($LASTEXITCODE -ne 0) { throw "Supabase CLI failed ($LASTEXITCODE)" }
}
function Get-LocalSettings {
    $lines = Invoke-Supabase status -o env
    $settings = @{}
    foreach ($line in $lines) { if ("$line" -match '^\s*([A-Z_]+)\s*=\s*"?([^"\r\n]+)"?\s*$') { $settings[$Matches[1]] = $Matches[2].Trim() } }
    $url = $settings['API_URL']; if (-not $url) { $url = $settings['PROJECT_URL'] }; if (-not $url) { $url = 'http://127.0.0.1:54321' }
    $public = $settings['ANON_KEY']; if (-not $public) { $public = $settings['PUBLISHABLE_KEY'] }
    $secret = $settings['SERVICE_ROLE_KEY']; if (-not $secret) { $secret = $settings['SECRET_KEY'] }
    if (-not $public) { throw 'Public key not found. Run supabase status and follow README.' }
    if ($url -notmatch '^http://(127\.0\.0\.1|localhost):[0-9]+/?$') { throw 'Refusing to use a non-local Supabase URL.' }
    return @{url=$url.TrimEnd('/'); public=$public; secret=$secret}
}
