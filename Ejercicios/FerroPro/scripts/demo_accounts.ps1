. "$PSScriptRoot/common.ps1"
$cfg = Get-LocalSettings
if (-not $cfg.secret) { throw 'Local service key unavailable. Use the manual account instructions in README.' }
# This key remains only in this temporary administrative script; never in Flutter.
$headers = @{apikey=$cfg.secret;Authorization=('Bearer '+$cfg.secret)}
$publicHeaders = @{apikey=$cfg.public;Authorization=('Bearer '+$cfg.public)}
foreach ($account in @(@{email='admin@ferropro.test';password='FerroAdmin123!';name='Administrador';role='admin'},@{email='cliente@ferropro.test';password='FerroCliente123!';name='Cliente Demo';role='cliente'})) {
    $loginBody = @{email=$account.email;password=$account.password}|ConvertTo-Json
    try { $session=Invoke-RestMethod -Method Post -Uri "$($cfg.url)/auth/v1/token?grant_type=password" -Headers $publicHeaders -ContentType 'application/json' -Body $loginBody; $id=$session.user.id }
    catch {
        $body=@{email=$account.email;password=$account.password;email_confirm=$true;user_metadata=@{nombre=$account.name}}|ConvertTo-Json -Depth 4
        $user=Invoke-RestMethod -Method Post -Uri "$($cfg.url)/auth/v1/admin/users" -Headers $headers -ContentType 'application/json' -Body $body
        $id=$user.id
    }
    if (-not $id) { throw 'Could not obtain demo user ID.' }
    $role=@{rol=$account.role}|ConvertTo-Json
    Invoke-RestMethod -Method Patch -Uri "$($cfg.url)/rest/v1/perfiles?id=eq.$id" -Headers $headers -ContentType 'application/json' -Body $role | Out-Null
    Write-Host "Demo account: $($account.email) / $($account.password)"
}
