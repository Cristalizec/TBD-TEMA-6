. "$PSScriptRoot/common.ps1"
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) { throw 'Install Flutter SDK and add flutter/bin to PATH.' }
if (-not (Test-Path 'android/gradlew.bat')) {
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('ferropro_template_' + [guid]::NewGuid().ToString('N'))
    try {
        & flutter create --platforms=android --org com.ferropro --project-name ferropro --no-pub $tmp
        if ($LASTEXITCODE -ne 0) { throw 'Flutter create failed' }
        if (Test-Path android) { throw 'Partial android folder exists; rename it before preparing again.' }
        Copy-Item "$tmp/android" 'android' -Recurse
        if (Test-Path "$tmp/.metadata") { Copy-Item "$tmp/.metadata" '.metadata' -Force }
    } finally { if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force } }
}
$main = 'android/app/src/main/AndroidManifest.xml'
$xml = Get-Content $main -Raw
$xml = $xml -replace 'android:label="ferropro"','android:label="FerroPro"'
if ($xml -notmatch 'android.permission.INTERNET') { $xml = $xml -replace '<application','<uses-permission android:name="android.permission.INTERNET" />`n    <application'; $xml = $xml.Replace('`n',"`n") }
[IO.File]::WriteAllText((Join-Path $Root $main),$xml,(New-Object Text.UTF8Encoding($false)))
$debug = 'android/app/src/debug/AndroidManifest.xml'
# HTTP is enabled only for debug builds; production needs HTTPS.
$debugXml = @'
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <application android:usesCleartextTraffic="true" />
</manifest>
'@
[IO.File]::WriteAllText((Join-Path $Root $debug),$debugXml,(New-Object Text.UTF8Encoding($false)))
# Copy the custom launcher artwork over each generated density.
foreach ($folder in Get-ChildItem 'android/app/src/main/res' -Directory -Filter 'mipmap-*') {
    $icon = Join-Path $Root ('assets/launcher/' + $folder.Name + '.png')
    if (Test-Path $icon) { Copy-Item $icon (Join-Path $folder.FullName 'ic_launcher.png') -Force }
}
& flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
Write-Host 'Android platform prepared. Open the FerroPro root in Android Studio.'
