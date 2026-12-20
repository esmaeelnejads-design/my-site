$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
# Date of each price list = date of its last change in git (or today if it has changes not yet committed)
$today = Get-Date -Format 'yyyy-MM-dd'
$lines = @()
foreach ($f in (Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'files') -Filter '*.pdf' | Sort-Object Name)) {
  $rel = 'files/' + $f.Name
  $dirty = ((git status --porcelain -- $rel) -join '').Trim()
  if ($dirty.Length -gt 0) {
    $iso = $today
  } else {
    $iso = ((git log -1 --format=%cs -- $rel) -join '').Trim()
    if ($iso.Length -ne 10) { $iso = $today }
  }
  $lines += ('  "' + $rel + '": "' + $iso + '"')
  Write-Host ($rel + '  ->  ' + $iso)
}
$json = "{`n" + ($lines -join ",`n") + "`n}`n"
[System.IO.File]::WriteAllText((Join-Path $PSScriptRoot 'dates.json'), $json, (New-Object System.Text.UTF8Encoding($false)))
Write-Host ''
Write-Host ('Done. Dates written for ' + $lines.Count + ' price lists.')
