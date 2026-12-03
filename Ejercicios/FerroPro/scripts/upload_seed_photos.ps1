. "$PSScriptRoot/common.ps1"
$cfg=Get-LocalSettings
if (-not $cfg.secret) { throw 'Service key unavailable; bundled photos already work without Storage upload.' }
$headers=@{apikey=$cfg.secret;Authorization=('Bearer '+$cfg.secret)}
$products=Invoke-RestMethod -Uri "$($cfg.url)/rest/v1/productos?select=id,imagen" -Headers $headers
foreach ($p in $products) {
    if (-not $p.imagen.StartsWith('asset:assets/products/')) { continue }
    $file=$p.imagen.Substring(6)
    if (-not (Test-Path $file)) { continue }
    $name=[IO.Path]::GetFileName($file)
    $path="catalogo/$name"
    $h=$headers.Clone();$h['x-upsert']='true'
    Invoke-RestMethod -Method Post -Uri "$($cfg.url)/storage/v1/object/productos/$path" -Headers $h -ContentType 'image/jpeg' -InFile $file | Out-Null
    $body=@{imagen="storage:$path"}|ConvertTo-Json
    Invoke-RestMethod -Method Patch -Uri "$($cfg.url)/rest/v1/productos?id=eq.$($p.id)" -Headers $headers -ContentType 'application/json' -Body $body | Out-Null
    Write-Host "Uploaded $name"
}
