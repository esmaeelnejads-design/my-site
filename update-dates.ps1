$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$jsonPath = Join-Path $PSScriptRoot 'dates.json'
$data = @{}
if (Test-Path -LiteralPath $jsonPath) {
  $old = Get-Content -Raw -Encoding UTF8 -LiteralPath $jsonPath | ConvertFrom-Json
  foreach ($p in $old.PSObject.Properties) {
    $data[$p.Name] = @{ h = [string]$p.Value.h; y = [int]$p.Value.y; m = [int]$p.Value.m; d = [int]$p.Value.d }
  }
}
$pc = New-Object System.Globalization.PersianCalendar
$now = Get-Date
$y = $pc.GetYear($now); $m = $pc.GetMonth($now); $d = $pc.GetDayOfMonth($now)
$changed = 0
foreach ($f in (Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'files') -Filter '*.pdf')) {
  $key = 'files/' + $f.Name
  $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $f.FullName).Hash
  if (-not $data.ContainsKey($key)) {
    $data[$key] = @{ h = $hash; y = $y; m = $m; d = $d }
    Write-Host ('New file:      ' + $key); $changed++
  } elseif ($data[$key].h -eq '') {
    $data[$key].h = $hash
  } elseif ($data[$key].h -ne $hash) {
    $data[$key] = @{ h = $hash; y = $y; m = $m; d = $d }
    Write-Host ('Updated file:  ' + $key); $changed++
  }
}
$json = $data | ConvertTo-Json -Depth 4
[System.IO.File]::WriteAllText($jsonPath, $json, (New-Object System.Text.UTF8Encoding($false)))
Write-Host ''
Write-Host ('Done. Files with a new date: ' + $changed)
