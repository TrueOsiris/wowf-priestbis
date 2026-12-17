$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$toc = Get-Content -LiteralPath (Join-Path $root 'PriestBiS.toc')
$toc -replace '^## Title: PriestBiS$', '## Title: PriestBiS (Dev)' `
     -replace '^## SavedVariables: PriestBiSDB$', '## SavedVariables: PriestBiSDevDB' |
    Set-Content -LiteralPath (Join-Path $root 'PriestBiS-dev.toc') -Encoding utf8NoBOM
