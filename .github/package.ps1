param([Parameter(Mandatory)][string]$OutputDirectory)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$toc = Get-Content -LiteralPath (Join-Path $root 'PriestBiS.toc')
$devToc = Get-Content -LiteralPath (Join-Path $root 'PriestBiS-dev.toc')
if (($toc -join "`n") -cne ($devToc -join "`n")) { throw 'The development and release TOCs must match.' }
$versionLine = @($toc | Where-Object { $_ -match '^## Version:' })
if ($versionLine.Count -ne 1 -or $versionLine[0] -notmatch '^## Version: (\d+\.\d+\.\d+)$') {
    throw 'Expected exactly one major.minor.patch Version in PriestBiS.toc.'
}
$version = $Matches[1]
$interfaceLine = @($toc | Where-Object { $_ -match '^## Interface:' })
if ($interfaceLine.Count -ne 1 -or $interfaceLine[0] -notmatch '^## Interface: (1[6-9]\d{3})$') {
    throw 'Expected exactly one WoW Forever Interface in PriestBiS.toc.'
}
$interface = [int]$Matches[1]
$bundle = Join-Path (Join-Path $OutputDirectory 'bundle') 'PriestBiS'
New-Item -ItemType Directory -Path $bundle -ErrorAction Stop | Out-Null
$files = @('PriestBiS.toc')
foreach ($line in $toc) {
    if (!$line.Trim() -or $line.StartsWith('#')) { continue }
    if ($line -notmatch '^[A-Za-z0-9_-]+\.lua$') { throw "Unsupported TOC entry: $line" }
    $files += $line
}
foreach ($file in $files) { Copy-Item -LiteralPath (Join-Path $root $file) -Destination $bundle }
$curse = Join-Path $OutputDirectory "PriestBiS-$version-curse.zip"
$wowup = "PriestBiS-v$version-wowup-forever.zip"
Compress-Archive -LiteralPath $bundle -DestinationPath $curse
Copy-Item -LiteralPath $curse -Destination (Join-Path $OutputDirectory $wowup)
@{
    releases = @(@{
        name = 'PriestBiS'
        version = "v$version"
        filename = $wowup
        nolib = $false
        metadata = @(@{ flavor = 'forever'; interface = $interface })
    })
} | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $OutputDirectory 'release.json') -Encoding utf8NoBOM
$version
